import { AppColors } from '../common/constants/AppConstants';

/**
 * 饮食 Tab（M2 里程碑实现：三餐记录、AI 食物识别）
 */
@ComponentV2
export struct DietPage {
  build() {
    Column() {
      Text('饮食')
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
          .backgroundColor('#33FF9A2E')
        Text('饮食模块开发中')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor(AppColors.TEXT_PRIMARY)
          .margin({ top: 16 })
        Text('三餐记录 · 食物热量库 · AI 饮食识别将在 M2/M3 里程碑实现')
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
