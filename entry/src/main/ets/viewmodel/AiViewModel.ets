import { AiService } from '../net/AiService';
import { BusinessError } from '@kit.BasicServicesKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { AppConstants } from '../common/constants/AppConstants';
import { DateUtils } from '../common/utils/DateUtils';
import { AiChatMessage, AiConfig, DailyHealthSummary, UserProfile } from '../model/DataModels';
import { DbStore } from '../store/DbStore';
import { SettingsStore } from '../store/SettingsStore';

/**
 * AI 健康助手 ViewModel
 * 基于当日真实数据（传感器步数 + 手动录入）生成建议；LLM 无 Key/失败时降级规则引擎
 */
@ObservedV2
export class AiViewModel {
  private static instance?: AiViewModel;

  public static getInstance(): AiViewModel {
    if (!AiViewModel.instance) {
      AiViewModel.instance = new AiViewModel();
    }
    return AiViewModel.instance;
  }

  /** 对话消息列表 */
  @Trace messages: AiChatMessage[] = [];
  /** 是否正在等待回复 */
  @Trace sending: boolean = false;
  /** AI 服务配置 */
  @Trace config: AiConfig = {
    apiKey: '',
    apiUrl: 'https://dashscope.aliyuncs.com/compatible-mode/v1/chat/completions',
    model: 'qwen-turbo'
  };
  /** 是否展示配置面板 */
  @Trace showConfig: boolean = false;

  private nextId: number = 1;
  private profile?: UserProfile;
  private summary?: DailyHealthSummary;
  private inited: boolean = false;

  /**
   * 初始化：读取配置与当日真实数据，生成开场白（仅一次）
   */
  public async init(): Promise<void> {
    if (this.inited) {
      return;
    }
    this.inited = true;
    try {
      this.config = await SettingsStore.getInstance().getAiConfig();
      this.profile = await SettingsStore.getInstance().getProfile();
      const summaries: DailyHealthSummary[] = await DbStore.getInstance().getRecentDailySummaries(1);
      this.summary = summaries.length > 0
        ? summaries[summaries.length - 1]
        : { date: DateUtils.formatDate(Date.now()), steps: 0, sleepHours: 0, waterMl: 0, dietCalories: 0, sportCalories: 0 };
      this.messages.push({
        id: this.nextId++,
        role: 'assistant',
        content: `${DateUtils.getGreeting()}！我是康伴 AI 健康助手。\n我已读取你的今日真实数据：步数 ${DateUtils.formatNumber(this.summary.steps)}、饮水 ${this.summary.waterMl}ml、睡眠 ${Math.round(this.summary.sleepHours * 10) / 10}h、摄入 ${this.summary.dietCalories}kcal。\n你可以问我："我今天运动量够吗？""睡眠不足怎么办？"`
      });
    } catch (error) {
      const businessError = error as BusinessError;
      hilog.error(AppConstants.LOG_DOMAIN, AppConstants.LOG_TAG,
        'AiViewModel init failed, code: %{public}d, msg: %{public}s',
        businessError.code, businessError.message);
    }
  }

  /**
   * 发送问题：先追加用户消息，等待回复后追加助手消息
   */
  public async send(text: string): Promise<void> {
    const question: string = text.trim();
    if (!question || this.sending) {
      return;
    }
    this.messages.push({ id: this.nextId++, role: 'user', content: question });
    this.sending = true;
    try {
      const reply: string = await AiService.chat(
        question, this.config, this.profile!, this.summary!
      );
      this.messages.push({ id: this.nextId++, role: 'assistant', content: reply });
    } catch (error) {
      const businessError = error as BusinessError;
      hilog.error(AppConstants.LOG_DOMAIN, AppConstants.LOG_TAG,
        'AI chat failed, code: %{public}d', businessError.code);
      this.messages.push({
        id: this.nextId++,
        role: 'assistant',
        content: '抱歉，生成建议时出现问题，请稍后重试。'
      });
    } finally {
      this.sending = false;
    }
  }

  /**
   * 保存 AI 配置（Key/地址/模型）
   */
  public async saveConfig(apiKey: string, apiUrl: string, model: string): Promise<void> {
    this.config = { apiKey: apiKey.trim(), apiUrl: apiUrl.trim(), model: model.trim() };
    await SettingsStore.getInstance().saveAiConfig(this.config);
    this.showConfig = false;
  }
}
