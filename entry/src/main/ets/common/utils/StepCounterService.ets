import { BusinessError } from '@kit.BasicServicesKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { sensor } from '@kit.SensorServiceKit';
import { AppConstants } from '../constants/AppConstants';

/**
 * 计步服务（真实数据来源）
 * - 传感器通道：STEP_COUNTER 硬件计步（开机以来的累计值），按增量累计当日步数
 * - 手动通道：设备无传感器（模拟器）或权限被拒时可用，由用户手动录入
 * 应用在前台运行期间累计；重启后传感器累计值清零，当日步数保留已有值继续累计
 */
export class StepCounterService {
  private static instance?: StepCounterService;
  /** 传感器是否可用（决定 UI 呈现手动/自动通道） */
  public isSensorAvailable: boolean = false;
  /** 当日累计步数（内存值，持久化由监听方写入 DB） */
  public todaySteps: number = 0;
  private lastRawCum: number = 0;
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
   * 初始化：探测并订阅计步传感器（重复调用安全）
   * @param initialTodaySteps 当日已有步数（从 DB 加载），用于继续累计
   */
  public async init(initialTodaySteps: number): Promise<boolean> {
    if (this.inited) {
      return this.isSensorAvailable;
    }
    this.inited = true;
    this.todaySteps = initialTodaySteps;
    try {
      // PEDOMETER：累计步数传感器（开机以来），响应字段 steps
      const sensorInfo: sensor.Sensor = await sensor.getSingleSensor(sensor.SensorId.PEDOMETER);
      this.isSensorAvailable = sensorInfo !== undefined && sensorInfo !== null;
      if (!this.isSensorAvailable) {
        return false;
      }
      sensor.on(sensor.SensorId.PEDOMETER, (data: sensor.PedometerResponse) => {
        const rawCum: number = typeof data.steps === 'number' ? data.steps : 0;
        this.handleRawCumulative(rawCum);
      });
      hilog.info(AppConstants.LOG_DOMAIN, AppConstants.LOG_TAG, 'Pedometer sensor subscribed');
    } catch (error) {
      const businessError = error as BusinessError;
      hilog.warn(AppConstants.LOG_DOMAIN, AppConstants.LOG_TAG,
        'Step counter sensor unavailable, fallback to manual. code: %{public}d, msg: %{public}s',
        businessError.code, businessError.message);
      this.isSensorAvailable = false;
    }
    return this.isSensorAvailable;
  }

  /**
   * 处理传感器原始累计值（开机以来）
   */
  private handleRawCumulative(rawCum: number): void {
    if (rawCum <= this.lastRawCum) {
      // 首次回调（lastRawCum=0 与 rawCum=0）或设备重启后累计值回退：仅更新基准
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
