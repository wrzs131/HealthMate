import { common } from '@kit.AbilityKit';

/**
 * Canvas 颜色解析器
 * Canvas 的 fillStyle/strokeStyle 不接受 Resource 类型，
 * 深浅色模式下通过 resourceManager 在绘制时解析为实际色值
 */
export class ColorResolver {
  /**
   * ResourceColor → Canvas 可用色值字符串
   * string 直接透传；Resource 通过资源系统解析（自动适配深浅色）
   */
  public static toCanvasColor(color: ResourceColor): string {
    if (typeof color === 'string') {
      return color;
    }
    if (typeof color === 'number') {
      return `#${(color >>> 0).toString(16).padStart(8, '0').toUpperCase()}`;
    }
    const context: common.UIAbilityContext | undefined =
      AppStorage.get<common.UIAbilityContext>('abilityContext');
    if (!context) {
      return '#182431';
    }
    const colorNum: number = context.resourceManager.getColorSync((color as Resource).id);
    const hex: string = (colorNum >>> 0).toString(16).padStart(8, '0');
    return `#${hex.toUpperCase()}`;
  }
}
