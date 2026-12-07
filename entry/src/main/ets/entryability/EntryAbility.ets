import { AbilityConstant, common, ConfigurationConstant, UIAbility, Want } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { window } from '@kit.ArkUI';
import { RouteBridge } from '../common/RouteBridge';
import { CardUpdater } from '../common/utils/CardUpdater';

const DOMAIN = 0x0000;

export default class EntryAbility extends UIAbility {
  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onCreate');
    // 注入 AbilityContext，供存储层（DbStore/SettingsStore）获取运行环境
    AppStorage.setOrCreate<common.UIAbilityContext>('abilityContext', this.context);
    // 服务卡片 router 事件拉起：解析目标路由
    this.handleCardWant(want);
  }

  onNewWant(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    // 应用已在后台时被卡片拉起
    this.handleCardWant(want);
  }

  /**
   * 解析卡片 postCardAction(router) 携带的 params.target
   */
  private handleCardWant(want: Want): void {
    const raw: Object | undefined = want.parameters?.['params'];
    if (!raw) {
      return;
    }
    const params = raw as Record<string, string>;
    const target: string = (params?.['target'] ?? '') as string;
    if (target) {
      RouteBridge.setTarget(target);
    }
  }

  onDestroy(): void {
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onDestroy');
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    // Main window is created, set main page for this ability
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onWindowStageCreate');

    windowStage.loadContent('pages/Index', (err) => {
      if (err.code) {
        hilog.error(DOMAIN, 'testTag', 'Failed to load the content. Cause: %{public}s', JSON.stringify(err));
        return;
      }
      hilog.info(DOMAIN, 'testTag', 'Succeeded in loading the content.');
      // 应用打开时同步刷新一次卡片数据
      CardUpdater.updateAllForms(this.context).catch((err: BusinessError) => {
        hilog.warn(DOMAIN, 'testTag', 'Refresh card on launch failed, code: %{public}d', err.code);
      });
    });

    try {
      this.context.getApplicationContext().setColorMode(ConfigurationConstant.ColorMode.COLOR_MODE_NOT_SET);
    } catch (err) {
      hilog.error(DOMAIN, 'testTag', 'Failed to set colorMode. Cause: %{public}s', JSON.stringify(err));
    }
  }

  onWindowStageDestroy(): void {
    // Main window is destroyed, release UI related resources
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onWindowStageDestroy');
  }

  onForeground(): void {
    // Ability has brought to foreground
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onForeground');
  }

  onBackground(): void {
    // Ability has back to background
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onBackground');
  }
}