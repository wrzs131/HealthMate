import { AppConstants } from '../common/constants/AppConstants';
import { DateUtils } from '../common/utils/DateUtils';
import { DailyHealthSummary, UserProfile } from '../model/DataModels';

/**
 * 规则引擎：LLM 不可用（无 Key / 网络 / 接口异常）时的降级建议生成
 * 完全基于当日真实数据（传感器步数 + 用户手动录入）给出建议
 */
export class RuleEngine {
  public static reply(question: string, profile: UserProfile, summary: DailyHealthSummary): string {
    const q: string = question.toLowerCase();
    if (q.indexOf('睡眠') >= 0 || q.indexOf('睡觉') >= 0 || q.indexOf('rest') >= 0) {
      return RuleEngine.sleepAdvice(profile, summary);
    }
    if (q.indexOf('喝水') >= 0 || q.indexOf('饮水') >= 0 || q.indexOf('水') >= 0 || q.indexOf('water') >= 0) {
      return RuleEngine.waterAdvice(profile, summary);
    }
    if (q.indexOf('吃') >= 0 || q.indexOf('饮食') >= 0 || q.indexOf('热量') >= 0
      || q.indexOf('摄入') >= 0 || q.indexOf('卡路里') >= 0) {
      return RuleEngine.dietAdvice(profile, summary);
    }
    if (q.indexOf('步') >= 0 || q.indexOf('走') >= 0 || q.indexOf('跑') >= 0
      || q.indexOf('运动') >= 0 || q.indexOf('锻炼') >= 0) {
      return RuleEngine.sportAdvice(profile, summary);
    }
    if (q.indexOf('减肥') >= 0 || q.indexOf('体重') >= 0) {
      return RuleEngine.weightAdvice(profile, summary);
    }
    if (q.indexOf('你好') >= 0 || q.indexOf('介绍') >= 0 || q.indexOf('你是谁') >= 0) {
      return `你好，我是康伴 AI 健康助手。我可以基于你的真实健康数据（步数、饮水、睡眠、饮食）给出个性化建议。\n今天：步数 ${DateUtils.formatNumber(summary.steps)}，饮水 ${summary.waterMl}ml，睡眠 ${Math.round(summary.sleepHours * 10) / 10}h，摄入 ${summary.dietCalories}kcal。可以试着问我：\n· 我今天运动量够吗？\n· 我该多喝水吗？\n· 睡眠不足怎么办？`;
    }
    return RuleEngine.overallAdvice(profile, summary);
  }

  private static sleepAdvice(profile: UserProfile, summary: DailyHealthSummary): string {
    const lines: string[] = [];
    lines.push(`【睡眠分析】`);
    if (summary.sleepHours <= 0) {
      lines.push(`你今天还没有记录睡眠时长。建议在首页"睡眠"卡片手动录入，我才能给出针对性分析。`);
    } else if (summary.sleepHours < profile.sleepGoal) {
      lines.push(`今天睡眠 ${Math.round(summary.sleepHours * 10) / 10} 小时，低于你的目标 ${profile.sleepGoal} 小时。`);
      lines.push(`建议：固定入睡时间，睡前 1 小时远离手机屏幕，午后避免咖啡因。`);
    } else {
      lines.push(`今天睡眠 ${Math.round(summary.sleepHours * 10) / 10} 小时，已达到目标 ${profile.sleepGoal} 小时，继续保持规律作息。`);
    }
    return lines.join('\n');
  }

  private static waterAdvice(profile: UserProfile, summary: DailyHealthSummary): string {
    const lines: string[] = [];
    lines.push(`【饮水分析】`);
    if (summary.waterMl <= 0) {
      lines.push(`你今天还没有饮水记录。建议从现在开始每 1~2 小时喝一杯水（约 150ml）。`);
    } else if (summary.waterMl < profile.waterGoal) {
      const remain: number = profile.waterGoal - summary.waterMl;
      lines.push(`今日已饮水 ${summary.waterMl}ml，距目标 ${profile.waterGoal}ml 还差 ${remain}ml（约 ${Math.ceil(remain / 150)} 杯）。`);
      lines.push(`建议：少量多次饮用，运动后及时补水，睡前 1 小时少喝以免影响睡眠。`);
    } else {
      lines.push(`今日饮水 ${summary.waterMl}ml，已达成 ${profile.waterGoal}ml 目标，别过量饮水哦。`);
    }
    return lines.join('\n');
  }

  private static dietAdvice(profile: UserProfile, summary: DailyHealthSummary): string {
    const lines: string[] = [];
    lines.push(`【饮食分析】`);
    if (summary.dietCalories <= 0) {
      lines.push(`今天还没有饮食记录，去"饮食"页手动记录三餐，我会帮你分析热量收支。`);
    } else {
      const bmr: number = RuleEngine.calcBmr(profile);
      const net: number = summary.dietCalories - summary.sportCalories;
      lines.push(`今日摄入 ${summary.dietCalories}kcal，运动消耗 ${summary.sportCalories}kcal，净摄入 ${net}kcal。`);
      lines.push(`你的基础代谢约 ${bmr}kcal/天。${net > bmr + 300 ? '净摄入偏高，建议减少精制碳水与油炸食品。' : '热量收支基本合理，注意蛋白质与蔬菜的摄入比例。'}`);
    }
    return lines.join('\n');
  }

  private static sportAdvice(profile: UserProfile, summary: DailyHealthSummary): string {
    const lines: string[] = [];
    lines.push(`【运动分析】`);
    const pct: number = profile.stepGoal > 0 ? Math.round(Math.min(summary.steps / profile.stepGoal, 1) * 100) : 0;
    lines.push(`今日步数 ${DateUtils.formatNumber(summary.steps)} 步，完成目标的 ${pct}%（目标 ${DateUtils.formatNumber(profile.stepGoal)} 步）。`);
    if (pct >= 100) {
      lines.push(`步数目标已达成，注意运动后拉伸放松。`);
    } else if (pct >= 60) {
      lines.push(`还差 ${DateUtils.formatNumber(profile.stepGoal - summary.steps)} 步达标，建议饭后散步 20~30 分钟补足。`);
    } else {
      lines.push(`当前活动量偏低，建议每小时起身活动 5 分钟，并进行 30 分钟快走或慢跑。`);
    }
    if (summary.sportCalories > 0) {
      lines.push(`今日运动记录已消耗 ${summary.sportCalories}kcal，加油！`);
    }
    return lines.join('\n');
  }

  private static weightAdvice(profile: UserProfile, summary: DailyHealthSummary): string {
    const bmi: number = profile.weightKg / Math.pow(profile.heightCm / 100, 2);
    const lines: string[] = [];
    lines.push(`【体重管理】`);
    lines.push(`你的 BMI 为 ${Math.round(bmi * 10) / 10}（身高 ${profile.heightCm}cm / 体重 ${profile.weightKg}kg）。`);
    if (bmi < 18.5) {
      lines.push(`体重偏轻，重点是增加优质蛋白与力量训练，而非单纯多吃。`);
    } else if (bmi < 24) {
      lines.push(`体重在正常区间，保持"吃动平衡"即可：净摄入接近基础代谢 ${RuleEngine.calcBmr(profile)}kcal。`);
    } else {
      lines.push(`体重偏高，建议每周减重不超过 0.5kg：每日制造约 300~500kcal 热量缺口，配合每周 150 分钟中等强度有氧运动。`);
    }
    lines.push(`今日数据：摄入 ${summary.dietCalories}kcal / 消耗 ${summary.sportCalories}kcal / 步数 ${DateUtils.formatNumber(summary.steps)}。`);
    return lines.join('\n');
  }

  private static overallAdvice(profile: UserProfile, summary: DailyHealthSummary): string {
    const lines: string[] = [];
    lines.push(`【今日健康小结】${summary.date}`);
    const pct: number = profile.stepGoal > 0 ? Math.round(Math.min(summary.steps / profile.stepGoal, 1) * 100) : 0;
    lines.push(`· 步数：${DateUtils.formatNumber(summary.steps)} 步（目标完成 ${pct}%）`);
    lines.push(`· 饮水：${summary.waterMl}ml / ${profile.waterGoal}ml`);
    lines.push(`· 睡眠：${Math.round(summary.sleepHours * 10) / 10}h / ${profile.sleepGoal}h`);
    lines.push(`· 热量：摄入 ${summary.dietCalories}kcal，运动消耗 ${summary.sportCalories}kcal`);
    const todo: string[] = [];
    if (summary.steps < profile.stepGoal) {
      todo.push(`补走 ${DateUtils.formatNumber(profile.stepGoal - summary.steps)} 步`);
    }
    if (summary.waterMl < profile.waterGoal) {
      todo.push(`补 ${Math.ceil((profile.waterGoal - summary.waterMl) / 150)} 杯水`);
    }
    if (summary.sleepHours < profile.sleepGoal && summary.sleepHours > 0) {
      todo.push('今晚早睡 30 分钟');
    }
    if (todo.length === 0) {
      lines.push('各项指标都达成，做得很棒，继续保持！');
    } else {
      lines.push(`建议优先完成：${todo.join('、')}。`);
    }
    return lines.join('\n');
  }

  /**
   * 基础代谢估算（Mifflin-St Jeor 公式）
   */
  private static calcBmr(profile: UserProfile): number {
    const base: number = 10 * profile.weightKg + 6.25 * profile.heightCm - 5 * profile.age;
    return Math.round(profile.gender === 1 ? base + 5 : base - 161);
  }
}
