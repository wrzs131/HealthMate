import { DateUtils } from '../../common/utils/DateUtils';

/** 卡片路由参数 */
class CardRouteParams {
  target: string = '';

  constructor(target: string) {
    this.target = target;
  }
}

let storage = new LocalStorage();

/**
 * 2x4 健康看板卡片：步数/饮水/饮食/运动/睡眠/距离 六项指标
 * 各区块可独立点击，路由到对应功能页（params.target 由 EntryAbility 解析）
 */
@Entry(storage)
@Component
struct DashboardCard {
  @LocalStorageProp('steps') steps: number = 0;
  @LocalStorageProp('stepGoal') stepGoal: number = 8000;
  @LocalStorageProp('distanceKm') distanceKm: string = '0.0';
  @LocalStorageProp('waterMl') waterMl: number = 0;
  @LocalStorageProp('waterGoal') waterGoal: number = 2000;
  @LocalStorageProp('dietCal') dietCal: number = 0;
  @LocalStorageProp('sportCal') sportCal: number = 0;
  @LocalStorageProp('sleepHours') sleepHours: number = 0;
  @LocalStorageProp('dateText') dateText: string = '';

  build() {
    Column({ space: 10 }) {
      Row() {
        Text('康伴 HealthMate')
          .fontSize(14)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.app_text_primary'))
        Text(this.dateText)
          .fontSize(12)
          .fontColor($r('app.color.app_text_secondary'))
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween)

      Row({ space: 10 }) {
        this.metricCell('今日步数', DateUtils.formatNumber(this.steps),
          `目标 ${DateUtils.formatNumber(this.stepGoal)}`, 'StartSport', '#0A59F7')
        this.metricCell('饮水', `${this.waterMl}ml`,
          `目标 ${this.waterGoal}ml`, '', '#00B8D4')
      }
      .width('100%')

      Row({ space: 10 }) {
        this.metricCell('饮食摄入', `${this.dietCal} kcal`,
          '今日合计', 'AddDiet', '#FF9A2E')
        this.metricCell('运动消耗', `${this.sportCal} kcal`,
          '今日合计', 'StartSport', '#56C271')
      }
      .width('100%')

      Row({ space: 10 }) {
        this.metricCell('睡眠', `${this.sleepHours}h`,
          '手动记录', '', '#7B61FF')
        this.metricCell('距离', `${this.distanceKm} km`,
          '按步数估算', '', '#56C271')
      }
      .width('100%')
    }
    .padding(14)
    .justifyContent(FlexAlign.SpaceBetween)
    .alignItems(HorizontalAlign.Start)
    .backgroundColor($r('app.color.app_card_bg'))
    .borderRadius(16)
    .width('100%')
    .height('100%')
  }

  @Builder
  private metricCell(label: string, value: string, sub: string, target: string, accent: string) {
    Column({ space: 3 }) {
      Text(label)
        .fontSize(12)
        .fontColor($r('app.color.app_text_secondary'))
        .width('100%')
      Text(value)
        .fontSize(21)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.app_text_primary'))
        .maxLines(1)
      Text(sub)
        .fontSize(11)
        .fontColor(accent)
        .maxLines(1)
    }
    .alignItems(HorizontalAlign.Start)
    .layoutWeight(1)
    .onClick(() => {
      // target 为空表示仅拉起应用首页，EntryAbility 会过滤空值
      postCardAction(this, { action: 'router', abilityName: 'EntryAbility', params: new CardRouteParams(target) });
    })
  }
}
