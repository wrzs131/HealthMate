import { BusinessError } from '@kit.BasicServicesKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { sensor } from '@kit.SensorServiceKit';
import { AppConstants } from '../constants/AppConstants';

/**
 * 计步服务（真实数据来源）
 * - 传感器通道：PEDOMETER 硬件计步（开机以来的累计值），按增量累计当日步数
 * - 手动通道：设备无传感器（模拟器）或权限被拒时可用，由用户手动录入
 * 支持权限补授后重试订阅：首次订阅失败（如权限未授）不影响后续重新初始化
 */
export class StepCounterService {
  private static instance?: StepCounterService;
  /** 传感器是否可用（决定 UI 呈现手动/自动通道） */
  public isSensorAvailable: boolean = false;
  /** 当日累计步数（内存值，持久化由监听方写入 DB） */
  public todaySteps: number = 0;
  private lastRawCum: number = 0;
  private firstReading: boolean = true;
  private listeners: ((steps: number) => void)[] = [];
  private inited: boolean = false;

  private constructor() {
  }

  public static getInstance(): StepCounterService {
    if (!StepCounterService.instance) {
      StepCounterService.instance = new StepCounterService();
    }
    return StepCounterService.instance;
  }

  /**
   * 初始化：探测并订阅计步传感器（可重复调用）
   * - 首次调用：以 initialTodaySteps 为当日步数初值
   * - 已可用：直接返回 true
   * - 此前失败（如权限后补）：清理旧订阅后重试
   */
  public async init(initialTodaySteps: number): Promise<boolean> {
    if (this.inited && this.isSensorAvailable) {
      return true;
    }
    if (!this.inited) {
      this.todaySteps = initialTodaySteps;
      this.inited = true;
    } else {
      // 重试前清理旧订阅
      try {
        sensor.off(sensor.SensorId.PEDOMETER);
      } catch (err) {
        // 忽略清理失败
      }
    }
    this.isSensorAvailable = false;
    try {
      const sensorInfo: sensor.Sensor = await sensor.getSingleSensor(sensor.SensorId.PEDOMETER);
      this.isSensorAvailable = sensorInfo !== undefined && sensorInfo !== null;
      if (!this.isSensorAvailable) {
        return false;
      }
      this.firstReading = true;
      this.lastRawCum = 0;
      sensor.on(sensor.SensorId.PEDOMETER, (data: sensor.PedometerResponse) => {
        const rawCum: number = typeof data.steps === 'number' ? data.steps : 0;
        this.handleRawCumulative(rawCum);
      });
      hilog.info(AppConstants.LOG_DOMAIN, AppConstants.LOG_TAG, 'Pedometer sensor subscribed');
    } catch (error) {
      const businessError = error as BusinessError;
      hilog.warn(AppConstants.LOG_DOMAIN, AppConstants.LOG_TAG,
        'Pedometer sensor unavailable, fallback to manual. code: %{public}d, msg: %{public}s',
        businessError.code, businessError.message);
      this.isSensorAvailable = false;
    }
    return this.isSensorAvailable;
  }

  /**
   * 处理传感器原始累计值（开机以来）
   * - 首次读数作为基准采纳（保证模拟器虚拟传感器预设值可见，真机等价于"开机以来步数"）
   * - 后续按增量累计
   */
  private handleRawCumulative(rawCum: number): void {
    if (this.firstReading) {
      this.firstReading = false;
      this.lastRawCum = rawCum;
      if (rawCum > this.todaySteps) {
        this.todaySteps = rawCum;
        this.notifyListeners();
      }
      return;
    }
    if (rawCum <= this.lastRawCum) {
      // 设备重启后累计值回退：仅更新基准
      this.lastRawCum = rawCum;
      return;
    }
    const delta: number = rawCum - this.lastRawCum;
    this.lastRawCum = rawCum;
    if (delta > 0) {
      this.todaySteps += delta;
      this.notifyListeners();
    }
  }

  /**
   * 获取当前传感器原始累计值（运动页快照用），无传感器返回 -1
   */
  public getRawCumulative(): number {
    return this.isSensorAvailable ? this.lastRawCum : -1;
  }

  /**
   * 手动通道：用户手动补录/运动页手动模式下累计步数
   */
  public addManualSteps(steps: number): void {
    if (steps <= 0) {
      return;
    }
    this.todaySteps += steps;
    this.notifyListeners();
  }

  public addListener(listener: (steps: number) => void): void {
    this.listeners.push(listener);
  }

  public removeListener(listener: (steps: number) => void): void {
    const index: number = this.listeners.indexOf(listener);
    if (index >= 0) {
      this.listeners.splice(index, 1);
    }
  }

  private notifyListeners(): void {
    this.listeners.forEach((listener: (steps: number) => void) => {
      listener(this.todaySteps);
    });
  }
}
