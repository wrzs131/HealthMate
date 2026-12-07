import { common } from '@kit.AbilityKit';
import { formBindingData, formProvider } from '@kit.FormKit';
import { preferences } from '@kit.ArkData';
import { BusinessError } from '@kit.BasicServicesKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { AppConstants } from '../constants/AppConstants';
import { DateUtils } from './DateUtils';
import { DailyHealthSummary, UserProfile } from '../../model/DataModels';
import { DbStore } from '../../store/DbStore';
import { SettingsStore } from '../../store/SettingsStore';

/**
 * 服务卡片数据刷新器
 * - FormAbility 侧登记/注销 formId（Preferences 持久化，UIAbility 与 Form 进程均可访问）
 * - 应用侧数据变化时主动 updateForm 推送；配合 form_config 定时刷新兜底
 */
export class CardUpdater {
  private static readonly FORM_PREFS_NAME: string = 'healthmate_form_ids';
  private static readonly FORM_IDS_KEY: string = 'ids';
  /** 主动刷新节流间隔（毫秒），避免计步高频写入导致频繁 updateForm */
  private static readonly THROTTLE_MS: number = 3000;
  private static lastRequestMs: number = 0;

  /**
   * 登记 formId（卡片添加时调用）
   */
  public static async saveFormId(context: common.Context, formId: string): Promise<void> {
    if (!formId) {
      return;
    }
    const prefs: preferences.Preferences = await CardUpdater.getPrefs(context);
    const ids: string[] = CardUpdater.parseIds(prefs.getSync(CardUpdater.FORM_IDS_KEY, '') as string);
    if (ids.indexOf(formId) >= 0) {
      return;
    }
    ids.push(formId);
    prefs.putSync(CardUpdater.FORM_IDS_KEY, ids.join(','));
    await prefs.flush();
  }

  /**
   * 注销 formId（卡片移除时调用）
   */
  public static async removeFormId(context: common.Context, formId: string): Promise<void> {
    const prefs: preferences.Preferences = await CardUpdater.getPrefs(context);
    const ids: string[] = CardUpdater.parseIds(prefs.getSync(CardUpdater.FORM_IDS_KEY, '') as string);
    const index: number = ids.indexOf(formId);
    if (index < 0) {
      return;
    }
    ids.splice(index, 1);
    prefs.putSync(CardUpdater.FORM_IDS_KEY, ids.join(','));
    await prefs.flush();
  }

  /**
   * 节流的主动刷新（应用内数据变化时调用，不阻塞业务）
   */
  public static requestUpdate(): void {
    const now: number = Date.now();
    if (now - CardUpdater.lastRequestMs < CardUpdater.THROTTLE_MS) {
      return;
    }
    CardUpdater.lastRequestMs = now;
    CardUpdater.updateAllForms().catch((err: BusinessError) => {
      hilog.warn(AppConstants.LOG_DOMAIN, AppConstants.LOG_TAG,
        'request card update failed, code: %{public}d, msg: %{public}s',
        err.code, err.message);
    });
  }

  /**
   * 读取真实数据并刷新全部卡片实例
   * @param context 上下文（FormAbility 传自身 context，应用内走 AppStorage 注入值）
   */
  public static async updateAllForms(context?: common.Context): Promise<void> {
    const ctx: common.Context | undefined =
      context ?? AppStorage.get<common.UIAbilityContext>('abilityContext');
    if (!ctx) {
      return;
    }
    const ids: string[] = await CardUpdater.readFormIds(ctx);
    if (ids.length === 0) {
      return;
    }
    const data: Record<string, Object> = await CardUpdater.buildBindingData();
    for (const id of ids) {
      try {
        await formProvider.updateForm(id, formBindingData.createFormBindingData(data));
      } catch (error) {
        const businessError = error as BusinessError;
        hilog.warn(AppConstants.LOG_DOMAIN, AppConstants.LOG_TAG,
          'updateForm failed, formId: %{public}s, code: %{public}d',
          id, businessError.code);
      }
    }
  }

  /**
   * 组装卡片绑定数据（两张卡片共用一套字段）
   */
  public static async buildBindingData(): Promise<Record<string, Object>> {
    const summaries: DailyHealthSummary[] = await DbStore.getInstance().getRecentDailySummaries(1);
    const profile: UserProfile = await SettingsStore.getInstance().getProfile();
    const summary: DailyHealthSummary = summaries.length > 0
      ? summaries[summaries.length - 1]
      : { date: '', steps: 0, sleepHours: 0, waterMl: 0, dietCalories: 0, sportCalories: 0 };
    const distanceKm: string = (Math.round(summary.steps * AppConstants.AVG_STEP_LENGTH_M / 100) / 10).toFixed(1);
    const data: Record<string, Object> = {
      'steps': summary.steps,
      'stepGoal': profile.stepGoal,
      'stepPct': CardUpdater.pct(summary.steps, profile.stepGoal),
      'distanceKm': distanceKm,
      'waterMl': summary.waterMl,
      'waterGoal': profile.waterGoal,
      'dietCal': summary.dietCalories,
      'sportCal': summary.sportCalories,
      'sleepHours': Math.round(summary.sleepHours * 10) / 10,
      'dateText': `${DateUtils.formatShortDate(Date.now())} ${DateUtils.getTodayWeekName()}`
    };
    return data;
  }

  /**
   * 卡片添加瞬间的占位数据（真实数据随后由 updateForm 推送）
   */
  public static emptyBindingData(): Record<string, Object> {
    return {
      'steps': 0,
      'stepGoal': AppConstants.DEFAULT_STEP_GOAL,
      'stepPct': 0,
      'distanceKm': '0.0',
      'waterMl': 0,
      'waterGoal': AppConstants.DEFAULT_WATER_GOAL,
      'dietCal': 0,
      'sportCal': 0,
      'sleepHours': 0,
      'dateText': ''
    };
  }

  private static pct(value: number, goal: number): number {
    if (goal <= 0) {
      return 0;
    }
    return Math.round(Math.min(value / goal, 1) * 100);
  }

  private static getPrefs(context: common.Context): Promise<preferences.Preferences> {
    const options: preferences.Options = { name: CardUpdater.FORM_PREFS_NAME };
    return preferences.getPreferences(context, options);
  }

  private static readFormIds(context: common.Context): Promise<string[]> {
    const options: preferences.Options = { name: CardUpdater.FORM_PREFS_NAME };
    return preferences.getPreferences(context, options).then((prefs: preferences.Preferences) => {
      return CardUpdater.parseIds(prefs.getSync(CardUpdater.FORM_IDS_KEY, '') as string);
    });
  }

  private static parseIds(raw: string): string[] {
    if (!raw) {
      return [];
    }
    return raw.split(',');
  }
}
