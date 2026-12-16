/**
 * 组会汇报页：按本周数据生成周报预览，并导出为 PPTX。
 */
import { common } from '@kit.AbilityKit';
import { AppTheme } from '../common/AppTheme';
import { PageHeader } from '../components/CommonComponents';
import { RepositoryState } from '../model/Models';
import { AppStorageV2 } from '@kit.ArkUI';
import { WeeklyReportData, WeeklyReportService } from '../data/WeeklyReportService';

@ComponentV2
export struct WeeklyReportPage {
  @Param navStack: NavPathStack = new NavPathStack();
  @Local state: RepositoryState = AppStorageV2.connect(RepositoryState, () => new RepositoryState())!;
  @Local issues: string = '';
  @Local busy: boolean = false;

  private report(): WeeklyReportData {
    return WeeklyReportService.build(this.issues);
  }

  private async exportPpt(): Promise<void> {
    if (this.busy) {
      return;
    }
    this.busy = true;
    try {
      const context = this.getUIContext().getHostContext() as common.UIAbilityContext;
      const fileName = await WeeklyReportService.export(context, this.report());
      if (fileName.length > 0) {
        this.getUIContext().getPromptAction().showToast({ message: `已导出：${fileName}` });
      }
    } catch (error) {
      this.getUIContext().getPromptAction().showToast({ message: 'PPT 导出失败，请重试' });
    } finally {
      this.busy = false;
    }
  }

  @Builder
  Metric(label: string, value: string) {
    Column({ space: 4 }) {
      Text(value)
        .fontSize(24)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.primary'))
      Text(label)
        .fontSize(10)
        .fontColor($r('app.color.text_tertiary'))
    }
    .layoutWeight(1)
    .alignItems(HorizontalAlign.Center)
  }

  @Builder
  PreviewList(title: string, items: string[]) {
    Column({ space: 8 }) {
      Text(title)
        .fontSize(14)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
      ForEach(items, (item: string, index: number) => {
        Row({ space: 8 }) {
          Text(`${index + 1}`)
            .fontSize(10)
            .fontColor($r('app.color.primary'))
            .width(18)
          Text(item)
            .fontSize(12)
            .fontColor($r('app.color.text_secondary'))
            .lineHeight(19)
            .layoutWeight(1)
        }
        .width('100%')
        .alignItems(VerticalAlign.Top)
      }, (item: string, index: number) => `${title}_${index}_${item}`)
    }
    .width('100%')
    .padding(16)
    .backgroundColor($r('app.color.bg_elevated'))
    .borderRadius(AppTheme.RADIUS_LG)
    .border({ width: 1, color: $r('app.color.border') })
    .alignItems(HorizontalAlign.Start)
  }

  build() {
    NavDestination() {
      Scroll() {
        Row() {
          Column({ space: 14 }) {
            PageHeader({
              title: '组会汇报',
              subtitle: '把这一周，整理成一份能讲清楚的 PPT',
              showBack: true,
              actionLabel: this.busy ? '导出中' : '导出 PPT',
              actionIcon: $r('app.media.ic_download'),
              onBack: () => {
                this.navStack.pop();
              },
              onAction: () => {
                this.exportPpt();
              }
            })

            Column({ space: 8 }) {
              Row() {
                Text(this.report().weekRange)
                  .fontSize(22)
                  .fontWeight(FontWeight.Bold)
                  .fontColor($r('app.color.text_primary'))
                Blank()
                Text(this.report().userName)
                  .fontSize(12)
                  .fontColor($r('app.color.text_tertiary'))
              }
              .width('100%')
              Text(`生成日期：${this.report().generatedDate}`)
                .fontSize(10)
                .fontColor($r('app.color.text_tertiary'))
            }
            .width('100%')
            .padding(18)
            .backgroundColor($r('app.color.bg_primary_soft'))
            .borderRadius(AppTheme.RADIUS_LG)
            .alignItems(HorizontalAlign.Start)

            Row() {
              this.Metric('完成任务', `${this.report().doneTaskCount}`)
              this.Metric('科研时间', `${this.report().focusHours}h`)
              this.Metric('进行中课题', `${this.report().activeTopicCount}`)
              this.Metric('读完文献', `${this.report().readLiteratureCount}`)
            }
            .width('100%')
            .padding({ top: 8, bottom: 4 })

            Column({ space: 8 }) {
              Text('问题与需要导师支持')
                .fontSize(14)
                .fontWeight(FontWeight.Bold)
                .fontColor($r('app.color.text_primary'))
              TextArea({
                text: this.issues,
                placeholder: '本周遇到的问题、需要导师支持的地方（会写进 PPT）'
              })
                .height(104)
                .fontSize(13)
                .fontColor($r('app.color.text_primary'))
                .placeholderColor($r('app.color.text_tertiary'))
                .backgroundColor($r('app.color.input_bg'))
                .borderRadius(12)
                .onChange((value: string) => {
                  this.issues = value;
                })
            }
            .width('100%')
            .alignItems(HorizontalAlign.Start)

            this.PreviewList('本周目标', this.report().goals)
            this.PreviewList('本周完成', this.report().doneItems)
            this.PreviewList('课题进展', this.report().topics)
            this.PreviewList('文献阅读', this.report().literature)
            this.PreviewList('研究笔记', this.report().notes)
            this.PreviewList('下周计划', this.report().next)

            Text('PPT 在本机生成，不会上传研究数据。导出后可继续用 Office/WPS 编辑。')
              .fontSize(10)
              .fontColor($r('app.color.text_tertiary'))
              .width('100%')
              .lineHeight(17)
              .padding({ top: 4, bottom: 24 })
          }
          .width('100%')
          .constraintSize({ maxWidth: AppTheme.PAGE_MAX_WIDTH })
          .padding({
            left: AppTheme.PAGE_PADDING,
            right: AppTheme.PAGE_PADDING,
            top: 8,
            bottom: 24
          })
          .alignItems(HorizontalAlign.Start)
        }
        .width('100%')
        .alignItems(VerticalAlign.Top)
        .constraintSize({ minHeight: '100%' })
        .justifyContent(FlexAlign.Center)
      }
      .width('100%')
      .height('100%')
      .scrollBar(BarState.Off)
      .edgeEffect(EdgeEffect.Spring)
    }
    .hideTitleBar(true)
    .backgroundColor($r('app.color.bg_page'))
  }
}
