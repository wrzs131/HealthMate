import { AppColors } from '../common/constants/AppConstants';
import { DateUtils } from '../common/utils/DateUtils';
import { StepCounterService } from '../common/utils/StepCounterService';
import { SportRecord } from '../model/DataModels';
import { SportViewModel, sportTypeColor, sportTypeName } from '../viewmodel/SportViewModel';

/**
 * 运动 Tab：开始运动入口 + 最近运动记录列表（DB 真实数据）
 */
@ComponentV2
export struct SportPage {
  @Consumer('pathStack') pathStack: NavPathStack = new NavPathStack();
  private vm: SportViewModel = SportViewModel.getInstance();

  aboutToAppear(): void {
    this.vm.refresh();
  }

  private formatDuration(sec: number): string {
    if (sec >= 3600) {
      return `${Math.floor(sec / 3600)}时${Math.floor((sec % 3600) / 60)}分`;
    }
    return `${Math.floor(sec / 60)}分${sec % 60}秒`;
  }

  build() {
    Column() {
      // 标题栏
      Row() {
        Text('运动')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor(AppColors.TEXT_PRIMARY)
          .layoutWeight(1)
        Text(StepCounterService.getInstance().isSensorAvailable ? '传感器计步可用' : '')
          .fontSize(12)
          .fontColor(AppColors.TEXT_SECONDARY)
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 12 })

      // 开始运动入口
      Row() {
        Column() {
          Text('开始一次运动')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor(Color.White)
          Text('跑步 · 步行 · 骑行，计时计步自动记录')
            .fontSize(12)
            .fontColor('#CCFFFFFF')
            .margin({ top: 6 })
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)

        Button('GO')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor(AppColors.PRIMARY)
          .backgroundColor(Color.White)
          .width(64)
          .height(64)
          .borderRadius(32)
          .onClick(() => {
            this.pathStack.pushPathByName('StartSport', '');
          })
      }
      .width('100%')
      .padding(20)
      .borderRadius(16)
      .linearGradient({
        angle: 135,
        colors: [[AppColors.PRIMARY, 0], ['#4A8CFF', 1]]
      })
      .margin({ top: 12 })

      // 记录列表
      if (this.vm.records.length === 0) {
        Column() {
          Text(this.vm.isLoading ? '加载中...' : '还没有运动记录')
            .fontSize(14)
            .fontColor(AppColors.TEXT_SECONDARY)
          Text('点击上方 GO 开始第一次运动')
            .fontSize(12)
            .fontColor(AppColors.TEXT_SECONDARY)
            .margin({ top: 6 })
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else {
        List() {
          ForEach(this.vm.records, (record: SportRecord) => {
            ListItem() {
              Row() {
                // 类型标识
                Column() {
                  Text(sportTypeName(record.type))
                    .fontSize(14)
                    .fontWeight(FontWeight.Bold)
                    .fontColor(Color.White)
                }
                .width(52)
                .height(52)
                .borderRadius(26)
                .backgroundColor(sportTypeColor(record.type))
                .justifyContent(FlexAlign.Center)

                Column() {
                  Text(`${sportTypeName(record.type)} · ${DateUtils.formatShortDate(record.startTime)} ${DateUtils.formatTime(record.startTime)}`)
                    .fontSize(15)
                    .fontColor(AppColors.TEXT_PRIMARY)
                    .fontWeight(FontWeight.Medium)
                  Text(`${this.formatDuration(record.durationSec)} · ${(Math.round(record.distanceM / 100) / 10).toFixed(1)} 公里 · ${record.steps} 步`)
                    .fontSize(12)
                    .fontColor(AppColors.TEXT_SECONDARY)
                    .margin({ top: 4 })
                }
                .alignItems(HorizontalAlign.Start)
                .layoutWeight(1)
                .margin({ left: 12 })

                Text(`-${record.calories}`)
                  .fontSize(16)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(AppColors.SPORT_GREEN)
                Text('千卡')
                  .fontSize(10)
                  .fontColor(AppColors.TEXT_SECONDARY)
                  .margin({ left: 2, bottom: 2 })
              }
              .width('100%')
              .padding(14)
              .backgroundColor(AppColors.CARD_BG)
              .borderRadius(14)
              .margin({ top: 10 })
            }
          }, (record: SportRecord) => `${record.id}_${record.startTime}`)
        }
        .width('100%')
        .layoutWeight(1)
        .scrollBar(BarState.Off)
        .padding({ left: 16, right: 16, bottom: 16 })
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(AppColors.PAGE_BG)
  }
}
