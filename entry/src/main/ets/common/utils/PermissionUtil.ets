import { abilityAccessCtrl, common, Permissions } from '@kit.AbilityKit';

/**
 * 权限申请工具
 */
export class PermissionUtil {
  /**
   * 申请运动传感器权限（ACTIVITY_MOTION，计步需要）
   * 返回 true 表示已授权
   */
  public static async requestMotionPermission(): Promise<boolean> {
    const context: common.UIAbilityContext | undefined =
      AppStorage.get<common.UIAbilityContext>('abilityContext');
    if (!context) {
      return false;
    }
    try {
      const atManager: abilityAccessCtrl.AtManager = abilityAccessCtrl.createAtManager();
      const permissions: Permissions[] = ['ohos.permission.ACTIVITY_MOTION'];
      const result = await atManager.requestPermissionsFromUser(context, permissions);
      return result.authResults.every((r: number) => r === 0);
    } catch (err) {
      return false;
    }
  }
}
