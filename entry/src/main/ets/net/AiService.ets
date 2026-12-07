import { http } from '@kit.NetworkKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { AppConstants } from '../common/constants/AppConstants';
import { DateUtils } from '../common/utils/DateUtils';
import { AiConfig, DailyHealthSummary, UserProfile } from '../model/DataModels';
import { RuleEngine } from './RuleEngine';

/** LLM 请求体（OpenAI 兼容协议） */
interface LlmMessage {
  role: string;
  content: string;
}

interface LlmRequestBody {
  model: string;
  messages: LlmMessage[];
}

interface LlmChoice {
  message: LlmMessage;
}

interface LlmResponse {
  choices: LlmChoice[];
}

/**
 * AI 健康助手服务
 * - 有 Key：调用 LLM（OpenAI 兼容 chat/completions），系统提示词注入当日真实健康数据
 * - 无 Key 或请求失败：降级规则引擎（RuleEngine），UI 不受影响
 */
export class AiService {
  private static readonly CONNECT_TIMEOUT_MS: number = 15000;
  private static readonly READ_TIMEOUT_MS: number = 20000;

  public static async chat(question: string, config: AiConfig,
    profile: UserProfile, summary: DailyHealthSummary): Promise<string> {
    if (!config.apiKey) {
      hilog.info(AppConstants.LOG_DOMAIN, AppConstants.LOG_TAG, 'AI key empty, use rule engine');
      return RuleEngine.reply(question, profile, summary);
    }
    try {
      return await AiService.requestLlm(question, config, profile, summary);
    } catch (error) {
      const err = error as BusinessError;
      hilog.warn(AppConstants.LOG_DOMAIN, AppConstants.LOG_TAG,
        'LLM request failed, fallback to rule engine. code: %{public}d, msg: %{public}s',
        err.code, err.message);
      return '（当前 AI 服务不可用，已切换本地建议引擎）\n\n' + RuleEngine.reply(question, profile, summary);
    }
  }

  /**
   * 构建包含真实数据的系统提示词，调用 chat/completions
   */
  private static async requestLlm(question: string, config: AiConfig,
    profile: UserProfile, summary: DailyHealthSummary): Promise<string> {
    const systemPrompt: string =
      `你是一个运动健康助手，名叫"康伴AI"。请基于以下用户真实健康数据给出简洁、具体、可执行的建议（150字以内，分点）。` +
      `数据为空表示用户未记录。用户档案：${profile.gender === 1 ? '男' : '女'}，${profile.age}岁，` +
      `身高${profile.heightCm}cm，体重${profile.weightKg}kg；每日目标：步数${profile.stepGoal}，饮水${profile.waterGoal}ml，睡眠${profile.sleepGoal}小时。` +
      `今日数据（${summary.date}）：步数${summary.steps}，饮水${summary.waterMl}ml，睡眠${Math.round(summary.sleepHours * 10) / 10}小时，` +
      `饮食摄入${summary.dietCalories}千卡，运动消耗${summary.sportCalories}千卡。不要编造数据之外的信息。`;
    const body: LlmRequestBody = {
      model: config.model,
      messages: [
        { role: 'system', content: systemPrompt },
        { role: 'user', content: question }
      ]
    };
    const header: Record<string, string> = {
      'Content-Type': 'application/json',
      'Authorization': `Bearer ${config.apiKey}`
    };
    const httpRequest: http.HttpRequest = http.createHttp();
    try {
      const resp: http.HttpResponse = await httpRequest.request(config.apiUrl, {
        method: http.RequestMethod.POST,
        header: header,
        extraData: JSON.stringify(body),
        connectTimeout: AiService.CONNECT_TIMEOUT_MS,
        readTimeout: AiService.READ_TIMEOUT_MS
      });
      if (resp.responseCode !== 200) {
        throw new Error(`HTTP ${resp.responseCode}`);
      }
      const text: string = typeof resp.result === 'string' ? resp.result : JSON.stringify(resp.result);
      const json: LlmResponse = JSON.parse(text) as LlmResponse;
      const content: string = json.choices[0]?.message.content ?? '';
      if (!content) {
        throw new Error('empty LLM response');
      }
      return content;
    } finally {
      httpRequest.destroy();
    }
  }
}
