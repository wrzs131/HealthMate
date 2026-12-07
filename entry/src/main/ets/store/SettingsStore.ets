import { preferences } from '@kit.ArkData';
import { common } from '@kit.AbilityKit';
import { AppConstants } from '../common/constants/AppConstants';
import { UserProfile } from '../model/DataModels';

/**
 * 轻量配置存储（Preferences）
 * 保存用户档案与每日目标，适合小体量 KV 数据
 */
export class SettingsStore {
  private static instance?: SettingsStore;
  private prefs?: preferences.Preferences;
  private initPromise?: Promise<void>;

  private constructor() {
  }

  public static getInstance(): SettingsStore {
    if (!SettingsStore.instance) {
      SettingsStore.instance = new SettingsStore();
    }
    return SettingsStore.instance;
  }

  public async ensureInit(): Promise<void> {
    if (!this.initPromise) {
      this.initPromise = this.doInit();
    }
    await this.initPromise;
  }

  private async doInit(): Promise<void> {
    const context: common.UIAbilityContext | undefined =
      AppStorage.get<common.UIAbilityContext>('abilityContext');
    if (!context) {
      throw new Error('ability context not ready');
    }
    const options: preferences.Options = { name: 'healthmate_settings' };
    this.prefs = await preferences.getPreferences(context, options);
  }

  /**
   * 读取用户档案（首次使用返回默认值，全部为用户可编辑字段）
   */
  public async getProfile(): Promise<UserProfile> {
    await this.ensureInit();
    const p: preferences.Preferences = this.prefs!;
    return {
      nickname: p.getSync('nickname', '健康用户') as string,
      gender: p.getSync('gender', 1) as number,
      age: p.getSync('age', 22) as number,
      heightCm: p.getSync('heightCm', 170) as number,
      weightKg: p.getSync('weightKg', 60) as number,
      stepGoal: p.getSync('stepGoal', AppConstants.DEFAULT_STEP_GOAL) as number,
      waterGoal: p.getSync('waterGoal', AppConstants.DEFAULT_WATER_GOAL) as number,
      sleepGoal: p.getSync('sleepGoal', AppConstants.DEFAULT_SLEEP_GOAL) as number
    };
  }

  public async saveProfile(profile: UserProfile): Promise<void> {
    await this.ensureInit();
    const p: preferences.Preferences = this.prefs!;
    p.putSync('nickname', profile.nickname);
    p.putSync('gender', profile.gender);
    p.putSync('age', profile.age);
    p.putSync('heightCm', profile.heightCm);
    p.putSync('weightKg', profile.weightKg);
    p.putSync('stepGoal', profile.stepGoal);
    p.putSync('waterGoal', profile.waterGoal);
    p.putSync('sleepGoal', profile.sleepGoal);
    await p.flush();
  }
}
