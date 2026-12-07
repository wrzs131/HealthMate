import { AppColors } from '../common/constants/AppConstants';

/**
 * 通用健康指标卡片
 * 结构：彩色圆点 + 标题 + 数值行 + 进度条（可选）
 */
@ComponentV2
export struct HealthMetricCard {
  /** 指标标题 */
  @Param title: string = '';
  /** 主数值文本 */
  @Param valueText: string = '';
  /** 单位文本 */
  @Param unitText: string = '';
  /** 圆点颜色 */
  @Param accentColor: ResourceColor = AppColors.PRIMARY;
  /** 进度 0~1，小于 0 时隐藏进度条 */
  @Param progress: number = -1;

  build() {
    Column() {
      // 标题行
      Row() {
        Row()
          .width(8)
          .height(8)
          .borderRadius(4)
          .backgroundColor(this.accentColor)
        Text(this.title)
          .fontSize(14)
          .fontColor(AppColors.TEXT_SECONDARY)
          .margin({ left: 6 })
      }
      .width('100%')

      // 数值行
      Row() {
        Text(this.valueText)
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .fontColor(AppColors.TEXT_PRIMARY)
        Text(this.unitText)
          .fontSize(12)
          .fontColor(AppColors.TEXT_SECONDARY)
          .margin({ left: 4, bottom: 4 })
      }
      .width('100%')
      .margin({ top: 10 })
      .alignItems(VerticalAlign.Bottom)

      // 进度条（progress >= 0 时展示）
      if (this.progress >= 0) {
        Stack({ alignContent: Alignment.Start }) {
          // 背景轨道
          Row()
            .width('100%')
            .height(6)
            .borderRadius(3)
            .backgroundColor(AppColors.CHART_TRACK)
          // 进度
          Row()
            .width(`${Math.min(Math.max(this.progress, 0), 1) * 100}%`)
            .height(6)
            .borderRadius(3)
            .backgroundColor(this.accentColor)
        }
        .width('100%')
        .margin({ top: 10 })
      }
    }
    .alignItems(HorizontalAlign.Start)
    .padding(16)
    .backgroundColor(AppColors.CARD_BG)
    .borderRadius(16)
    .width('100%')
  }
}
