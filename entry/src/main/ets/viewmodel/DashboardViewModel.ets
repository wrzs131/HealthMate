import { AppConstants } from '../common/constants/AppConstants';
import { BusinessError } from '@kit.BasicServicesKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { DateUtils } from '../common/utils/DateUtils';
import { StepCounterService } from '../common/utils/StepCounterService';
import { PermissionUtil } from '../common/utils/PermissionUtil';
import { CardUpdater } from '../common/utils/CardUpdater';
import { DailyHealthSummary, UserProfile } from '../model/DataModels';
import { DbStore } from '../store/DbStore';
import { SettingsStore } from '../store/SettingsStore';

/**
 * 首页看板 ViewModel（状态管理 V2）
 * 数据全部来自真实来源：传感器步数 + 用户手动录入（饮水/睡眠）
 */
@ObservedV2
export class DashboardViewModel {
  private static instance?: DashboardViewModel;

  public static getInstance(): DashboardViewModel {
    if (!DashboardViewModel.instance) {
      DashboardViewModel.instance = new DashboardViewModel();
    }
    return DashboardViewModel.instance;
  }

  /** 用户档案（含每日目标） */
  @Trace userProfile: UserProfile = {
    nickname: '健康用户',
    gender: 1,
    age: 22,
    heightCm: 170,
    weightKg: 60,
    stepGoal: AppConstants.DEFAULT_STEP_GOAL,
    waterGoal: AppConstants.DEFAULT_WATER_GOAL,
    sleepGoal: AppConstants.DEFAULT_SLEEP_GOAL
  };

  /** 今日步数（传感器实时累计） */
  @Trace steps: number = 0;
  /** 今日睡眠（小时） */
  @Trace sleepHours: number = 0;
  /** 今日饮水 ml */
  @Trace waterMl: number = 0;
  /** 今日摄入热量 kcal */
  @Trace dietCalories: number = 0;
  /** 今日运动消耗 kcal */
  @Trace sportCalories: number = 0;

  /** 最近一周步数（图表） */
  @Trace weekSteps: number[] = [];
  /** 最近一周日期标签 */
  @Trace weekLabels: string[] = [];

  /** 数据加载中 */
  @Trace isLoading: boolean = true;
  /** 计步传感器是否可用（决定是否展示手动通道提示） */
  @Trace sensorAvailable: boolean = false;

  private stepListener: ((steps: number) => void) | null = null;

  get stepProgress(): number {
    const goal: number = this.userProfile.stepGoal;
    if (goal <= 0) {
      return 0;
    }
    return Math.min(this.steps / goal, 1);
  }

  get distanceM(): number {
    return Math.round(this.steps * AppConstants.AVG_STEP_LENGTH_M);
  }

  /**
   * 加载看板数据并启动计步服务
   */
  public async loadDashboardData(): Promise<void> {
    this.isLoading = true;
    try {
      this.userProfile = await SettingsStore.getInstance().getProfile();
      const summaries: DailyHealthSummary[] =
        await DbStore.getInstance().getRecentDailySummaries(7);
      if (summaries.length > 0) {
        const today: DailyHealthSummary = summaries[summaries.length - 1];
        this.steps = today.steps;
        this.sleepHours = today.sleepHours;
        this.waterMl = today.waterMl;
        this.dietCalories = today.dietCalories;
        this.sportCalories = today.sportCalories;
      }
      this.weekSteps = summaries.map((item: DailyHealthSummary) => item.steps);
      this.weekLabels = summaries.map((item: DailyHealthSummary, index: number) => {
        return index === summaries.length - 1 ? '今天' : item.date.substring(5);
      });
      // 启动计步服务（不阻塞看板渲染）
      this.startStepCounter();
      // 同步刷新服务卡片
      CardUpdater.requestUpdate();
    } catch (error) {
      const businessError = error as BusinessError;
      hilog.error(AppConstants.LOG_DOMAIN, AppConstants.LOG_TAG,
        'Failed to load dashboard, code: %{public}d, msg: %{public}s',
        businessError.code, businessError.message);
    } finally {
      this.isLoading = false;
    }
  }

  /**
   * 启动计步传感器：先申请权限再订阅（失败可在权限补授后重试），步数变化实时刷新 UI 并写入 DB
   */
  private async startStepCounter(): Promise<void> {
    await PermissionUtil.requestMotionPermission();
    const service: StepCounterService = StepCounterService.getInstance();
    const available: boolean = await service.init(this.steps);
    this.sensorAvailable = available;
    if (this.stepListener) {
      service.removeListener(this.stepListener);
    }
    this.stepListener = (steps: number) => {
      this.steps = steps;
      DbStore.getInstance().setDailySteps(DateUtils.formatDate(Date.now()), steps);
      // 步数变化推送卡片（内部节流）
      CardUpdater.requestUpdate();
    };
    service.addListener(this.stepListener);
  }

  /**
   * 饮水 +（每次一杯 150ml）
   */
  public async addWater(): Promise<void> {
    const addMl: number = 150;
    this.waterMl += addMl;
    await DbStore.getInstance().addDailyWater(DateUtils.formatDate(Date.now()), addMl);
    CardUpdater.requestUpdate();
  }

  /**
   * 睡眠录入（用户手动输入，真实数据）
   */
  public async setSleepHours(hours: number): Promise<void> {
    this.sleepHours = Math.max(Math.min(hours, 24), 0);
    await DbStore.getInstance().setDailySleep(DateUtils.formatDate(Date.now()), this.sleepHours);
    CardUpdater.requestUpdate();
  }

  /**
   * 目标修改后同步刷新（目标设置页保存后调用）
   */
  public async refreshProfile(): Promise<void> {
    this.userProfile = await SettingsStore.getInstance().getProfile();
  }

  /**
   * 其他模块（运动/饮食）变更数据后刷新今日汇总与周图
   */
  public async refreshToday(): Promise<void> {
    await this.loadDashboardData();
  }
}
