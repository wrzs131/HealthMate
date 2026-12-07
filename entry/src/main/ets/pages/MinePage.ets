import { AppColors } from '../common/constants/AppConstants';

/**
 * 我的 Tab（M2 里程碑实现：个人信息、目标设置、AI 健康助手入口）
 */
@ComponentV2
export struct MinePage {
  build() {
    Column() {
      Text('我的')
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
          .backgroundColor('#337B61FF')
        Text('个人中心开发中')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor(AppColors.TEXT_PRIMARY)
          .margin({ top: 16 })
        Text('目标设置 · BMI/BMR · AI 健康助手将在 M2/M3 里程碑实现')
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
