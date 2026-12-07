import { AppColors } from '../common/constants/AppConstants';
import { ColorResolver } from '../common/utils/ColorResolver';

/**
 * 环形进度图组件（Canvas 自绘）
 * - 外层环形进度：渐变色圆头描边，带缓动动画
 * - 中心内容由父组件通过 Stack 叠放（大数字 + 标签）
 */
@ComponentV2
export struct RingProgress {
  /** 进度 0~1 */
  @Param progress: number = 0;
  /** 画布尺寸（vp，正方形） */
  @Param canvasSize: number = 180;
  /** 圆环描边宽度 */
  @Param strokeWidth: number = 14;
  /** 渐变起始色 */
  @Param startColor: ResourceColor = AppColors.PRIMARY;
  /** 渐变结束色 */
  @Param endColor: ResourceColor = AppColors.SPORT_GREEN;
  /** 是否展示入场动画 */
  @Param enableAnimation: boolean = true;

  /** 当前实际渲染进度（动画期间变化） */
  @Local private renderProgress: number = 0;
  private settings: RenderingContextSettings = new RenderingContextSettings(true);
  private context: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.settings);
  private animTimerId: number = -1;

  aboutToDisappear(): void {
    this.stopAnimation();
  }

  /**
   * progress 变化时重绘（含动画）
   */
  @Monitor('progress')
  onProgressChange(): void {
    if (this.enableAnimation) {
      this.startAnimation();
    } else {
      this.renderProgress = this.progress;
      this.draw();
    }
  }

  /**
   * 使用缓出动画将渲染进度推进到目标进度
   */
  private startAnimation(): void {
    this.stopAnimation();
    const from: number = 0;
    const to: number = this.progress;
    const durationMs: number = 800;
    const startTime: number = Date.now();
    this.animTimerId = setInterval(() => {
      const elapsed: number = Date.now() - startTime;
      if (elapsed >= durationMs) {
        this.renderProgress = to;
        this.draw();
        this.stopAnimation();
        return;
      }
      // easeOutCubic 缓动
      const t: number = 1 - Math.pow(1 - elapsed / durationMs, 3);
      this.renderProgress = from + (to - from) * t;
      this.draw();
    }, 16);
  }

  private stopAnimation(): void {
    if (this.animTimerId !== -1) {
      clearInterval(this.animTimerId);
      this.animTimerId = -1;
    }
  }

  private draw(): void {
    const ctx: CanvasRenderingContext2D = this.context;
    const size: number = this.canvasSize;
    const center: number = size / 2;
    const radius: number = center - this.strokeWidth / 2 - 2;
    const sweep: number = this.renderProgress * 2 * Math.PI;

    ctx.clearRect(0, 0, size, size);

    // 底环
    ctx.beginPath();
    ctx.lineWidth = this.strokeWidth;
    ctx.strokeStyle = ColorResolver.toCanvasColor(AppColors.CHART_TRACK);
    ctx.arc(center, center, radius, 0, 2 * Math.PI);
    ctx.stroke();

    // 进度环（渐变 + 圆头）
    if (this.renderProgress > 0) {
      const gradient: CanvasGradient =
        ctx.createLinearGradient(0, 0, size, size);
      gradient.addColorStop(0, ColorResolver.toCanvasColor(this.startColor));
      gradient.addColorStop(1, ColorResolver.toCanvasColor(this.endColor));
      ctx.beginPath();
      ctx.lineWidth = this.strokeWidth;
      ctx.lineCap = 'round';
      ctx.strokeStyle = gradient;
      // 起点为正上方（-90°）
      ctx.arc(center, center, radius, -Math.PI / 2, -Math.PI / 2 + sweep);
      ctx.stroke();
    }
  }

  build() {
    Canvas(this.context)
      .width(this.canvasSize)
      .height(this.canvasSize)
      .onReady(() => {
        // 首帧直接进入动画
        if (this.enableAnimation) {
          this.startAnimation();
        } else {
          this.renderProgress = this.progress;
          this.draw();
        }
      })
  }
}
