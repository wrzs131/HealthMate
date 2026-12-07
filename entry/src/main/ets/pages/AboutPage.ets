import { AppColors } from '../common/constants/AppConstants';

/**
 * 关于页：版本信息、开源与免责声明
 */
@ComponentV2
export struct AboutPage {
  build() {
    NavDestination() {
      Column() {
        Column() {
          Text('康')
            .fontSize(28)
            .fontWeight(FontWeight.Bold)
            .fontColor(Color.White)
            .textAlign(TextAlign.Center)
            .width(72)
            .height(72)
            .borderRadius(18)
            .backgroundColor(AppColors.PRIMARY)
          Text('康伴 HealthMate')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppColors.TEXT_PRIMARY)
            .margin({ top: 12 })
          Text('版本 1.0.0 (M3)')
            .fontSize(13)
            .fontColor(AppColors.TEXT_SECONDARY)
            .margin({ top: 4 })
        }
        .width('100%')
        .alignItems(HorizontalAlign.Center)
        .padding({ top: 40, bottom: 24 })

        Column({ space: 14 }) {
          this.item('应用简介', '基于 HarmonyOS NEXT 原生开发的智慧运动健康助手：传感器计步、运动/饮食/睡眠/饮水记录、服务卡片实时看板、AI 健康建议。')
          this.item('技术特性', 'ArkTS + ArkUI 声明式开发，MVVM 分层架构，状态管理 V2，Canvas 自绘图表，FormKit 服务卡片，RelationalStore/Preferences 混合持久化。')
          this.item('数据说明', '步数来自设备计步传感器真实采集；饮水、睡眠、饮食由您手动录入。全部数据仅保存在本地，应用无任何服务端。')
          this.item('免责声明', '应用提供的健康建议仅供参考，不能替代专业医疗意见。如有健康问题请咨询专业医生。')
        }
        .width('100%')
        .padding(16)

        Text('© 2026 康伴 HealthMate · 个人开发作品')
          .fontSize(12)
          .fontColor(AppColors.TEXT_SECONDARY)
          .width('100%')
          .textAlign(TextAlign.Center)
          .margin({ top: 16 })
      }
      .width('100%')
      .height('100%')
      .backgroundColor(AppColors.PAGE_BG)
    }
    .title('关于')
    .backgroundColor(AppColors.PAGE_BG)
  }

  @Builder
  private item(title: string, content: string) {
    Column() {
      Text(title)
        .fontSize(15)
        .fontWeight(FontWeight.Bold)
        .fontColor(AppColors.TEXT_PRIMARY)
        .width('100%')
        .margin({ bottom: 6 })
      Text(content)
        .fontSize(14)
        .fontColor(AppColors.TEXT_PRIMARY)
        .lineHeight(22)
        .width('100%')
    }
    .padding(14)
    .backgroundColor(AppColors.CARD_BG)
    .borderRadius(14)
    .width('100%')
    .alignItems(HorizontalAlign.Start)
  }
}
