import { UserProfile } from '../model/DataModels';
import { SettingsStore } from '../store/SettingsStore';
import { DashboardViewModel } from './DashboardViewModel';

/**
 * 我的 ViewModel（单例）：用户档案与目标管理
 */
@ObservedV2
export class MineViewModel {
  private static instance?: MineViewModel;

  public static getInstance(): MineViewModel {
    if (!MineViewModel.instance) {
      MineViewModel.instance = new MineViewModel();
    }
    return MineViewModel.instance;
  }

  @Trace profile: UserProfile = {
    nickname: '健康用户',
    gender: 1,
    age: 22,
    heightCm: 170,
    weightKg: 60,
    stepGoal: 8000,
    waterGoal: 2000,
    sleepGoal: 8
  };

  /**
   * 加载用户档案
   */
  public async loadProfile(): Promise<void> {
    this.profile = await SettingsStore.getInstance().getProfile();
  }

  /**
   * 保存档案并联动刷新首页目标
   */
  public async saveProfile(profile: UserProfile): Promise<void> {
    this.profile = profile;
    await SettingsStore.getInstance().saveProfile(profile);
    await DashboardViewModel.getInstance().refreshProfile();
  }

  /**
   * BMI = 体重kg / 身高m^2
   */
  get bmi(): number {
    const heightM: number = this.profile.heightCm / 100;
    if (heightM <= 0) {
      return 0;
    }
    return this.profile.weightKg / (heightM * heightM);
  }

  /**
   * BMR（Mifflin-St Jeor 公式，性别 1 男 / 0 女）
   */
  get bmr(): number {
    const p: UserProfile = this.profile;
    if (p.gender === 1) {
      return Math.round(10 * p.weightKg + 6.25 * p.heightCm - 5 * p.age + 5);
    }
    return Math.round(10 * p.weightKg + 6.25 * p.heightCm - 5 * p.age - 161);
  }
}
