import { AppConstants } from '../common/constants/AppConstants';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { SportRecord } from '../model/DataModels';
import { DbStore } from '../store/DbStore';
import { DashboardViewModel } from './DashboardViewModel';

/**
 * 运动 ViewModel（单例，页面间共享数据）
 */
@ObservedV2
export class SportViewModel {
  private static instance?: SportViewModel;

  public static getInstance(): SportViewModel {
    if (!SportViewModel.instance) {
      SportViewModel.instance = new SportViewModel();
    }
    return SportViewModel.instance;
  }

  /** 最近运动记录 */
  @Trace records: SportRecord[] = [];
  @Trace isLoading: boolean = true;

  /**
   * 加载最近运动记录
   */
  public async refresh(): Promise<void> {
    this.isLoading = true;
    try {
      this.records = await DbStore.getInstance().getRecentSportRecords(30);
    } catch (error) {
      const businessError = error as BusinessError;
      hilog.error(AppConstants.LOG_DOMAIN, AppConstants.LOG_TAG,
        'Failed to load sport records: %{public}s', businessError.message);
    } finally {
      this.isLoading = false;
    }
  }

  /**
   * 保存一次运动（DbStore 内同步更新每日步数/消耗汇总，并联动刷新首页看板）
   */
  public async saveRecord(record: SportRecord): Promise<void> {
    await DbStore.getInstance().insertSportRecord(record);
    await this.refresh();
    await DashboardViewModel.getInstance().refreshToday();
  }
}

/** 运动类型展示名（0 跑步 / 1 步行 / 2 骑行） */
export function sportTypeName(type: number): string {
  if (type === 0) {
    return '跑步';
  } else if (type === 1) {
    return '步行';
  }
  return '骑行';
}

/** 运动类型主题色 */
export function sportTypeColor(type: number): string {
  if (type === 0) {
    return '#FF6B6B';
  } else if (type === 1) {
    return '#56C271';
  }
  return '#4FC3F7';
}

/** 运动类型 MET 值（用于热量估算） */
export function sportTypeMet(type: number): number {
  if (type === 0) {
    return 8.3;
  } else if (type === 1) {
    return 3.5;
  }
  return 6.8;
}
