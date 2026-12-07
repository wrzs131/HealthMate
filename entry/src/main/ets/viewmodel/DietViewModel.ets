import { AppConstants } from '../common/constants/AppConstants';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { DateUtils } from '../common/utils/DateUtils';
import { DietRecord, MealType } from '../model/DataModels';
import { DbStore } from '../store/DbStore';
import { DashboardViewModel } from './DashboardViewModel';

/**
 * 饮食 ViewModel（单例）
 */
@ObservedV2
export class DietViewModel {
  private static instance?: DietViewModel;

  public static getInstance(): DietViewModel {
    if (!DietViewModel.instance) {
      DietViewModel.instance = new DietViewModel();
    }
    return DietViewModel.instance;
  }

  /** 当前展示日期的饮食记录 */
  @Trace records: DietRecord[] = [];
  /** 当前日期 */
  @Trace currentDate: string = DateUtils.formatDate(Date.now());
  @Trace isLoading: boolean = true;

  /** 餐次展示名 */
  public mealName(mealType: number): string {
    if (mealType === MealType.BREAKFAST) {
      return '早餐';
    } else if (mealType === MealType.LUNCH) {
      return '午餐';
    } else if (mealType === MealType.DINNER) {
      return '晚餐';
    }
    return '加餐';
  }

  /**
   * 加载某日饮食记录
   */
  public async loadByDate(date: string): Promise<void> {
    this.currentDate = date;
    this.isLoading = true;
    try {
      this.records = await DbStore.getInstance().getDietRecordsByDate(date);
    } catch (error) {
      const businessError = error as BusinessError;
      hilog.error(AppConstants.LOG_DOMAIN, AppConstants.LOG_TAG,
        'Failed to load diet records: %{public}s', businessError.message);
    } finally {
      this.isLoading = false;
    }
  }

  /**
   * 保存饮食记录（DbStore 内同步累加当日摄入）
   */
  public async saveRecord(record: DietRecord): Promise<void> {
    await DbStore.getInstance().insertDietRecord(record);
    await this.loadByDate(this.currentDate);
    await DashboardViewModel.getInstance().refreshToday();
  }

  /**
   * 删除饮食记录（同步扣减当日摄入）
   */
  public async deleteRecord(record: DietRecord): Promise<void> {
    await DbStore.getInstance().deleteDietRecord(record);
    await this.loadByDate(this.currentDate);
    await DashboardViewModel.getInstance().refreshToday();
  }
}
