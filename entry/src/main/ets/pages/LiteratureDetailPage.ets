/**
 * 文献详情：阅读进度、摘要与重点标记。
 */
import { AppTheme } from '../common/AppTheme';
import { AppRepository } from '../data/AppRepository';
import { PdfFileService } from '../data/PdfFileService';
import { PageHeader, ProgressBar, TagChip } from '../components/CommonComponents';
import { Literature, LiteratureLanguage, RepositoryState, RouteName, RouteParam } from '../model/Models';
import { AppStorageV2 } from '@kit.ArkUI';

@ComponentV2
export struct LiteratureDetailPage {
  @Param navStack: NavPathStack = new NavPathStack();
  @Param literatureId: string = '';
  @Local state: RepositoryState = AppStorageV2.connect(RepositoryState, () => new RepositoryState())!;
  @Local draftProgress: number = 0;

  aboutToAppear(): void {
    this.draftProgress = this.currentLiterature().progress;
  }

  private currentLiterature(): Literature {
    for (let i = 0; i < this.state.literature.length; i++) {
      if (this.state.literature[i].id === this.literatureId) {
        return this.state.literature[i];
      }
    }
    return {
      id: '',
      title: '文献不存在',
      authors: '',
      year: 0,
      language: LiteratureLanguage.EN,
      progress: 0,
      tags: [],
      abstract: '该文献可能已被移除。',
      starred: false,
      addedAt: new Date().toISOString()
    };
  }

  private saveProgress(): void {
    const value = Math.round(this.draftProgress);
    AppRepository.updateLiteratureProgress(this.literatureId, value);
    this.getUIContext().getPromptAction().showToast({ message: value >= 100 ? '已标记读完' : `阅读进度已更新为 ${value}%` });
  }

  private openEdit(): void {
    this.navStack.pushPathByName(RouteName.LITERATURE_EDIT, new RouteParam(this.literatureId));
  }

  private hasPdf(): boolean {
    return PdfFileService.exists(this.currentLiterature().pdfPath);
  }

  private hasPdfRecord(): boolean {
    const name = this.currentLiterature().pdfName;
    return name !== undefined && name.length > 0;
  }

  private pdfDisplayName(): string {
    const name = this.currentLiterature().pdfName;
    return name !== undefined && name.length > 0 ? name : 'PDF 原文';
  }

  private openPdf(): void {
    if (!this.hasPdf()) {
      this.getUIContext().getPromptAction().showToast({ message: 'PDF 文件不存在，请在编辑页重新选择' });
      return;
    }
    this.navStack.pushPathByName(RouteName.PDF_VIEWER, new RouteParam(this.literatureId));
  }

  private confirmDeleteLiterature(): void {
    const title = this.currentLiterature().title;
    const hasFile = this.hasPdf();
    const message = hasFile ?
      `确定删除“${title}”吗？本机导入的 PDF 文件也会一并删除，且无法恢复。` :
      `确定删除“${title}”吗？删除后无法恢复。`;
    this.getUIContext().showAlertDialog({
      title: '删除文献？',
      message: message,
      primaryButton: {
        value: '取消',
        action: () => {
        }
      },
      secondaryButton: {
        value: '删除',
        fontColor: AppTheme.DANGER,
        action: () => {
          AppRepository.deleteLiterature(this.literatureId);
          this.navStack.pop();
          this.getUIContext().getPromptAction().showToast({ message: '文献已删除' });
        }
      }
    });
  }

  build() {
    NavDestination() {
      Scroll() {
        Row() {
          Column({ space: 16 }) {
            PageHeader({
              title: '文献详情',
              showBack: true,
              actionLabel: '编辑',
              actionIcon: $r('app.media.ic_edit'),
              onBack: () => {
                this.navStack.pop();
              },
              onAction: () => {
                this.openEdit();
              }
            })

            Column({ space: 12 }) {
              Row({ space: 7 }) {
                Text(this.currentLiterature().language === LiteratureLanguage.EN ? '英文' : '中文')
                  .fontSize(10)
                  .fontColor($r('app.color.primary'))
                  .backgroundColor($r('app.color.bg_primary_soft'))
                  .borderRadius(6)
                  .padding({ left: 7, right: 7, top: 3, bottom: 3 })
                Text('阅读材料')
                  .fontSize(10)
                  .fontColor($r('app.color.text_tertiary'))
                Blank()
                Image($r('app.media.ic_star'))
                  .width(19)
                  .height(19)
                  .fillColor(this.currentLiterature().starred ? AppTheme.WARNING : $r('app.color.text_tertiary'))
                  .opacity(this.currentLiterature().starred ? 1 : 0.4)
                  .onClick(() => {
                    AppRepository.toggleLiteratureStar(this.literatureId);
                  })
              }
              .width('100%')

              Text(this.currentLiterature().title)
                .fontSize(24)
                .fontWeight(FontWeight.Bold)
                .fontColor($r('app.color.text_primary'))
                .lineHeight(33)
                .width('100%')

              Text(`${this.currentLiterature().authors} · ${this.currentLiterature().year}`)
                .fontSize(12)
                .fontColor($r('app.color.text_secondary'))
                .width('100%')

              Row({ space: 6 }) {
                ForEach(this.currentLiterature().tags, (tag: string) => {
                  TagChip({ text: tag })
                }, (tag: string) => tag)
              }
              .width('100%')

              Column({ space: 7 }) {
                Row() {
                  Text('阅读进度')
                    .fontSize(11)
                    .fontColor($r('app.color.text_tertiary'))
                  Blank()
                  Text(`${this.currentLiterature().progress}%`)
                    .fontSize(18)
                    .fontWeight(FontWeight.Bold)
                    .fontColor($r('app.color.primary'))
                }
                .width('100%')
                ProgressBar({
                  value: this.currentLiterature().progress,
                  barColor: AppTheme.CHART_EXPERIMENT,
                  barHeight: 8
                })
              }
              .width('100%')
            }
            .width('100%')
            .padding(18)
            .backgroundColor($r('app.color.bg_elevated'))
            .borderRadius(AppTheme.RADIUS_XL)
            .border({ width: 1, color: $r('app.color.border') })

            if (this.hasPdf()) {
              Row({ space: 12 }) {
                Column() {
                  Image($r('app.media.ic_literature'))
                    .width(20)
                    .height(20)
                    .fillColor($r('app.color.primary'))
                }
                .width(40)
                .height(40)
                .borderRadius(12)
                .backgroundColor($r('app.color.bg_primary_soft'))
                .justifyContent(FlexAlign.Center)
                .alignItems(HorizontalAlign.Center)

                Column({ space: 3 }) {
                  Text('PDF 原文')
                    .fontSize(11)
                    .fontColor($r('app.color.text_tertiary'))
                  Text(this.pdfDisplayName())
                    .fontSize(12)
                    .fontColor($r('app.color.text_primary'))
                    .maxLines(1)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                }
                .alignItems(HorizontalAlign.Start)
                .layoutWeight(1)

                Button('打开 PDF')
                  .height(36)
                  .fontSize(12)
                  .fontColor($r('app.color.text_on_primary'))
                  .backgroundColor($r('app.color.primary'))
                  .borderRadius(11)
                  .onClick(() => {
                    this.openPdf();
                  })
              }
              .width('100%')
              .padding(14)
              .backgroundColor($r('app.color.bg_elevated'))
              .borderRadius(AppTheme.RADIUS_LG)
              .border({ width: 1, color: $r('app.color.border') })
            } else if (this.hasPdfRecord()) {
              Row({ space: 8 }) {
                Image($r('app.media.ic_info'))
                  .width(15)
                  .height(15)
                  .fillColor(AppTheme.DANGER)
                Text('PDF 文件不在本机，可在编辑页重新选择。')
                  .fontSize(11)
                  .fontColor(AppTheme.DANGER)
                  .layoutWeight(1)
              }
              .width('100%')
              .padding({ left: 13, right: 13, top: 10, bottom: 10 })
              .backgroundColor($r('app.color.bg_danger_soft'))
              .borderRadius(AppTheme.RADIUS_MD)
            }

            Column({ space: 8 }) {
              Text('摘要')
                .fontSize(14)
                .fontWeight(FontWeight.Medium)
                .fontColor($r('app.color.text_primary'))
              Text(this.currentLiterature().abstract)
                .fontSize(13)
                .fontColor($r('app.color.text_secondary'))
                .lineHeight(23)
            }
            .width('100%')
            .padding(16)
            .backgroundColor($r('app.color.bg_elevated'))
            .borderRadius(AppTheme.RADIUS_LG)
            .border({ width: 1, color: $r('app.color.border') })
            .alignItems(HorizontalAlign.Start)

            Column({ space: 9 }) {
              Row() {
                Text('更新阅读进度')
                  .fontSize(14)
                  .fontWeight(FontWeight.Medium)
                  .fontColor($r('app.color.text_primary'))
                Blank()
                Text(`${Math.round(this.draftProgress)}%`)
                  .fontSize(12)
                  .fontWeight(FontWeight.Bold)
                  .fontColor($r('app.color.primary'))
              }
              .width('100%')

              Slider({
                value: this.draftProgress,
                min: 0,
                max: 100,
                step: 5,
                style: SliderStyle.InSet
              })
                .width('100%')
                .selectedColor($r('app.color.primary'))
                .trackColor($r('app.color.divider'))
                .blockColor($r('app.color.primary'))
                .onChange((value: number, mode: SliderChangeMode) => {
                  this.draftProgress = value;
                })

              Row() {
                Text('读完后会自动计入已读统计')
                  .fontSize(9)
                  .fontColor($r('app.color.text_tertiary'))
                Blank()
                Button('保存')
                  .height(32)
                  .fontSize(11)
                  .fontColor($r('app.color.primary'))
                  .backgroundColor($r('app.color.bg_primary_soft'))
                  .borderRadius(9)
                  .onClick(() => {
                    this.saveProgress();
                  })
              }
              .width('100%')
            }
            .width('100%')
            .padding(15)
            .backgroundColor($r('app.color.bg_elevated'))
            .borderRadius(AppTheme.RADIUS_LG)
            .border({ width: 1, color: $r('app.color.border') })

            Button('标记为已读完')
              .width('100%')
              .height(46)
              .fontSize(14)
              .fontColor($r('app.color.text_on_primary'))
              .backgroundColor($r('app.color.primary'))
              .borderRadius(14)
              .onClick(() => {
                this.draftProgress = 100;
                AppRepository.updateLiteratureProgress(this.literatureId, 100);
                this.getUIContext().getPromptAction().showToast({ message: '已标记读完，可在首页查看统计' });
              })

            Button('删除文献')
              .width('100%')
              .height(42)
              .fontSize(13)
              .fontColor(AppTheme.DANGER)
              .backgroundColor($r('app.color.bg_danger_soft'))
              .borderRadius(13)
              .onClick(() => {
                this.confirmDeleteLiterature();
              })

            Text('文献元数据可在后续版本接入 DOI / arXiv 自动解析')
              .fontSize(10)
              .fontColor($r('app.color.text_tertiary'))
              .width('100%')
              .textAlign(TextAlign.Center)
              .padding({ top: 2, bottom: 18 })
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
    .onShown(() => {
      this.draftProgress = this.currentLiterature().progress;
    })
    .backgroundColor($r('app.color.bg_page'))
  }
}
