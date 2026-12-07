/**
 * 食物热量库（内置常见食物，每 100g 热量 kcal）
 * 单位换算：摄入热量 = kcalPer100g / 100 * grams
 */
export interface FoodItem {
  name: string;
  kcalPer100g: number;
  defaultGrams: number;
}

export class FoodLibrary {
  public static readonly ITEMS: FoodItem[] = [
    { name: '米饭', kcalPer100g: 116, defaultGrams: 200 },
    { name: '馒头', kcalPer100g: 223, defaultGrams: 100 },
    { name: '全麦面包', kcalPer100g: 246, defaultGrams: 60 },
    { name: '鸡蛋（水煮）', kcalPer100g: 144, defaultGrams: 50 },
    { name: '鸡胸肉', kcalPer100g: 133, defaultGrams: 150 },
    { name: '牛腱子肉', kcalPer100g: 143, defaultGrams: 120 },
    { name: '清蒸鲈鱼', kcalPer100g: 105, defaultGrams: 150 },
    { name: '虾（水煮）', kcalPer100g: 93, defaultGrams: 100 },
    { name: '豆腐', kcalPer100g: 81, defaultGrams: 150 },
    { name: '牛奶', kcalPer100g: 54, defaultGrams: 250 },
    { name: '无糖酸奶', kcalPer100g: 62, defaultGrams: 200 },
    { name: '燕麦片（干）', kcalPer100g: 367, defaultGrams: 40 },
    { name: '红薯', kcalPer100g: 99, defaultGrams: 150 },
    { name: '玉米', kcalPer100g: 106, defaultGrams: 180 },
    { name: '西兰花', kcalPer100g: 27, defaultGrams: 150 },
    { name: '番茄', kcalPer100g: 15, defaultGrams: 150 },
    { name: '黄瓜', kcalPer100g: 16, defaultGrams: 150 },
    { name: '生菜沙拉（少酱）', kcalPer100g: 35, defaultGrams: 150 },
    { name: '苹果', kcalPer100g: 53, defaultGrams: 200 },
    { name: '香蕉', kcalPer100g: 93, defaultGrams: 120 },
    { name: '橙子', kcalPer100g: 48, defaultGrams: 180 },
    { name: '拿铁咖啡', kcalPer100g: 43, defaultGrams: 300 },
    { name: '豆浆（无糖）', kcalPer100g: 31, defaultGrams: 250 },
    { name: '坚果混合', kcalPer100g: 607, defaultGrams: 25 },
    { name: '薯条', kcalPer100g: 312, defaultGrams: 100 },
    { name: '蛋糕', kcalPer100g: 348, defaultGrams: 80 },
    { name: '方便面', kcalPer100g: 436, defaultGrams: 100 }
  ];

  /**
   * 按关键词过滤食物（包含匹配）
   */
  public static search(keyword: string): FoodItem[] {
    if (keyword.length === 0) {
      return FoodLibrary.ITEMS;
    }
    return FoodLibrary.ITEMS.filter((item: FoodItem) => item.name.includes(keyword));
  }

  /**
   * 计算摄入热量
   */
  public static calcCalories(item: FoodItem, grams: number): number {
    return Math.round(item.kcalPer100g / 100 * grams);
  }
}
