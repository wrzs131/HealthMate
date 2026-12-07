/**
 * 路由桥接：EntryAbility 与 Index 页面解耦通信
 * 服务卡片 postCardAction(router) → EntryAbility.onNewWant → RouteBridge.setTarget → Index 注册监听后 pushPathByName
 */
export class RouteBridge {
  private static pendingTarget: string = '';
  private static listener: ((target: string) => void) | null = null;

  /**
   * 设置目标路由（Ability 侧调用）；页面未就绪时暂存，注册后自动消费
   */
  public static setTarget(target: string): void {
    if (!target) {
      return;
    }
    RouteBridge.pendingTarget = target;
    if (RouteBridge.listener) {
      RouteBridge.listener(target);
    }
  }

  /**
   * 页面注册监听；存在暂存目标时立即消费一次
   */
  public static register(listener: (target: string) => void): void {
    RouteBridge.listener = listener;
    if (RouteBridge.pendingTarget) {
      const target: string = RouteBridge.pendingTarget;
      RouteBridge.pendingTarget = '';
      listener(target);
    }
  }

  public static unregister(): void {
    RouteBridge.listener = null;
  }
}
