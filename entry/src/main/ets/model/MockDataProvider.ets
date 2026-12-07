import { AppConstants } from '../common/constants/AppConstants';
import { DateUtils } from '../common/utils/DateUtils';
import { DailyHealthSummary, SportRecord, SportType, UserProfile } from './DataModels';

/**
 * Mock 数据提供者
 * M1 阶段使用内存 Mock 数据保证看板开箱即有内容；
 * M2 阶段由 RelationalStore 持久化层替换，接口保持不变。
 */
export class MockDataProvider {
  /** 默认用户档案 */
  public static getMockUserProfile(): UserProfile {
    return {
      nickname: '康康',
      gender: 1,
      age: 22,
      heightCm: 175,
      weightKg: 65,
      stepGoal: AppConstants.DEFAULT_STEP_GOAL,
      waterGoal: AppConstants.DEFAULT_WATER_GOAL,
      sleepGoal: AppConstants.DEFAULT_SLEEP_GOAL
    };
  }

  /**
   * 获取最近 n 天的每日健康汇总（今天的数据为部分生成，模拟当日进行中）
   */
  public static getRecentDailySummaries(n: number): DailyHealthSummary[] {
    const stamps: number[] = DateUtils.getRecentDayTimestamps(n);
    const summaries: DailyHealthSummary[] = [];
    for (let i = 0; i < stamps.length; i++) {
      const isToday: boolean = i === stamps.length - 1;
      // 用时间戳做伪随机种子，保证同一份数据稳定
      const seed: number = Math.abs(Math.floor(stamps[i] / 100000)) % 100;
      const steps: number = isToday
        ? 8524
        : 5000 + seed * 60;
      summaries.push({
        date: DateUtils.formatDate(stamps[i]),
        steps: steps,
        sleepHours: isToday ? 7.2 : 6.0 + (seed % 20) / 10,
        waterMl: isToday ? 1200 : 1400 + (seed % 8) * 100,
        dietCalories: isToday ? 0 : 1800 + (seed % 6) * 100,
        sportCalories: Math.round(steps * AppConstants.CALORIES_PER_STEP)
      });
    }
    return summaries;
  }

  /** 首页今日步数卡片模拟数据 */
  public static getTodaySteps(): number {
    return 8524;
  }

  /** 模拟运动历史（M2 接入数据库） */
  public static getMockSportRecords(): SportRecord[] {
    const todayZero: number = DateUtils.getTodayZeroTimestamp();
    const dayMs: number = 24 * 60 * 60 * 1000;
    return [
      {
        id: 1,
        type: SportType.RUN,
        startTime: todayZero - 1 * dayMs + 7 * 60 * 60 * 1000,
        durationSec: 2130,
        steps: 4500,
        distanceM: 3150,
        calories: 182
      },
      {
        id: 2,
        type: SportType.WALK,
        startTime: todayZero - 2 * dayMs + 18 * 60 * 60 * 1000,
        durationSec: 3600,
        steps: 6200,
        distanceM: 4340,
        calories: 248
      },
      {
        id: 3,
        type: SportType.RIDE,
        startTime: todayZero - 3 * dayMs + 16 * 60 * 60 * 1000,
        durationSec: 5400,
        steps: 0,
        distanceM: 21000,
        calories: 522
      }
    ];
  }
}
