/**
 * 全局通用常量
 */
export class AppConstants {
  /** 日志域 */
  static readonly LOG_DOMAIN: number = 0x0001;
  /** 日志标签 */
  static readonly LOG_TAG: string = 'HealthMate';

  /** 默认步数目标 */
  static readonly DEFAULT_STEP_GOAL: number = 8000;
  /** 默认饮水目标 ml */
  static readonly DEFAULT_WATER_GOAL: number = 2000;
  /** 默认睡眠目标 小时 */
  static readonly DEFAULT_SLEEP_GOAL: number = 8;

  /** 每步平均步距（米） */
  static readonly AVG_STEP_LENGTH_M: number = 0.7;
  /** 每步平均消耗热量（千卡） */
  static readonly CALORIES_PER_STEP: number = 0.04;
}

/**
 * 主色板（浅色模式，深浅色适配在 M3 通过 resources 实现）
 */
export class AppColors {
  /** 主色：科技蓝 */
  static readonly PRIMARY: string = '#0A59F7';
  /** 页面背景 */
  static readonly PAGE_BG: string = '#F1F3F5';
  /** 卡片背景 */
  static readonly CARD_BG: string = '#FFFFFF';
  /** 强调-运动绿 */
  static readonly SPORT_GREEN: string = '#56C271';
  /** 强调-饮食橙 */
  static readonly DIET_ORANGE: string = '#FF9A2E';
  /** 强调-睡眠紫 */
  static readonly SLEEP_PURPLE: string = '#7B61FF';
  /** 强调-饮水青 */
  static readonly WATER_CYAN: string = '#00B8D4';
  /** 主文本 */
  static readonly TEXT_PRIMARY: string = '#182431';
  /** 次要文本 */
  static readonly TEXT_SECONDARY: string = '#99182431';
  /** 分隔线 */
  static readonly DIVIDER: string = '#0D182431';
  /** 图表底环 / 底色 */
  static readonly CHART_TRACK: string = '#0F182431';
}
