/**
 * 数据模型定义
 */

/** 运动类型 */
export enum SportType {
  RUN = 0,
  WALK = 1,
  RIDE = 2
}

/** 餐次类型 */
export enum MealType {
  BREAKFAST = 0,
  LUNCH = 1,
  DINNER = 2,
  SNACK = 3
}

/** 用户信息 */
export interface UserProfile {
  nickname: string;
  gender: number;
  age: number;
  heightCm: number;
  weightKg: number;
  stepGoal: number;
  waterGoal: number;
  sleepGoal: number;
}

/** 运动记录 */
export interface SportRecord {
  id: number;
  type: SportType;
  startTime: number;
  durationSec: number;
  steps: number;
  distanceM: number;
  calories: number;
}

/** 饮食记录 */
export interface DietRecord {
  id: number;
  mealType: MealType;
  foodName: string;
  calories: number;
  grams: number;
  recordDate: string;
  source: 'manual' | 'ai';
}

/** 每日健康汇总数据（首页看板用） */
export interface DailyHealthSummary {
  date: string;
  steps: number;
  sleepHours: number;
  waterMl: number;
  dietCalories: number;
  sportCalories: number;
}

/** AI 服务配置（OpenAI 兼容协议，Key 为空时降级规则引擎） */
export interface AiConfig {
  apiKey: string;
  apiUrl: string;
  model: string;
}

/** AI 对话消息 */
export interface AiChatMessage {
  id: number;
  role: string; // 'user' | 'assistant'
  content: string;
}
