/**
 * 日期与时间工具。所有业务日期统一使用 YYYY-MM-DD 本地日期键。
 */
export class DateUtil {
  private static readonly WEEKDAYS: string[] = ['周日', '周一', '周二', '周三', '周四', '周五', '周六'];
  private static readonly WEEKDAYS_SHORT: string[] = ['日', '一', '二', '三', '四', '五', '六'];

  static pad(value: number): string {
    return value < 10 ? `0${value}` : `${value}`;
  }

  static dateKey(date: Date): string {
    return `${date.getFullYear()}-${DateUtil.pad(date.getMonth() + 1)}-${DateUtil.pad(date.getDate())}`;
  }

  static todayKey(): string {
    return DateUtil.dateKey(new Date());
  }

  static parseDate(key: string): Date {
    const parts: string[] = key.split('-');
    if (parts.length !== 3) {
      return new Date();
    }
    return new Date(Number(parts[0]), Number(parts[1]) - 1, Number(parts[2]));
  }

  static addDays(base: Date, days: number): Date {
    const next = new Date(base.getTime());
    next.setDate(next.getDate() + days);
    return next;
  }

  static weekday(date: Date): string {
    return DateUtil.WEEKDAYS[date.getDay()];
  }

  static weekdayShort(date: Date): string {
    return DateUtil.WEEKDAYS_SHORT[date.getDay()];
  }

  static monthDay(date: Date): string {
    return `${date.getMonth() + 1}月${date.getDate()}日`;
  }

  static monthDayNumeric(date: Date): string {
    return `${DateUtil.pad(date.getMonth() + 1)}.${DateUtil.pad(date.getDate())}`;
  }

  static fullDate(date: Date): string {
    return `${date.getFullYear()}年${date.getMonth() + 1}月${date.getDate()}日`;
  }

  static greeting(): string {
    const hour = new Date().getHours();
    if (hour < 6) {
      return '夜深了';
    }
    if (hour < 11) {
      return '早上好';
    }
    if (hour < 14) {
      return '中午好';
    }
    if (hour < 18) {
      return '下午好';
    }
    return '晚上好';
  }

  static startOfWeek(base: Date): Date {
    const day = base.getDay();
    const diff = day === 0 ? -6 : 1 - day;
    const monday = DateUtil.addDays(base, diff);
    monday.setHours(0, 0, 0, 0);
    return monday;
  }

  static currentWeek(): Date[] {
    const monday = DateUtil.startOfWeek(new Date());
    const days: Date[] = [];
    for (let i = 0; i < 7; i++) {
      days.push(DateUtil.addDays(monday, i));
    }
    return days;
  }

  static weekStartKey(): string {
    return DateUtil.dateKey(DateUtil.startOfWeek(new Date()));
  }

  static weekEndKey(): string {
    return DateUtil.dateKey(DateUtil.addDays(DateUtil.startOfWeek(new Date()), 6));
  }

  static isInCurrentWeek(dateKey: string): boolean {
    return dateKey >= DateUtil.weekStartKey() && dateKey <= DateUtil.weekEndKey();
  }

  static relative(iso: string): string {
    const then = new Date(iso);
    const diff = Date.now() - then.getTime();
    if (diff < 0) {
      return '刚刚';
    }
    const minute = 60 * 1000;
    const hour = 60 * minute;
    const day = 24 * hour;
    if (diff < minute) {
      return '刚刚';
    }
    if (diff < hour) {
      return `${Math.floor(diff / minute)} 分钟前`;
    }
    if (diff < day) {
      return `${Math.floor(diff / hour)} 小时前`;
    }
    if (diff < 2 * day) {
      return '昨天';
    }
    if (diff < 7 * day) {
      return `${Math.floor(diff / day)} 天前`;
    }
    return DateUtil.monthDay(then);
  }

  static nowMinutes(): number {
    const now = new Date();
    return now.getHours() * 60 + now.getMinutes();
  }

  static toMinutes(time: string): number {
    const parts: string[] = time.split(':');
    if (parts.length !== 2) {
      return 0;
    }
    return Number(parts[0]) * 60 + Number(parts[1]);
  }

  static durationMinutes(start: string, end: string): number {
    return Math.max(0, DateUtil.toMinutes(end) - DateUtil.toMinutes(start));
  }

  static formatDuration(minutes: number): string {
    if (minutes < 60) {
      return `${minutes} 分钟`;
    }
    const hours = minutes / 60;
    const rounded = Math.round(hours * 10) / 10;
    return `${rounded} 小时`;
  }
}
