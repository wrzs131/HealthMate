import { AppColors } from '../common/constants/AppConstants';
import { MineViewModel } from '../viewmodel/MineViewModel';

/**
 * 我的 Tab：个人档案、BMI/BMR、目标设置入口（DB/Preferences 真实数据）
 */
@ComponentV2
export struct MinePage {
  @Consumer('pathStack') pathStack: NavPathStack = new NavPathStack();
  @Local vm: MineViewModel = MineViewModel.getInstance();

  aboutToAppear(): void {
    this.vm.loadProfile();
  }

  private bmiLabel(bmi: number): string {
    if (bmi < 18.5) {
      return '偏瘦';
    } else if (bmi < 24) {
      return '正常';
    } else if (bmi < 28) {
      return '偏胖';
    }
    return '肥胖';
  }

  @Builder
  private buildStatItem(label: string, value: string) {
    Column() {
      Text(value)
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor(AppColors.TEXT_PRIMARY)
      Text(label)
        .fontSize(12)
        .fontColor(AppColors.TEXT_SECONDARY)
        .margin({ top: 4 })
    }
    .layoutWeight(1)
    .alignItems(HorizontalAlign.Center)
  }

  build() {
    Column() {
      Text('我的')
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .fontColor(AppColors.TEXT_PRIMARY)
        .width('100%')
        .padding({ left: 16, top: 12 })

      Scroll() {
        Column() {
          // 档案卡
          Row() {
            Text(this.vm.profile.nickname.substring(0, 1))
              .fontSize(22)
              .fontWeight(FontWeight.Bold)
              .fontColor(Color.White)
              .textAlign(TextAlign.Center)
              .width(56)
              .height(56)
              .borderRadius(28)
              .backgroundColor(AppColors.PRIMARY)

            Column() {
              Text(this.vm.profile.nickname)
                .fontSize(18)
                .fontWeight(FontWeight.Bold)
                .fontColor(AppColors.TEXT_PRIMARY)
              Text(`${this.vm.profile.gender === 1 ? '男' : '女'} · ${this.vm.profile.age} 岁 · ${this.vm.profile.heightCm}cm · ${this.vm.profile.weightKg}kg`)
                .fontSize(13)
                .fontColor(AppColors.TEXT_SECONDARY)
                .margin({ top: 6 })
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)
            .margin({ left: 14 })
          }
          .width('100%')
          .padding(16)
          .backgroundColor(AppColors.CARD_BG)
          .borderRadius(16)

          // 身体指标卡
          Row() {
            this.buildStatItem('BMI', this.vm.bmi.toFixed(1))
            Column()
              .width(1)
              .height(28)
              .backgroundColor(AppColors.DIVIDER)
            this.buildStatItem('体型', this.bmiLabel(this.vm.bmi))
            Column()
              .width(1)
              .height(28)
              .backgroundColor(AppColors.DIVIDER)
            this.buildStatItem('基础代谢', `${this.vm.bmr}`)
          }
          .width('100%')
          .padding(16)
          .backgroundColor(AppColors.CARD_BG)
          .borderRadius(16)
          .margin({ top: 12 })

          // 每日目标卡
          Column() {
            Row() {
              Text('每日目标')
                .fontSize(16)
                .fontWeight(FontWeight.Bold)
                .fontColor(AppColors.TEXT_PRIMARY)
                .layoutWeight(1)
              Text('修改')
                .fontSize(13)
                .fontColor(AppColors.PRIMARY)
            }
            .width('100%')
            .onClick(() => {
              this.pathStack.pushPathByName('GoalSetting', '');
            })

            Row() {
              this.buildStatItem('步数', `${this.vm.profile.stepGoal}`)
              this.buildStatItem('饮水', `${(this.vm.profile.waterGoal / 1000).toFixed(1)}L`)
              this.buildStatItem('睡眠', `${this.vm.profile.sleepGoal}h`)
            }
            .width('100%')
            .margin({ top: 12 })
          }
          .width('100%')
          .padding(16)
          .backgroundColor(AppColors.CARD_BG)
          .borderRadius(16)
          .margin({ top: 12 })

          // AI 助手入口
          Row() {
            Column() {
              Text('AI 健康助手')
                .fontSize(15)
                .fontColor(AppColors.TEXT_PRIMARY)
              Text('基于你的真实数据生成个性化建议')
                .fontSize(12)
                .fontColor(AppColors.TEXT_SECONDARY)
                .margin({ top: 4 })
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)
            Text('>')
              .fontSize(15)
              .fontColor(AppColors.TEXT_SECONDARY)
          }
          .width('100%')
          .padding(16)
          .backgroundColor(AppColors.CARD_BG)
          .borderRadius(16)
          .margin({ top: 12 })
          .onClick(() => {
            this.pathStack.pushPathByName('AiChat', '');
          })

          // 隐私政策 / 关于（上架合规入口）
          Column() {
            Row() {
              Text('隐私政策')
                .fontSize(15)
                .fontColor(AppColors.TEXT_PRIMARY)
                .layoutWeight(1)
              Text('>')
                .fontSize(15)
                .fontColor(AppColors.TEXT_SECONDARY)
            }
            .width('100%')
            .padding(16)
            .onClick(() => {
              this.pathStack.pushPathByName('PrivacyPolicy', '');
            })
            Row()
              .width('100%')
              .height(1)
              .backgroundColor(AppColors.DIVIDER)
            Row() {
              Text('关于康伴')
                .fontSize(15)
                .fontColor(AppColors.TEXT_PRIMARY)
                .layoutWeight(1)
              Text('v1.0.0')
                .fontSize(13)
                .fontColor(AppColors.TEXT_SECONDARY)
                .margin({ right: 8 })
              Text('>')
                .fontSize(15)
                .fontColor(AppColors.TEXT_SECONDARY)
            }
            .width('100%')
            .padding(16)
            .onClick(() => {
              this.pathStack.pushPathByName('About', '');
            })
          }
          .width('100%')
          .backgroundColor(AppColors.CARD_BG)
          .borderRadius(16)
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
    .width('100%')
    .height('100%')
    .backgroundColor(AppColors.PAGE_BG)
  }
}
