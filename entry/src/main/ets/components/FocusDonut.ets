/**
 * 本周科研时间分布环图。使用 Canvas 绘制，中心显示总专注时长。
 */
import { AppTheme } from '../common/AppTheme';
import { FocusSlice } from '../model/Models';

@Component
export struct FocusDonut {
  @Prop @Watch('onSlicesChanged') slices: FocusSlice[] = [];
  private settings: RenderingContextSettings = new RenderingContextSettings(true);
  private ctx: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.settings);
  private ready: boolean = false;
  private readonly canvasSize: number = 156;

  aboutToAppear(): void {
    this.ready = false;
  }

  onSlicesChanged(): void {
    if (this.ready) {
      this.draw();
    }
  }

  private totalMinutes(): number {
    let total = 0;
    for (let i = 0; i < this.slices.length; i++) {
      total += this.slices[i].minutes;
    }
    return total;
  }

  private totalHours(): string {
    const value = this.totalMinutes() / 60;
    return `${Math.round(value * 10) / 10}`;
  }

  private draw(): void {
    const size = this.canvasSize;
    const center = size / 2;
    const radius = 64;
    const thickness = 17;
    const gap = 0.055;
    this.ctx.clearRect(0, 0, size, size);

    this.ctx.beginPath();
    this.ctx.arc(center, center, radius, 0, Math.PI * 2);
    this.ctx.strokeStyle = '#332454D6';
    this.ctx.lineWidth = thickness;
    this.ctx.stroke();

    let start = -Math.PI / 2;
    for (let i = 0; i < this.slices.length; i++) {
      const slice = this.slices[i];
      const angle = Math.PI * 2 * slice.percent / 100;
      if (angle <= gap) {
        start += angle;
        continue;
      }
      this.ctx.beginPath();
      this.ctx.arc(center, center, radius, start + gap / 2, start + angle - gap / 2);
      this.ctx.strokeStyle = slice.color;
      this.ctx.lineWidth = thickness;
      this.ctx.lineCap = 'round';
      this.ctx.stroke();
      start += angle;
    }
  }

  build() {
    Row({ space: 14 }) {
      Stack({ alignContent: Alignment.Center }) {
        Canvas(this.ctx)
          .width(this.canvasSize)
          .height(this.canvasSize)
          .onReady(() => {
            this.ready = true;
            this.draw();
          })
        Column({ space: 2 }) {
          Text(this.totalHours())
            .fontSize(25)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.text_primary'))
          Text('小时 / 本周')
            .fontSize(10)
            .fontColor($r('app.color.text_tertiary'))
        }
      }
      .width(this.canvasSize)
      .height(this.canvasSize)

      Column({ space: 12 }) {
        ForEach(this.slices, (item: FocusSlice) => {
          Row({ space: 7 }) {
            Row()
              .width(8)
              .height(8)
              .borderRadius(4)
              .backgroundColor(item.color)
            Text(item.label)
              .fontSize(12)
              .fontColor($r('app.color.text_secondary'))
              .layoutWeight(1)
            Text(`${Math.round(item.percent)}%`)
              .fontSize(12)
              .fontWeight(FontWeight.Medium)
              .fontColor($r('app.color.text_primary'))
          }
          .width('100%')
        }, (item: FocusSlice) => `${item.category}_${item.percent}`)
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .padding({ left: 8, right: 10, top: 10, bottom: 10 })
    .backgroundColor($r('app.color.bg_elevated'))
    .borderRadius(AppTheme.RADIUS_LG)
    .border({ width: 1, color: $r('app.color.border') })
  }
}
