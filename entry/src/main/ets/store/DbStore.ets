import { relationalStore } from '@kit.ArkData';
import { common } from '@kit.AbilityKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { AppConstants } from '../common/constants/AppConstants';
import { DateUtils } from '../common/utils/DateUtils';
import { DailyHealthSummary, DietRecord, MealType, SportRecord, SportType } from '../model/DataModels';

/**
 * 结构化数据存储（RelationalStore）
 * 表：daily_stats（每日汇总）/ sport_records（运动记录）/ diet_records（饮食记录）
 * 所有数据均来自真实来源：传感器采集或用户手动录入
 */
export class DbStore {
  private static instance?: DbStore;
  private rdb?: relationalStore.RdbStore;
  private initPromise?: Promise<void>;
  /** 上下文注入（FormExtensionAbility 等非 UIAbility 环境使用） */
  private contextOverride?: common.Context;

  private constructor() {
  }

  /**
   * 注入上下文：供服务卡片 FormExtensionAbility 环境下读取数据库
   */
  public setContext(context: common.Context): void {
    this.contextOverride = context;
  }

  public static getInstance(): DbStore {
    if (!DbStore.instance) {
      DbStore.instance = new DbStore();
    }
    return DbStore.instance;
  }

  public async ensureInit(): Promise<void> {
    if (!this.initPromise) {
      this.initPromise = this.doInit();
    }
    await this.initPromise;
  }

  private async doInit(): Promise<void> {
    const context: common.Context | undefined =
      this.contextOverride ?? AppStorage.get<common.UIAbilityContext>('abilityContext');
    if (!context) {
      throw new Error('ability context not ready');
    }
    const config: relationalStore.StoreConfig = {
      name: 'healthmate.db',
      securityLevel: relationalStore.SecurityLevel.S1
    };
    this.rdb = await relationalStore.getRdbStore(context, config);
    await this.rdb.executeSql(`CREATE TABLE IF NOT EXISTS daily_stats (
      date TEXT PRIMARY KEY,
      steps INTEGER DEFAULT 0,
      water_ml INTEGER DEFAULT 0,
      sleep_min INTEGER DEFAULT 0,
      diet_cal INTEGER DEFAULT 0,
      sport_cal INTEGER DEFAULT 0
    )`);
    await this.rdb.executeSql(`CREATE TABLE IF NOT EXISTS sport_records (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      type INTEGER,
      start_time INTEGER,
      duration_sec INTEGER,
      steps INTEGER,
      distance_m INTEGER,
      calories INTEGER
    )`);
    await this.rdb.executeSql(`CREATE TABLE IF NOT EXISTS diet_records (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      meal_type INTEGER,
      food_name TEXT,
      calories INTEGER,
      grams INTEGER,
      record_date TEXT,
      source TEXT
    )`);
    hilog.info(AppConstants.LOG_DOMAIN, AppConstants.LOG_TAG, 'DbStore initialized');
  }

  private emptySummary(date: string): DailyHealthSummary {
    return { date: date, steps: 0, sleepHours: 0, waterMl: 0, dietCalories: 0, sportCalories: 0 };
  }

  // ==================== 每日汇总 ====================

  private async readDaily(date: string): Promise<DailyHealthSummary> {
    const rdb: relationalStore.RdbStore = this.rdb!;
    const pred: relationalStore.RdbPredicates = new relationalStore.RdbPredicates('daily_stats');
    pred.equalTo('date', date);
    const rs: relationalStore.ResultSet = await rdb.query(pred);
    let summary: DailyHealthSummary = this.emptySummary(date);
    while (rs.goToNextRow()) {
      summary = {
        date: date,
        steps: rs.getLong(rs.getColumnIndex('steps')),
        sleepHours: rs.getLong(rs.getColumnIndex('sleep_min')) / 60,
        waterMl: rs.getLong(rs.getColumnIndex('water_ml')),
        dietCalories: rs.getLong(rs.getColumnIndex('diet_cal')),
        sportCalories: rs.getLong(rs.getColumnIndex('sport_cal'))
      };
    }
    rs.close();
    return summary;
  }

  private async writeDaily(summary: DailyHealthSummary): Promise<void> {
    const rdb: relationalStore.RdbStore = this.rdb!;
    const pred: relationalStore.RdbPredicates = new relationalStore.RdbPredicates('daily_stats');
    pred.equalTo('date', summary.date);
    const rs: relationalStore.ResultSet = await rdb.query(pred);
    const exists: boolean = rs.rowCount > 0;
    rs.close();
    if (exists) {
      const bucket: relationalStore.ValuesBucket = {
        'steps': summary.steps,
        'water_ml': summary.waterMl,
        'sleep_min': Math.round(summary.sleepHours * 60),
        'diet_cal': summary.dietCalories,
        'sport_cal': summary.sportCalories
      };
      await rdb.update(bucket, pred);
    } else {
      const bucket: relationalStore.ValuesBucket = {
        'date': summary.date,
        'steps': summary.steps,
        'water_ml': summary.waterMl,
        'sleep_min': Math.round(summary.sleepHours * 60),
        'diet_cal': summary.dietCalories,
        'sport_cal': summary.sportCalories
      };
      await rdb.insert('daily_stats', bucket);
    }
  }

  /**
   * 写入当日步数绝对值（传感器实时累计驱动）
   */
  public async setDailySteps(date: string, steps: number): Promise<void> {
    await this.ensureInit();
    const summary: DailyHealthSummary = await this.readDaily(date);
    summary.steps = steps;
    await this.writeDaily(summary);
  }

  /**
   * 饮水累加
   */
  public async addDailyWater(date: string, addMl: number): Promise<void> {
    await this.ensureInit();
    const summary: DailyHealthSummary = await this.readDaily(date);
    summary.waterMl = Math.max(summary.waterMl + addMl, 0);
    await this.writeDaily(summary);
  }

  /**
   * 设置睡眠时长（小时，用户手动录入）
   */
  public async setDailySleep(date: string, hours: number): Promise<void> {
    await this.ensureInit();
    const summary: DailyHealthSummary = await this.readDaily(date);
    summary.sleepHours = Math.max(hours, 0);
    await this.writeDaily(summary);
  }

  /**
   * 热量增减（diet：饮食摄入；sport：运动消耗）
   */
  public async addDailyCalories(date: string, dietCalAdd: number, sportCalAdd: number): Promise<void> {
    await this.ensureInit();
    const summary: DailyHealthSummary = await this.readDaily(date);
    summary.dietCalories = Math.max(summary.dietCalories + dietCalAdd, 0);
    summary.sportCalories = Math.max(summary.sportCalories + sportCalAdd, 0);
    await this.writeDaily(summary);
  }

  /**
   * 最近 n 天每日汇总（缺失日期补零，不造假数据）
   */
  public async getRecentDailySummaries(n: number): Promise<DailyHealthSummary[]> {
    await this.ensureInit();
    const stamps: number[] = DateUtils.getRecentDayTimestamps(n);
    const dates: string[] = stamps.map((s: number) => DateUtils.formatDate(s));
    const rdb: relationalStore.RdbStore = this.rdb!;
    const pred: relationalStore.RdbPredicates = new relationalStore.RdbPredicates('daily_stats');
    pred.greaterThanOrEqualTo('date', dates[0]);
    const rs: relationalStore.ResultSet = await rdb.query(pred);
    const map: Map<string, DailyHealthSummary> = new Map();
    while (rs.goToNextRow()) {
      const date: string = rs.getString(rs.getColumnIndex('date'));
      map.set(date, {
        date: date,
        steps: rs.getLong(rs.getColumnIndex('steps')),
        sleepHours: rs.getLong(rs.getColumnIndex('sleep_min')) / 60,
        waterMl: rs.getLong(rs.getColumnIndex('water_ml')),
        dietCalories: rs.getLong(rs.getColumnIndex('diet_cal')),
        sportCalories: rs.getLong(rs.getColumnIndex('sport_cal'))
      });
    }
    rs.close();
    return dates.map((d: string) => {
      const found: DailyHealthSummary | undefined = map.get(d);
      return found ?? this.emptySummary(d);
    });
  }

  // ==================== 运动记录 ====================

  public async insertSportRecord(record: SportRecord): Promise<void> {
    await this.ensureInit();
    const rdb: relationalStore.RdbStore = this.rdb!;
    const bucket: relationalStore.ValuesBucket = {
      'type': record.type,
      'start_time': record.startTime,
      'duration_sec': record.durationSec,
      'steps': record.steps,
      'distance_m': record.distanceM,
      'calories': record.calories
    };
    await rdb.insert('sport_records', bucket);
    // 运动步数计入当日步数（取较大值，避免覆盖传感器日累计）
    const date: string = DateUtils.formatDate(record.startTime);
    const summary: DailyHealthSummary = await this.readDaily(date);
    summary.steps = Math.max(summary.steps, record.steps);
    summary.sportCalories = Math.max(summary.sportCalories + record.calories, record.calories);
    await this.writeDaily(summary);
  }

  public async getRecentSportRecords(limit: number): Promise<SportRecord[]> {
    await this.ensureInit();
    const rdb: relationalStore.RdbStore = this.rdb!;
    const pred: relationalStore.RdbPredicates = new relationalStore.RdbPredicates('sport_records');
    pred.orderByDesc('start_time');
    pred.limitAs(limit);
    const rs: relationalStore.ResultSet = await rdb.query(pred);
    const list: SportRecord[] = [];
    while (rs.goToNextRow()) {
      list.push({
        id: rs.getLong(rs.getColumnIndex('id')),
        type: rs.getLong(rs.getColumnIndex('type')) as SportType,
        startTime: rs.getLong(rs.getColumnIndex('start_time')),
        durationSec: rs.getLong(rs.getColumnIndex('duration_sec')),
        steps: rs.getLong(rs.getColumnIndex('steps')),
        distanceM: rs.getLong(rs.getColumnIndex('distance_m')),
        calories: rs.getLong(rs.getColumnIndex('calories'))
      });
    }
    rs.close();
    return list;
  }

  // ==================== 饮食记录 ====================

  public async insertDietRecord(record: DietRecord): Promise<void> {
    await this.ensureInit();
    const rdb: relationalStore.RdbStore = this.rdb!;
    const bucket: relationalStore.ValuesBucket = {
      'meal_type': record.mealType,
      'food_name': record.foodName,
      'calories': record.calories,
      'grams': record.grams,
      'record_date': record.recordDate,
      'source': record.source
    };
    await rdb.insert('diet_records', bucket);
    await this.addDailyCalories(record.recordDate, record.calories, 0);
  }

  public async getDietRecordsByDate(date: string): Promise<DietRecord[]> {
    await this.ensureInit();
    const rdb: relationalStore.RdbStore = this.rdb!;
    const pred: relationalStore.RdbPredicates = new relationalStore.RdbPredicates('diet_records');
    pred.equalTo('record_date', date);
    pred.orderByAsc('meal_type');
    const rs: relationalStore.ResultSet = await rdb.query(pred);
    const list: DietRecord[] = [];
    while (rs.goToNextRow()) {
      list.push({
        id: rs.getLong(rs.getColumnIndex('id')),
        mealType: rs.getLong(rs.getColumnIndex('meal_type')) as MealType,
        foodName: rs.getString(rs.getColumnIndex('food_name')),
        calories: rs.getLong(rs.getColumnIndex('calories')),
        grams: rs.getLong(rs.getColumnIndex('grams')),
        recordDate: rs.getString(rs.getColumnIndex('record_date')),
        source: rs.getString(rs.getColumnIndex('source')) === 'ai' ? 'ai' : 'manual'
      });
    }
    rs.close();
    return list;
  }

  public async getDietRecordById(id: number): Promise<DietRecord | null> {
    await this.ensureInit();
    const rdb: relationalStore.RdbStore = this.rdb!;
    const pred: relationalStore.RdbPredicates = new relationalStore.RdbPredicates('diet_records');
    pred.equalTo('id', id);
    const rs: relationalStore.ResultSet = await rdb.query(pred);
    let record: DietRecord | null = null;
    while (rs.goToNextRow()) {
      record = {
        id: id,
        mealType: rs.getLong(rs.getColumnIndex('meal_type')) as MealType,
        foodName: rs.getString(rs.getColumnIndex('food_name')),
        calories: rs.getLong(rs.getColumnIndex('calories')),
        grams: rs.getLong(rs.getColumnIndex('grams')),
        recordDate: rs.getString(rs.getColumnIndex('record_date')),
        source: rs.getString(rs.getColumnIndex('source')) === 'ai' ? 'ai' : 'manual'
      };
    }
    rs.close();
    return record;
  }

  /**
   * 删除饮食记录，并同步扣减当日摄入
   */
  public async deleteDietRecord(record: DietRecord): Promise<void> {
    await this.ensureInit();
    const rdb: relationalStore.RdbStore = this.rdb!;
    const pred: relationalStore.RdbPredicates = new relationalStore.RdbPredicates('diet_records');
    pred.equalTo('id', record.id);
    await rdb.delete(pred);
    await this.addDailyCalories(record.recordDate, -record.calories, 0);
  }
}
