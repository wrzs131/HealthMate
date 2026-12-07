import { AppColors, AppConstants } from '../common/constants/AppConstants';
import { DateUtils } from '../common/utils/DateUtils';
import { HealthMetricCard } from '../components/HealthMetricCard';
import { RingProgress } from '../components/RingProgress';
import { WeekBarChart } from '../components/WeekBarChart';
import { DashboardViewModel } from '../viewmodel/DashboardViewModel';

/**
 * 首页·数据看板
 * MVVM：View 只负责渲染，数据由 DashboardViewModel 提供
 */
@ComponentV2
export struct HomePage {
  /** 看板状态容器（单例 VM，@Local 持有以保证 @Trace 观察生效） */
  @Local vm: DashboardViewModel = DashboardViewModel.getInstance();
  /** 睡眠录入编辑器展开态 */
  @Local showSleepEditor: boolean = false;
  /** 睡眠输入内容 */
  @Local sleepInputText: string = '';

  aboutToAppear(): void {
    this.vm.loadDashboardData();
  }

  private formatDistance(km: number): string {
    return km >= 1 ? km.toFixed(1) : '0.1';
  }

  build() {
    Column() {
      // ===== 顶部问候栏 =====
      Row() {
        Column() {
          Text(`${DateUtils.getGreeting()}，${this.vm.userProfile.nickname}`)
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppColors.TEXT_PRIMARY)
          Text(`${DateUtils.formatShortDate(Date.now())} ${DateUtils.getTodayWeekName()} · 今日看板`)
            .fontSize(13)
            .fontColor(AppColors.TEXT_SECONDARY)
            .margin({ top: 4 })
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)

        // 用户头像占位
        Text(this.vm.userProfile.nickname.substring(0, 1))
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor(Color.White)
          .textAlign(TextAlign.Center)
          .width(40)
          .height(40)
          .borderRadius(20)
          .backgroundColor(AppColors.PRIMARY)
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 12 })

      if (this.vm.isLoading) {
        // 加载态
        Column() {
          LoadingProgress()
            .width(48)
            .height(48)
            .color(AppColors.PRIMARY)
          Text('数据加载中...')
            .fontSize(14)
            .fontColor(AppColors.TEXT_SECONDARY)
            .margin({ top: 12 })
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else {
        // ===== 数据看板 =====
        Scroll() {
          Column() {
            // 步数主卡片
            Column() {
              Stack() {
                RingProgress({
                  progress: this.vm.stepProgress,
                  canvasSize: 190,
                  strokeWidth: 16
                })
                Column() {
                  Text(DateUtils.formatNumber(this.vm.steps))
                    .fontSize(40)
                    .fontWeight(FontWeight.Bold)
                    .fontColor(AppColors.TEXT_PRIMARY)
                  Text(`目标 ${DateUtils.formatNumber(this.vm.userProfile.stepGoal)} 步`)
                    .fontSize(13)
                    .fontColor(AppColors.TEXT_SECONDARY)
                    .margin({ top: 4 })
                }
                .alignItems(HorizontalAlign.Center)
              }
              .width(190)
              .height(190)

              // 距离 / 消耗 行
              Row() {
                Column() {
                  Text(this.formatDistance(this.vm.distanceM / 1000))
                    .fontSize(22)
                    .fontWeight(FontWeight.Bold)
                    .fontColor(AppColors.TEXT_PRIMARY)
                  Text('公里')
                    .fontSize(12)
                    .fontColor(AppColors.TEXT_SECONDARY)
                    .margin({ top: 2 })
                }
                .layoutWeight(1)
                .alignItems(HorizontalAlign.Center)

                Column()
                  .width(1)
                  .height(32)
                  .backgroundColor(AppColors.DIVIDER)

                Column() {
                  Text(`${this.vm.sportCalories}`)
                    .fontSize(22)
                    .fontWeight(FontWeight.Bold)
                    .fontColor(AppColors.TEXT_PRIMARY)
                  Text('千卡')
                    .fontSize(12)
                    .fontColor(AppColors.TEXT_SECONDARY)
                    .margin({ top: 2 })
                }
                .layoutWeight(1)
                .alignItems(HorizontalAlign.Center)
              }
              .width('100%')
              .margin({ top: 16 })
            }
            .padding(20)
            .backgroundColor(AppColors.CARD_BG)
            .borderRadius(16)
            .width('100%')

            // 睡眠 + 饮水 双卡片
            Row() {
              // 睡眠卡（点击展开录入）
              Stack({ alignContent: Alignment.TopEnd }) {
                HealthMetricCard({
                  title: '睡眠时长',
                  valueText: `${this.vm.sleepHours.toFixed(1)}`,
                  unitText: '小时',
                  accentColor: AppColors.SLEEP_PURPLE,
                  progress: this.vm.sleepHours / AppConstants.DEFAULT_SLEEP_GOAL
                })
                Text(this.showSleepEditor ? '收起' : '录入')
                  .fontSize(11)
                  .fontColor(AppColors.SLEEP_PURPLE)
                  .padding({ left: 8, right: 8, top: 4, bottom: 4 })
                  .margin({ right: 12, top: 12 })
                  .borderRadius(10)
                  .backgroundColor('#147B61FF')
              }
              .layoutWeight(1)
              .onClick(() => {
                this.showSleepEditor = !this.showSleepEditor;
                if (this.showSleepEditor) {
                  this.sleepInputText = this.vm.sleepHours > 0
                    ? `${this.vm.sleepHours.toFixed(1)}` : '';
                }
              })

              Stack({ alignContent: Alignment.TopEnd }) {
                HealthMetricCard({
                  title: '饮水',
                  valueText: `${(this.vm.waterMl / 1000).toFixed(1)}`,
                  unitText: '升',
                  accentColor: AppColors.WATER_CYAN,
                  progress: this.vm.waterMl / AppConstants.DEFAULT_WATER_GOAL
                })
                // 快捷 + 一杯（150ml）
                Text('+')
                  .fontSize(18)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(AppColors.WATER_CYAN)
                  .textAlign(TextAlign.Center)
                  .width(28)
                  .height(28)
                  .borderRadius(14)
                  .backgroundColor('#1400B8D4')
                  .margin({ right: 12, top: 12 })
                  .onClick(() => {
                    this.vm.addWater();
                  })
              }
              .layoutWeight(1)
            }
            .width('100%')
            .margin({ top: 12 })

            // 睡眠录入行（展开时显示）
            if (this.showSleepEditor) {
              Row() {
                TextInput({ text: this.sleepInputText, placeholder: '输入昨晚睡眠时长（小时）' })
                  .layoutWeight(1)
                  .height(44)
                  .fontSize(14)
                  .type(InputType.Number)
                  .backgroundColor(AppColors.CARD_BG)
                  .borderRadius(12)
                  .onChange((value: string) => {
                    this.sleepInputText = value;
                  })
                Button('保存')
                  .fontSize(14)
                  .fontColor(Color.White)
                  .backgroundColor(AppColors.SLEEP_PURPLE)
                  .width(72)
                  .height(44)
                  .borderRadius(12)
                  .margin({ left: 10 })
                  .onClick(() => {
                    const hours: number = parseFloat(this.sleepInputText);
                    if (!isNaN(hours) && hours >= 0 && hours <= 24) {
                      this.vm.setSleepHours(hours);
                    }
                    this.showSleepEditor = false;
                  })
              }
              .width('100%')
              .margin({ top: 10 })
            }

            // 周步数趋势
            Column() {
              Row() {
                Text('本周步数趋势')
                  .fontSize(16)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(AppColors.TEXT_PRIMARY)
                Blank()
                Text(`日均 ${this.avgSteps()} 步`)
                  .fontSize(12)
                  .fontColor(AppColors.TEXT_SECONDARY)
              }
              .width('100%')

              WeekBarChart({
                values: this.vm.weekSteps,
                labels: this.vm.weekLabels,
                canvasHeight: 150
              })
                .margin({ top: 12 })
            }
            .padding(16)
            .backgroundColor(AppColors.CARD_BG)
            .borderRadius(16)
            .width('100%')
            .margin({ top: 12 })
          }
          .width('100%')
          .padding({ left: 16, right: 16, bottom: 16 })
        }
        .scrollBar(BarState.Off)
        .width('100%')
        .layoutWeight(1)
        .align(Alignment.Top)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(AppColors.PAGE_BG)
  }

  private avgSteps(): string {
    const steps: number[] = this.vm.weekSteps;
    if (steps.length === 0) {
      return '0';
    }
    const sum: number = steps.reduce((acc: number, cur: number) => acc + cur, 0);
    return DateUtils.formatNumber(Math.round(sum / steps.length));
  }
}
