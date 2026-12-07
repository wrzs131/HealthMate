import { AppColors } from '../common/constants/AppConstants';
import { DateUtils } from '../common/utils/DateUtils';
import { FoodItem, FoodLibrary } from '../model/FoodLibrary';
import { DietRecord, MealType } from '../model/DataModels';
import { DietViewModel } from '../viewmodel/DietViewModel';

/**
 * 添加饮食页（NavDestination 路由页）
 * 真实数据：用户从内置食物库选择 + 输入克数，热量按库值换算
 */
@ComponentV2
export struct AddDietPage {
  @Consumer('pathStack') pathStack: NavPathStack = new NavPathStack();
  /** 选中的餐次 */
  @Local mealType: MealType = MealType.BREAKFAST;
  /** 搜索关键词 */
  @Local searchText: string = '';
  /** 选中的食物 */
  @Local selectedFood: FoodItem | null = null;
  /** 克数输入 */
  @Local gramsText: string = '';
  /** 过滤后的食物列表 */
  @Local filteredFoods: FoodItem[] = FoodLibrary.ITEMS;

  aboutToAppear(): void {
    // 默认选中当前时段合理的餐次
    const hour: number = new Date().getHours();
    if (hour < 10) {
      this.mealType = MealType.BREAKFAST;
    } else if (hour < 14) {
      this.mealType = MealType.LUNCH;
    } else if (hour < 21) {
      this.mealType = MealType.DINNER;
    } else {
      this.mealType = MealType.SNACK;
    }
  }

  private selectMeal(mealType: MealType): void {
    this.mealType = mealType;
  }

  private selectFood(food: FoodItem): void {
    this.selectedFood = food;
    this.gramsText = `${food.defaultGrams}`;
  }

  private getGrams(): number {
    const value: number = parseInt(this.gramsText, 10);
    return isNaN(value) || value <= 0 ? 0 : value;
  }

  private getPreviewCalories(): number {
    if (!this.selectedFood) {
      return 0;
    }
    return FoodLibrary.calcCalories(this.selectedFood, this.getGrams());
  }

  private async save(): Promise<void> {
    if (!this.selectedFood || this.getGrams() <= 0) {
      return;
    }
    const record: DietRecord = {
      id: 0,
      mealType: this.mealType,
      foodName: this.selectedFood.name,
      calories: this.getPreviewCalories(),
      grams: this.getGrams(),
      recordDate: DateUtils.formatDate(Date.now()),
      source: 'manual'
    };
    await DietViewModel.getInstance().saveRecord(record);
    this.pathStack.pop();
  }

  @Builder
  private buildMealChip(label: string, mealType: MealType) {
    Text(label)
      .fontSize(14)
      .fontColor(this.mealType === mealType ? Color.White : AppColors.TEXT_PRIMARY)
      .fontWeight(this.mealType === mealType ? FontWeight.Bold : FontWeight.Normal)
      .padding({ left: 18, right: 18, top: 8, bottom: 8 })
      .borderRadius(18)
      .backgroundColor(this.mealType === mealType ? AppColors.DIET_ORANGE : AppColors.CARD_BG)
      .onClick(() => {
        this.selectMeal(mealType);
      })
  }

  build() {
    NavDestination() {
      Column() {
        // 餐次选择
        Row({ space: 8 }) {
          this.buildMealChip('早餐', MealType.BREAKFAST)
          this.buildMealChip('午餐', MealType.LUNCH)
          this.buildMealChip('晚餐', MealType.DINNER)
          this.buildMealChip('加餐', MealType.SNACK)
        }
        .width('100%')

        // 搜索框
        TextInput({ placeholder: '搜索食物' })
          .width('100%')
          .height(44)
          .fontSize(14)
          .backgroundColor(AppColors.CARD_BG)
          .borderRadius(12)
          .margin({ top: 16 })
          .onChange((value: string) => {
            this.searchText = value;
            this.filteredFoods = FoodLibrary.search(value);
          })

        // 食物列表
        List() {
          ForEach(this.filteredFoods, (food: FoodItem) => {
            ListItem() {
              Row() {
                Column() {
                  Text(food.name)
                    .fontSize(15)
                    .fontColor(AppColors.TEXT_PRIMARY)
                  Text(`${food.kcalPer100g} 千卡/100g`)
                    .fontSize(12)
                    .fontColor(AppColors.TEXT_SECONDARY)
                    .margin({ top: 4 })
                }
                .alignItems(HorizontalAlign.Start)
                .layoutWeight(1)

                Text(food === this.selectedFood ? '已选' : '选择')
                  .fontSize(13)
                  .fontColor(food === this.selectedFood ? Color.White : AppColors.PRIMARY)
                  .padding({ left: 14, right: 14, top: 6, bottom: 6 })
                  .borderRadius(14)
                  .backgroundColor(food === this.selectedFood ? AppColors.PRIMARY : Color.Transparent)
                  .border({ width: 1, color: AppColors.PRIMARY, radius: 14 })
              }
              .width('100%')
              .padding(14)
              .borderRadius(12)
              .backgroundColor(AppColors.CARD_BG)
              .margin({ top: 8 })
              .onClick(() => {
                this.selectFood(food);
              })
            }
          }, (food: FoodItem) => food.name)
        }
        .width('100%')
        .layoutWeight(1)
        .scrollBar(BarState.Off)
        .margin({ top: 8 })

        // 已选食物 + 克数 + 保存
        if (this.selectedFood) {
          Row() {
            Column() {
              Text(`${this.selectedFood.name} · ${this.getPreviewCalories()} 千卡`)
                .fontSize(15)
                .fontWeight(FontWeight.Bold)
                .fontColor(AppColors.TEXT_PRIMARY)
              Text('请输入食用克数')
                .fontSize(12)
                .fontColor(AppColors.TEXT_SECONDARY)
                .margin({ top: 2 })
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)

            TextInput({ text: this.gramsText, placeholder: '克数' })
              .width(90)
              .height(40)
              .type(InputType.Number)
              .fontSize(14)
              .onChange((value: string) => {
                this.gramsText = value;
              })

            Button('保存')
              .fontSize(14)
              .fontColor(Color.White)
              .backgroundColor(AppColors.DIET_ORANGE)
              .width(76)
              .height(40)
              .borderRadius(20)
              .margin({ left: 10 })
              .onClick(() => {
                this.save();
              })
          }
          .width('100%')
          .padding(14)
          .backgroundColor(AppColors.CARD_BG)
          .borderRadius(16)
          .margin({ top: 12 })
        }
      }
      .width('100%')
      .height('100%')
      .padding({ left: 16, right: 16, bottom: 16 })
      .backgroundColor(AppColors.PAGE_BG)
    }
    .title('添加饮食')
    .backgroundColor(AppColors.PAGE_BG)
  }
}
