import { AppColors } from '../common/constants/AppConstants';
import { ColorResolver } from '../common/utils/ColorResolver';

/**
 * 周趋势柱状图组件（Canvas 自绘）
 * - 圆角柱体，最后一根（今天）使用主色高亮
 * - 柱顶与横轴间留白，最大值撑满绘图区
 */
@ComponentV2
export struct WeekBarChart {
  /** 柱体数据（长度为 7） */
  @Param values: number[] = [];
  /** 日期标签（长度与 values 一致，最后一个为"今天"） */
  @Param labels: string[] = [];
  /** 画布高度（vp） */
  @Param canvasHeight: number = 150;
  /** 高亮色 */
  @Param highlightColor: ResourceColor = AppColors.PRIMARY;
  /** 普通柱体色 */
  @Param normalColor: ResourceColor = '#330A59F7';

  private settings: RenderingContextSettings = new RenderingContextSettings(true);
  private context: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.settings);
  private drawReady: boolean = false;

  aboutToAppear(): void {
    // 数据先于画布就绪时，等 onReady 绘制
  }

  @Monitor('values')
  onValuesChange(): void {
    this.draw();
  }

  private draw(): void {
    if (!this.drawReady || this.values.length === 0) {
      return;
    }
    const ctx: CanvasRenderingContext2D = this.context;
    const width: number = ctx.width;
    const height: number = ctx.height;
    ctx.clearRect(0, 0, width, height);

    const count: number = this.values.length;
    const maxValue: number = Math.max(...this.values, 1);
    const barSpace: number = width / count;
    const barWidth: number = barSpace * 0.42;
    const chartTop: number = 8;
    const chartBottom: number = height - 4;
    const chartHeight: number = chartBottom - chartTop;

    for (let i = 0; i < count; i++) {
      const ratio: number = this.values[i] / maxValue;
      const barHeight: number = Math.max(chartHeight * ratio, 6);
      const x: number = barSpace * i + (barSpace - barWidth) / 2;
      const y: number = chartBottom - barHeight;
      const radius: number = Math.min(barWidth / 2, 6);

      ctx.beginPath();
      ctx.fillStyle = ColorResolver.toCanvasColor(
        i === count - 1 ? this.highlightColor : this.normalColor);
      // 圆角矩形路径
      ctx.moveTo(x, chartBottom);
      ctx.lineTo(x, y + radius);
      ctx.arcTo(x, y, x + radius, y, radius);
      ctx.lineTo(x + barWidth - radius, y);
      ctx.arcTo(x + barWidth, y, x + barWidth, y + radius, radius);
      ctx.lineTo(x + barWidth, chartBottom);
      ctx.closePath();
      ctx.fill();
    }
  }

  build() {
    Column() {
      Canvas(this.context)
        .width('100%')
        .height(this.canvasHeight)
        .onReady(() => {
          this.drawReady = true;
          this.draw();
        })
      // 日期标签行
      Row() {
        ForEach(this.labels, (label: string, index: number) => {
          Text(label)
            .fontSize(11)
            .fontColor(index === this.labels.length - 1
              ? AppColors.TEXT_PRIMARY
              : AppColors.TEXT_SECONDARY)
            .textAlign(TextAlign.Center)
            .layoutWeight(1)
        }, (label: string, index: number) => `${label}_${index}`)
      }
      .width('100%')
      .margin({ top: 4 })
    }
    .width('100%')
  }
}
