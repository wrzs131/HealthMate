import { AppColors } from '../common/constants/AppConstants';

/**
 * 隐私政策页（上架应用市场必需）
 * 数据处理说明与应用实际行为严格一致：数据本地存储，无任何云端上传
 */
@ComponentV2
export struct PrivacyPolicyPage {
  build() {
    NavDestination() {
      Scroll() {
        Column() {
          Text('康伴 HealthMate 隐私政策')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppColors.TEXT_PRIMARY)
            .width('100%')
            .margin({ top: 16, bottom: 4 })
          Text('更新日期：2026-12-07')
            .fontSize(12)
            .fontColor(AppColors.TEXT_SECONDARY)
            .width('100%')
            .margin({ bottom: 12 })

          this.section('一、我们收集的数据',
            '康伴是一款本地健康记录应用，仅收集以下两类数据：\n' +
            '1. 计步传感器数据：您授权"身体活动"权限（ohos.permission.ACTIVITY_MOTION）后，读取设备计步传感器生成步数、估算距离与热量消耗。您可以拒绝授权，改用手动录入。\n' +
            '2. 您手动录入的数据：饮水记录、睡眠时长、三餐饮食记录、运动记录、个人档案（昵称/性别/年龄/身高/体重）与每日目标。')

          this.section('二、数据存储与安全',
            '上述数据全部存储在您设备本地的数据库与偏好文件中（RelationalStore / Preferences）。我们没有任何服务器，不收集、不上传、不同步您的任何数据。卸载应用即彻底删除全部数据。')

          this.section('三、数据共享',
            '应用不会向任何第三方共享或出售您的数据。\n' +
            '关于 AI 健康助手：默认未接入任何大模型服务，建议由端侧规则引擎基于您的本地数据生成；若您主动在"AI 助手 → 服务配置"中填入自己的大模型 API Key，则您发送的提问与当日健康摘要会发送至您指定的服务商接口（如阿里云百炼）。未配置 Key 时不会有任何网络请求。')

          this.section('四、权限说明',
            '· ohos.permission.ACTIVITY_MOTION（身体活动）：仅用于读取计步传感器数据，记录步数与运动消耗。\n' +
            '应用不申请定位、通讯录、相机、麦克风等其他敏感权限。')

          this.section('五、您的权利',
            '您可以在系统设置中随时撤销"身体活动"权限；可以在应用内修改或删除任何记录；卸载应用可清除全部数据。')

          this.section('六、联系我们',
            '如您对本政策有任何疑问，可通过应用市场反馈渠道联系我们。')

          Text()
            .width('100%')
            .height(24)
        }
        .width('100%')
        .padding({ left: 16, right: 16 })
      }
      .scrollBar(BarState.Off)
      .width('100%')
      .height('100%')
      .align(Alignment.Top)
      .backgroundColor(AppColors.PAGE_BG)
    }
    .title('隐私政策')
    .backgroundColor(AppColors.PAGE_BG)
  }

  @Builder
  private section(title: string, content: string) {
    Column() {
      Text(title)
        .fontSize(15)
        .fontWeight(FontWeight.Bold)
        .fontColor(AppColors.TEXT_PRIMARY)
        .width('100%')
        .margin({ top: 12, bottom: 6 })
      Text(content)
        .fontSize(14)
        .fontColor(AppColors.TEXT_PRIMARY)
        .lineHeight(22)
        .width('100%')
    }
  }
}
