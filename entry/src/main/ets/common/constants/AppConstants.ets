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
 * 主色板：引用资源色（base/dark 双套定义），深浅色跟随系统自动切换
 * Canvas 场景请使用 ColorResolver.toCanvasColor() 解析为实际色值
 */
export class AppColors {
  /** 主色：科技蓝 */
  static readonly PRIMARY: Resource = $r('app.color.app_primary');
  /** 页面背景 */
  static readonly PAGE_BG: Resource = $r('app.color.app_page_bg');
  /** 卡片背景 */
  static readonly CARD_BG: Resource = $r('app.color.app_card_bg');
  /** 强调-运动绿 */
  static readonly SPORT_GREEN: Resource = $r('app.color.app_sport_green');
  /** 强调-饮食橙 */
  static readonly DIET_ORANGE: Resource = $r('app.color.app_diet_orange');
  /** 强调-睡眠紫 */
  static readonly SLEEP_PURPLE: Resource = $r('app.color.app_sleep_purple');
  /** 强调-饮水青 */
  static readonly WATER_CYAN: Resource = $r('app.color.app_water_cyan');
  /** 主文本 */
  static readonly TEXT_PRIMARY: Resource = $r('app.color.app_text_primary');
  /** 次要文本 */
  static readonly TEXT_SECONDARY: Resource = $r('app.color.app_text_secondary');
  /** 分隔线 */
  static readonly DIVIDER: Resource = $r('app.color.app_divider');
  /** 图表底环 / 底色 */
  static readonly CHART_TRACK: Resource = $r('app.color.app_chart_track');
}
