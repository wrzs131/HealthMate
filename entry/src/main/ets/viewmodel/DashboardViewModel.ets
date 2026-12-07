import { AppConstants } from '../common/constants/AppConstants';
import { BusinessError } from '@kit.BasicServicesKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { DailyHealthSummary, UserProfile } from '../model/DataModels';
import { MockDataProvider } from '../model/MockDataProvider';

/**
 * 首页看板 ViewModel
 * 使用状态管理 V2（@ObservedV2 + @Trace）实现深层属性级监听，
 * 配合 @ComponentV2 使用，替代 V1 的 @Observed + @ObjectLink 方案。
 */
@ObservedV2
export class DashboardViewModel {
  /** 用户信息 */
  @Trace userProfile: UserProfile = MockDataProvider.getMockUserProfile();

  /** 今日步数 */
  @Trace steps: number = 0;
  /** 今日睡眠（小时） */
  @Trace sleepHours: number = 0;
  /** 今日饮水 ml */
  @Trace waterMl: number = 0;
  /** 今日摄入热量 kcal */
  @Trace dietCalories: number = 0;
  /** 今日运动消耗 kcal */
  @Trace sportCalories: number = 0;

  /** 最近一周步数 */
  @Trace weekSteps: number[] = [];
  /** 最近一周日期标签 */
  @Trace weekLabels: string[] = [];

  /** 数据加载中标志 */
  @Trace isLoading: boolean = true;

  /**
   * 步数完成进度（0~1，上限封顶便于环形图展示）
   */
  get stepProgress(): number {
    const goal: number = this.userProfile.stepGoal;
    if (goal <= 0) {
      return 0;
    }
    return Math.min(this.steps / goal, 1);
  }

  /**
   * 今日消耗总热量（运动消耗 + 基础代谢的简化估算）
   */
  get totalCalories(): number {
    return this.sportCalories;
  }

  /**
   * 今日估算距离（米）
   */
  get distanceM(): number {
    return Math.round(this.steps * AppConstants.AVG_STEP_LENGTH_M);
  }

  /**
   * 加载看板数据（M1 从 Mock 获取，M2 替换为数据库实现）
   */
  public async loadDashboardData(): Promise<void> {
    this.isLoading = true;
    try {
      const summaries: DailyHealthSummary[] = MockDataProvider.getRecentDailySummaries(7);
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
      hilog.info(AppConstants.LOG_DOMAIN, AppConstants.LOG_TAG,
        'Dashboard data loaded, steps: %{public}d', this.steps);
    } catch (error) {
      const businessError = error as BusinessError;
      hilog.error(AppConstants.LOG_DOMAIN, AppConstants.LOG_TAG,
        'Failed to load dashboard data, code: %{public}d, message: %{public}s',
        businessError.code, businessError.message);
    } finally {
      this.isLoading = false;
    }
  }
}
