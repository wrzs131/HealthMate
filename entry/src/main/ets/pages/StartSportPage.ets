import { AppColors, AppConstants } from '../common/constants/AppConstants';
import { DateUtils } from '../common/utils/DateUtils';
import { PermissionUtil } from '../common/utils/PermissionUtil';
import { StepCounterService } from '../common/utils/StepCounterService';
import { SportRecord, SportType } from '../model/DataModels';
import { SettingsStore } from '../store/SettingsStore';
import { SportViewModel, sportTypeMet, sportTypeName } from '../viewmodel/SportViewModel';

/**
 * 开始运动页（NavDestination 路由页）
 * 真实数据：优先使用计步传感器实时累计；无传感器（模拟器）时降级为手动录入步数
 */
@ComponentV2
export struct StartSportPage {
  @Consumer('pathStack') pathStack: NavPathStack = new NavPathStack();
  /** 选中的运动类型 */
  @Local sportType: SportType = SportType.RUN;
  /** 是否进行中 */
  @Local isRunning: boolean = false;
  /** 是否暂停 */
  @Local isPaused: boolean = false;
  /** 已运动秒数 */
  @Local elapsedSec: number = 0;
  /** 运动中传感器计步（相对开始时的增量） */
  @Local sessionSteps: number = 0;
  /** 传感器是否可用 */
  @Local sensorAvailable: boolean = false;
  /** 手动模式步数输入 */
  @Local manualStepsText: string = '';
  /** 结束时是否保存成功提示 */
  @Local saveMessage: string = '';
  /** 体重（热量计算用，来自用户档案） */
  @Local weightKg: number = 60;

  private timerId: number = -1;
  private startRawCum: number = 0;
  private startTimestamp: number = 0;
  private stepListener: ((steps: number) => void) | null = null;

  aboutToAppear(): void {
    this.initService();
  }

  aboutToDisappear(): void {
    this.stopTimer();
    if (this.stepListener) {
      StepCounterService.getInstance().removeListener(this.stepListener);
      this.stepListener = null;
    }
  }

  private async initService(): Promise<void> {
    await PermissionUtil.requestMotionPermission();
    const service: StepCounterService = StepCounterService.getInstance();
    const available: boolean = await service.init(0);
    this.sensorAvailable = available;
    try {
      const profile = await SettingsStore.getInstance().getProfile();
      this.weightKg = profile.weightKg;
    } catch (err) {
      // 档案读取失败时保持默认体重
    }
    this.stepListener = (_steps: number) => {
      // 会话步数 = 当前累计 - 开始快照
      const nowCum: number = service.getRawCumulative();
      if (nowCum >= this.startRawCum && this.startRawCum >= 0) {
        this.sessionSteps = nowCum - this.startRawCum;
      }
    };
    service.addListener(this.stepListener);
  }

  private startTimer(): void {
    this.stopTimer();
    this.timerId = setInterval(() => {
      this.elapsedSec++;
    }, 1000);
  }

  private stopTimer(): void {
    if (this.timerId !== -1) {
      clearInterval(this.timerId);
      this.timerId = -1;
    }
  }

  private startSport(): void {
    this.startTimestamp = Date.now();
    this.startRawCum = StepCounterService.getInstance().getRawCumulative();
    this.sessionSteps = 0;
    this.elapsedSec = 0;
    this.isRunning = true;
    this.isPaused = false;
    this.startTimer();
  }

  private togglePause(): void {
    if (!this.isRunning) {
      return;
    }
    if (this.isPaused) {
      this.startTimer();
    } else {
      this.stopTimer();
    }
    this.isPaused = !this.isPaused;
  }

  private async finishSport(): Promise<void> {
    this.stopTimer();
    const manualSteps: number = this.sensorAvailable ? 0 : this.parseManualSteps();
    const steps: number = this.sensorAvailable ? this.sessionSteps : manualSteps;
    // 步距按类型区分：骑行不计步，按速度估算距离
    let distanceM: number = 0;
    if (this.sportType === SportType.RIDE) {
      distanceM = Math.round(this.elapsedSec * 5.0); // 约 18km/h
    } else {
      distanceM = Math.round(steps * AppConstants.AVG_STEP_LENGTH_M);
    }
    // 热量 = MET × 1.05 × 体重kg × 时长h（简化公式）
    const weightKg: number = this.weightKg;
    const hours: number = this.elapsedSec / 3600;
    const calories: number = Math.round(
      sportTypeMet(this.sportType) * 1.05 * weightKg * hours);

    const record: SportRecord = {
      id: 0,
      type: this.sportType,
      startTime: this.startTimestamp,
      durationSec: this.elapsedSec,
      steps: steps,
      distanceM: distanceM,
      calories: calories
    };
    await SportViewModel.getInstance().saveRecord(record);
    this.saveMessage = `已保存：${sportTypeName(this.sportType)} ${Math.round(distanceM / 100) / 10} 公里 / ${calories} 千卡`;
    // 重置状态
    this.isRunning = false;
    this.isPaused = false;
    this.elapsedSec = 0;
    this.sessionSteps = 0;
    this.manualStepsText = '';
  }

  private parseManualSteps(): number {
    const value: number = parseInt(this.manualStepsText, 10);
    return isNaN(value) || value < 0 ? 0 : value;
  }

  @Builder
  private buildTypeChip(label: string, type: SportType) {
    Text(label)
      .fontSize(14)
      .fontColor(this.sportType === type ? Color.White : AppColors.TEXT_PRIMARY)
      .fontWeight(this.sportType === type ? FontWeight.Bold : FontWeight.Normal)
      .padding({ left: 20, right: 20, top: 8, bottom: 8 })
      .borderRadius(20)
      .backgroundColor(this.sportType === type ? AppColors.PRIMARY : AppColors.CARD_BG)
      .onClick(() => {
        if (!this.isRunning) {
          this.sportType = type;
        }
      })
  }

  private formatDuration(sec: number): string {
    return DateUtils.formatHms(sec);
  }

  build() {
    NavDestination() {
      Column() {
        // 运动类型选择
        Row({ space: 12 }) {
          this.buildTypeChip('跑步', SportType.RUN)
          this.buildTypeChip('步行', SportType.WALK)
          this.buildTypeChip('骑行', SportType.RIDE)
        }
        .width('100%')
        .margin({ top: 24 })

        // 数据面板
        Column() {
          Text(this.formatDuration(this.elapsedSec))
            .fontSize(56)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppColors.TEXT_PRIMARY)
          Text('运动时长')
            .fontSize(13)
            .fontColor(AppColors.TEXT_SECONDARY)
            .margin({ top: 8 })

          Row() {
            Column() {
              Text(this.sportType === SportType.RIDE
                ? `${(Math.round(this.elapsedSec * 5.0 / 100) / 10).toFixed(1)}`
                : `${(Math.round((this.sensorAvailable ? this.sessionSteps : this.parseManualSteps()) * AppConstants.AVG_STEP_LENGTH_M / 100) / 10).toFixed(1)}`)
                .fontSize(24)
                .fontWeight(FontWeight.Bold)
                .fontColor(AppColors.TEXT_PRIMARY)
              Text('公里')
                .fontSize(12)
                .fontColor(AppColors.TEXT_SECONDARY)
                .margin({ top: 2 })
            }
            .layoutWeight(1)
            .alignItems(HorizontalAlign.Center)

            Column() {
              Text(this.sensorAvailable ? `${this.sessionSteps}` : '--')
                .fontSize(24)
                .fontWeight(FontWeight.Bold)
                .fontColor(AppColors.TEXT_PRIMARY)
              Text('步数')
                .fontSize(12)
                .fontColor(AppColors.TEXT_SECONDARY)
                .margin({ top: 2 })
            }
            .layoutWeight(1)
            .alignItems(HorizontalAlign.Center)
          }
          .width('100%')
          .margin({ top: 24 })
        }
        .width('100%')
        .margin({ top: 32 })
        .padding(24)
        .backgroundColor(AppColors.CARD_BG)
        .borderRadius(16)

        // 通道提示
        Text(this.sensorAvailable
          ? '传感器计步已开启，数据实时累计'
          : '当前设备无计步传感器（或权限未授权），请使用手动录入')
          .fontSize(12)
          .fontColor(AppColors.TEXT_SECONDARY)
          .width('100%')
          .margin({ top: 12 })

        // 手动录入通道
        if (!this.sensorAvailable && this.isRunning) {
          Row() {
            Text('手动步数')
              .fontSize(14)
              .fontColor(AppColors.TEXT_PRIMARY)
            TextInput({ text: this.manualStepsText, placeholder: '结束后录入实际步数' })
              .width(160)
              .height(40)
              .type(InputType.Number)
              .fontSize(14)
              .margin({ left: 12 })
              .onChange((value: string) => {
                this.manualStepsText = value;
              })
          }
          .width('100%')
          .margin({ top: 12 })
          .padding(16)
          .backgroundColor(AppColors.CARD_BG)
          .borderRadius(16)
        }

        Blank()

        // 控制按钮
        Row() {
          if (!this.isRunning) {
            Button('开始运动')
              .fontSize(18)
              .fontColor(Color.White)
              .backgroundColor(AppColors.SPORT_GREEN)
              .width(180)
              .height(56)
              .borderRadius(28)
              .onClick(() => {
                this.startSport();
              })
          } else {
            Button(this.isPaused ? '继续' : '暂停')
              .fontSize(16)
              .fontColor(Color.White)
              .backgroundColor(AppColors.PRIMARY)
              .width(120)
              .height(56)
              .borderRadius(28)
              .onClick(() => {
                this.togglePause();
              })
            Button('结束')
              .fontSize(16)
              .fontColor(Color.White)
              .backgroundColor('#FF6B6B')
              .width(120)
              .height(56)
              .borderRadius(28)
              .margin({ left: 16 })
              .onClick(() => {
                this.finishSport();
              })
          }
        }
        .width('100%')
        .justifyContent(FlexAlign.Center)
        .margin({ bottom: 40 })

        if (this.saveMessage.length > 0) {
          Text(this.saveMessage)
            .fontSize(13)
            .fontColor(AppColors.SPORT_GREEN)
            .margin({ bottom: 16 })
        }
      }
      .width('100%')
      .height('100%')
      .padding({ left: 16, right: 16 })
      .backgroundColor(AppColors.PAGE_BG)
    }
    .title('开始运动')
    .backgroundColor(AppColors.PAGE_BG)
  }
}
