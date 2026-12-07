/**
 * 日期工具类
 */
export class DateUtils {
  private static readonly WEEK_NAMES: string[] =
    ['周日', '周一', '周二', '周三', '周四', '周五', '周六'];

  /**
   * 格式化为 yyyy-MM-dd
   */
  public static formatDate(timestamp: number): string {
    const date: Date = new Date(timestamp);
    const month: string = DateUtils.padZero(date.getMonth() + 1);
    const day: string = DateUtils.padZero(date.getDate());
    return `${date.getFullYear()}-${month}-${day}`;
  }

  /**
   * 格式化为 MM-dd
   */
  public static formatShortDate(timestamp: number): string {
    const date: Date = new Date(timestamp);
    return `${DateUtils.padZero(date.getMonth() + 1)}-${DateUtils.padZero(date.getDate())}`;
  }

  /**
   * 格式化为 HH:mm
   */
  public static formatTime(timestamp: number): string {
    const date: Date = new Date(timestamp);
    return `${DateUtils.padZero(date.getHours())}:${DateUtils.padZero(date.getMinutes())}`;
  }

  /**
   * 获取今日中文星期，如"周五"
   */
  public static getTodayWeekName(): string {
    return DateUtils.WEEK_NAMES[new Date().getDay()];
  }

  /**
   * 获取今日问候语
   */
  public static getGreeting(): string {
    const hour: number = new Date().getHours();
    if (hour < 6) {
      return '夜深了';
    } else if (hour < 12) {
      return '早上好';
    } else if (hour < 14) {
      return '中午好';
    } else if (hour < 18) {
      return '下午好';
    }
    return '晚上好';
  }

  /**
   * 获取最近 n 天的短日期标签（含今天，最后一位为"今天"）
   */
  public static getRecentDayLabels(n: number): string[] {
    const labels: string[] = [];
    const now: number = Date.now();
    const oneDayMs: number = 24 * 60 * 60 * 1000;
    for (let i = n - 1; i >= 0; i--) {
      if (i === 0) {
        labels.push('今天');
      } else {
        labels.push(DateUtils.formatShortDate(now - i * oneDayMs));
      }
    }
    return labels;
  }

  /**
   * 获取最近 n 天的时间戳数组（升序，最后一位为今天零点）
   */
  public static getRecentDayTimestamps(n: number): number[] {
    const stamps: number[] = [];
    const todayZero: number = DateUtils.getTodayZeroTimestamp();
    const oneDayMs: number = 24 * 60 * 60 * 1000;
    for (let i = n - 1; i >= 0; i--) {
      stamps.push(todayZero - i * oneDayMs);
    }
    return stamps;
  }

  /**
   * 获取今日零点时间戳
   */
  public static getTodayZeroTimestamp(): number {
    const now: Date = new Date();
    now.setHours(0, 0, 0, 0);
    return now.getTime();
  }

  /**
   * 秒数格式化为 HH:mm:ss（两位补零）
   */
  public static formatHms(totalSec: number): string {
    const h: number = Math.floor(totalSec / 3600);
    const m: number = Math.floor((totalSec % 3600) / 60);
    const s: number = totalSec % 60;
    return `${DateUtils.padZero(h)}:${DateUtils.padZero(m)}:${DateUtils.padZero(s)}`;
  }

  /**
   * 数字千分位格式化，如 8524 -> 8,524
   */
  public static formatNumber(value: number): string {
    return Math.round(value).toString().replace(/\B(?=(\d{3})+(?!\d))/g, ',');
  }

  private static padZero(value: number): string {
    return value < 10 ? `0${value}` : `${value}`;
  }
}
