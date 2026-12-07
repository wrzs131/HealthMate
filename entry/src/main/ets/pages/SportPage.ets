import { AppColors } from '../common/constants/AppConstants';

/**
 * 运动 Tab（M2 里程碑实现：开始运动、历史记录、详情图表）
 */
@ComponentV2
export struct SportPage {
  build() {
    Column() {
      Text('运动')
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .fontColor(AppColors.TEXT_PRIMARY)
        .width('100%')
        .padding({ left: 16, top: 12 })

      Column() {
        Row()
          .width(72)
          .height(72)
          .borderRadius(36)
          .backgroundColor('#330A59F7')
        Text('运动模块开发中')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor(AppColors.TEXT_PRIMARY)
          .margin({ top: 16 })
        Text('开始运动 · 计时计步 · 历史记录将在 M2 里程碑实现')
          .fontSize(13)
          .fontColor(AppColors.TEXT_SECONDARY)
          .margin({ top: 8 })
      }
      .width('100%')
      .layoutWeight(1)
      .justifyContent(FlexAlign.Center)
    }
    .width('100%')
    .height('100%')
    .backgroundColor(AppColors.PAGE_BG)
  }
}
