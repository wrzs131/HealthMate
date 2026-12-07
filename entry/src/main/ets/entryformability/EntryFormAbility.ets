import { Want } from '@kit.AbilityKit';
import { formBindingData, FormExtensionAbility } from '@kit.FormKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { AppConstants } from '../common/constants/AppConstants';
import { CardUpdater } from '../common/utils/CardUpdater';
import { DbStore } from '../store/DbStore';
import { SettingsStore } from '../store/SettingsStore';

/**
 * 服务卡片 FormExtensionAbility
 * 生命周期：添加卡片 onAddForm → 定时/主动刷新 onUpdateForm → 移除 onRemoveForm
 */
export default class EntryFormAbility extends FormExtensionAbility {
  onCreate(): void {
    // 注入上下文：卡片进程内读取数据库与配置
    DbStore.getInstance().setContext(this.context);
    SettingsStore.getInstance().setContext(this.context);
  }

  onAddForm(want: Want): formBindingData.FormBindingData {
    const formId: string = (want.parameters?.['ohos.extra.param.key.form_identity'] ?? '') as string;
    if (formId) {
      // 登记卡片实例，随后异步推送真实数据
      CardUpdater.saveFormId(this.context, formId).catch((err: BusinessError) => {
        hilog.warn(AppConstants.LOG_DOMAIN, AppConstants.LOG_TAG,
          'saveFormId failed, code: %{public}d, msg: %{public}s', err.code, err.message);
      });
      CardUpdater.updateAllForms(this.context).catch((err: BusinessError) => {
        hilog.warn(AppConstants.LOG_DOMAIN, AppConstants.LOG_TAG,
          'form initial update failed, code: %{public}d, msg: %{public}s', err.code, err.message);
      });
    }
    return formBindingData.createFormBindingData(CardUpdater.emptyBindingData());
  }

  onUpdateForm(formId: string, wantParams?: Record<string, Object>): void {
    // 定时刷新（form_config.updateDuration）触发：推送当日真实数据
    CardUpdater.updateAllForms(this.context).catch((err: BusinessError) => {
      hilog.warn(AppConstants.LOG_DOMAIN, AppConstants.LOG_TAG,
        'onUpdateForm failed, code: %{public}d, msg: %{public}s', err.code, err.message);
    });
  }

  onRemoveForm(formId: string): void {
    CardUpdater.removeFormId(this.context, formId).catch((err: BusinessError) => {
      hilog.warn(AppConstants.LOG_DOMAIN, AppConstants.LOG_TAG,
        'removeFormId failed, code: %{public}d, msg: %{public}s', err.code, err.message);
    });
  }

  onFormEvent(formId: string, eventName: string, params?: Record<string, Object>): void {
    // 预留 message 事件入口，当前卡片仅使用 router 事件
  }

  onDestroy(): void {
    hilog.info(AppConstants.LOG_DOMAIN, AppConstants.LOG_TAG, 'EntryFormAbility onDestroy');
  }
}
