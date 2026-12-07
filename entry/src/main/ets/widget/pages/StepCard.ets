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
 * 2x2 步数卡片：今日步数 + 目标进度，点击拉起应用
 */
@Entry(storage)
@Component
struct StepCard {
  @LocalStorageProp('steps') steps: number = 0;
  @LocalStorageProp('stepGoal') stepGoal: number = 8000;
  @LocalStorageProp('stepPct') stepPct: number = 0;

  build() {
    Column({ space: 8 }) {
      Text('今日步数')
        .fontSize(13)
        .fontColor($r('app.color.app_text_secondary'))
        .width('100%')

      Text(DateUtils.formatNumber(this.steps))
        .fontSize(42)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.app_text_primary'))
        .width('100%')

      Progress({ value: this.stepPct, total: 100, type: ProgressType.Linear })
        .width('100%')
        .height(8)
        .color($r('app.color.app_primary'))
        .margin({ top: 6 })

      Text(`目标 ${DateUtils.formatNumber(this.stepGoal)} 步 · ${this.stepPct}%`)
        .fontSize(12)
        .fontColor($r('app.color.app_text_secondary'))
        .width('100%')
        .margin({ top: 2 })
    }
    .padding(16)
    .justifyContent(FlexAlign.SpaceBetween)
    .alignItems(HorizontalAlign.Start)
    .backgroundColor($r('app.color.app_card_bg'))
    .borderRadius(16)
    .width('100%')
    .height('100%')
    .onClick(() => {
      postCardAction(this, { action: 'router', abilityName: 'EntryAbility', params: new CardRouteParams('') });
    })
  }
}
