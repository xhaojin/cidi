/**
 * 文献详情：阅读进度、摘要与重点标记。
 */
import { AppTheme } from '../common/AppTheme';
import { AppRepository } from '../data/AppRepository';
import { PageHeader, ProgressBar, TagChip } from '../components/CommonComponents';
import { Literature, LiteratureLanguage, RepositoryState } from '../model/Models';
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

  build() {
    NavDestination() {
      Scroll() {
        Row() {
          Column({ space: 16 }) {
            PageHeader({
              title: '文献详情',
              showBack: true,
              actionLabel: this.currentLiterature().starred ? '已重点' : '重点',
              actionIcon: $r('app.media.ic_star'),
              onBack: () => {
                this.navStack.pop();
              },
              onAction: () => {
                AppRepository.toggleLiteratureStar(this.literatureId);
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
    .backgroundColor($r('app.color.bg_page'))
  }
}
