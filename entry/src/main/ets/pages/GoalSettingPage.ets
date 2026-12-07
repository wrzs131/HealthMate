import { AppColors } from '../common/constants/AppConstants';
import { UserProfile } from '../model/DataModels';
import { MineViewModel } from '../viewmodel/MineViewModel';

/**
 * 目标设置页（NavDestination 路由页）
 * 用户档案与每日目标的编辑入口，保存后全局联动
 */
@ComponentV2
export struct GoalSettingPage {
  @Consumer('pathStack') pathStack: NavPathStack = new NavPathStack();
  /** 表单字段 */
  @Local nickname: string = '';
  @Local ageText: string = '';
  @Local heightText: string = '';
  @Local weightText: string = '';
  @Local stepGoalText: string = '';
  @Local waterGoalText: string = '';
  @Local sleepGoalText: string = '';
  @Local genderMale: boolean = true;
  @Local loaded: boolean = false;

  aboutToAppear(): void {
    this.loadForm();
  }

  private async loadForm(): Promise<void> {
    const vm: MineViewModel = MineViewModel.getInstance();
    await vm.loadProfile();
    const p: UserProfile = vm.profile;
    this.nickname = p.nickname;
    this.ageText = `${p.age}`;
    this.heightText = `${p.heightCm}`;
    this.weightText = `${p.weightKg}`;
    this.stepGoalText = `${p.stepGoal}`;
    this.waterGoalText = `${p.waterGoal}`;
    this.sleepGoalText = `${p.sleepGoal}`;
    this.genderMale = p.gender === 1;
    this.loaded = true;
  }

  private toInt(text: string, fallback: number): number {
    const value: number = parseInt(text, 10);
    return isNaN(value) || value <= 0 ? fallback : value;
  }

  private async save(): Promise<void> {
    const vm: MineViewModel = MineViewModel.getInstance();
    const profile: UserProfile = {
      nickname: this.nickname.length > 0 ? this.nickname : '健康用户',
      gender: this.genderMale ? 1 : 0,
      age: Math.min(this.toInt(this.ageText, 22), 120),
      heightCm: Math.min(Math.max(this.toInt(this.heightText, 170), 80), 250),
      weightKg: Math.min(Math.max(this.toInt(this.weightText, 60), 20), 300),
      stepGoal: Math.min(this.toInt(this.stepGoalText, 8000), 100000),
      waterGoal: Math.min(this.toInt(this.waterGoalText, 2000), 10000),
      sleepGoal: Math.min(Math.max(this.toInt(this.sleepGoalText, 8), 4), 16)
    };
    await vm.saveProfile(profile);
    this.pathStack.pop();
  }

  @Builder
  private buildField(label: string, text: string, onChange: (value: string) => void, unit: string) {
    Row() {
      Text(label)
        .fontSize(15)
        .fontColor(AppColors.TEXT_PRIMARY)
        .width(90)
      TextInput({ text: text })
        .layoutWeight(1)
        .height(44)
        .fontSize(14)
        .type(InputType.Number)
        .backgroundColor(AppColors.PAGE_BG)
        .borderRadius(10)
        .onChange(onChange)
      Text(unit)
        .fontSize(13)
        .fontColor(AppColors.TEXT_SECONDARY)
        .width(48)
        .textAlign(TextAlign.End)
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 6, bottom: 6 })
  }

  build() {
    NavDestination() {
      Column() {
        if (this.loaded) {
          List() {
            ListItem() {
              Column() {
                Text('个人信息')
                  .fontSize(16)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(AppColors.TEXT_PRIMARY)
                  .width('100%')
                  .margin({ top: 16, bottom: 8 })

                // 昵称
                Row() {
                  Text('昵称')
                    .fontSize(15)
                    .fontColor(AppColors.TEXT_PRIMARY)
                    .width(90)
                  TextInput({ text: this.nickname })
                    .layoutWeight(1)
                    .height(44)
                    .fontSize(14)
                    .backgroundColor(AppColors.PAGE_BG)
                    .borderRadius(10)
                    .onChange((value: string) => {
                      this.nickname = value;
                    })
                }
                .width('100%')
                .padding({ left: 16, right: 16, top: 6, bottom: 6 })

                // 性别
                Row() {
                  Text('性别')
                    .fontSize(15)
                    .fontColor(AppColors.TEXT_PRIMARY)
                    .width(90)
                  Text('男')
                    .fontSize(14)
                    .fontColor(this.genderMale ? Color.White : AppColors.TEXT_PRIMARY)
                    .padding({ left: 16, right: 16, top: 6, bottom: 6 })
                    .borderRadius(14)
                    .backgroundColor(this.genderMale ? AppColors.PRIMARY : AppColors.PAGE_BG)
                    .onClick(() => {
                      this.genderMale = true;
                    })
                  Text('女')
                    .fontSize(14)
                    .fontColor(!this.genderMale ? Color.White : AppColors.TEXT_PRIMARY)
                    .padding({ left: 16, right: 16, top: 6, bottom: 6 })
                    .borderRadius(14)
                    .backgroundColor(!this.genderMale ? AppColors.PRIMARY : AppColors.PAGE_BG)
                    .margin({ left: 10 })
                    .onClick(() => {
                      this.genderMale = false;
                    })
                }
                .width('100%')
                .padding({ left: 16, right: 16, top: 6, bottom: 6 })

                this.buildField('年龄', this.ageText, (v: string) => {
                  this.ageText = v;
                }, '岁')
                this.buildField('身高', this.heightText, (v: string) => {
                  this.heightText = v;
                }, 'cm')
                this.buildField('体重', this.weightText, (v: string) => {
                  this.weightText = v;
                }, 'kg')

                Text('每日目标')
                  .fontSize(16)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(AppColors.TEXT_PRIMARY)
                  .width('100%')
                  .margin({ top: 16, bottom: 8 })

                this.buildField('步数目标', this.stepGoalText, (v: string) => {
                  this.stepGoalText = v;
                }, '步')
                this.buildField('饮水目标', this.waterGoalText, (v: string) => {
                  this.waterGoalText = v;
                }, 'ml')
                this.buildField('睡眠目标', this.sleepGoalText, (v: string) => {
                  this.sleepGoalText = v;
                }, '小时')
              }
              .width('100%')
            }
          }
          .width('100%')
          .layoutWeight(1)
          .scrollBar(BarState.Off)

          Button('保存')
            .fontSize(16)
            .fontColor(Color.White)
            .backgroundColor(AppColors.PRIMARY)
            .width('100%')
            .height(50)
            .borderRadius(25)
            .margin({ top: 12, bottom: 24 })
            .onClick(() => {
              this.save();
            })
        }
      }
      .width('100%')
      .height('100%')
      .padding({ left: 16, right: 16, top: 8 })
      .backgroundColor(AppColors.PAGE_BG)
    }
    .title('目标设置')
    .backgroundColor(AppColors.PAGE_BG)
  }
}
