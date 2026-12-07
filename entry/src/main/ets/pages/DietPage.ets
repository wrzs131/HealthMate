import { AppColors } from '../common/constants/AppConstants';
import { DateUtils } from '../common/utils/DateUtils';
import { DietRecord, MealType } from '../model/DataModels';
import { DietViewModel } from '../viewmodel/DietViewModel';

/**
 * 饮食 Tab：今日三餐记录（DB 真实数据）+ 添加入口
 */
@ComponentV2
export struct DietPage {
  @Consumer('pathStack') pathStack: NavPathStack = new NavPathStack();
  private vm: DietViewModel = DietViewModel.getInstance();

  aboutToAppear(): void {
    this.vm.loadByDate(DateUtils.formatDate(Date.now()));
  }

  private todayTotalCalories(): number {
    let sum: number = 0;
    this.vm.records.forEach((r: DietRecord) => {
      sum += r.calories;
    });
    return sum;
  }

  private recordsOfMeal(meal: MealType): DietRecord[] {
    return this.vm.records.filter((r: DietRecord) => r.mealType === meal);
  }

  private confirmDelete(record: DietRecord): void {
    this.getUIContext().showAlertDialog({
      title: '删除记录',
      message: `确定删除「${record.foodName}」（${record.calories} 千卡）吗？`,
      primaryButton: {
        value: '取消',
        action: () => {
        }
      },
      secondaryButton: {
        value: '删除',
        fontColor: '#FF6B6B',
        action: () => {
          this.vm.deleteRecord(record);
        }
      },
      cancel: () => {
      }
    });
  }

  @Builder
  private buildMealSection(mealName: string, meal: MealType) {
    Column() {
      Text(mealName)
        .fontSize(15)
        .fontWeight(FontWeight.Bold)
        .fontColor(AppColors.TEXT_PRIMARY)
        .width('100%')

      if (this.recordsOfMeal(meal).length === 0) {
        Text('暂无记录')
          .fontSize(12)
          .fontColor(AppColors.TEXT_SECONDARY)
          .width('100%')
          .margin({ top: 8 })
      } else {
        ForEach(this.recordsOfMeal(meal), (record: DietRecord) => {
          Row() {
            Text(record.foodName)
              .fontSize(14)
              .fontColor(AppColors.TEXT_PRIMARY)
              .layoutWeight(1)
            Text(`${record.grams}g`)
              .fontSize(12)
              .fontColor(AppColors.TEXT_SECONDARY)
              .margin({ right: 12 })
            Text(`${record.calories} 千卡`)
              .fontSize(13)
              .fontColor(AppColors.DIET_ORANGE)
              .fontWeight(FontWeight.Medium)
          }
          .width('100%')
          .padding({ top: 8, bottom: 8 })
          .onClick(() => {
            this.confirmDelete(record);
          })
        }, (record: DietRecord) => `${record.id}`)
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor(AppColors.CARD_BG)
    .borderRadius(16)
  }

  build() {
    Column() {
      // 标题栏
      Row() {
        Text('饮食')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor(AppColors.TEXT_PRIMARY)
          .layoutWeight(1)
        Text(`${DateUtils.formatShortDate(Date.now())} · 共摄入 ${this.todayTotalCalories()} 千卡`)
          .fontSize(12)
          .fontColor(AppColors.TEXT_SECONDARY)
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 12 })

      Scroll() {
        Column({ space: 12 }) {
          this.buildMealSection('早餐', MealType.BREAKFAST)
          this.buildMealSection('午餐', MealType.LUNCH)
          this.buildMealSection('晚餐', MealType.DINNER)
          this.buildMealSection('加餐', MealType.SNACK)

          Button('+ 记录一餐')
            .fontSize(16)
            .fontColor(Color.White)
            .backgroundColor(AppColors.DIET_ORANGE)
            .width('100%')
            .height(50)
            .borderRadius(25)
            .margin({ top: 4, bottom: 4 })
            .onClick(() => {
              this.pathStack.pushPathByName('AddDiet', '');
            })
        }
        .width('100%')
        .padding({ left: 16, right: 16 })
      }
      .scrollBar(BarState.Off)
      .width('100%')
      .layoutWeight(1)
      .align(Alignment.Top)

      Text('点击记录可删除；AI 拍照识别将在 M3 里程碑实现')
        .fontSize(11)
        .fontColor(AppColors.TEXT_SECONDARY)
        .width('100%')
        .textAlign(TextAlign.Center)
        .margin({ bottom: 8 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(AppColors.PAGE_BG)
  }
}
