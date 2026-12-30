/**
 * 文献库：检索、语言/阅读状态筛选，以及阅读进度管理。
 */
import { common } from '@kit.AbilityKit';
import { picker } from '@kit.CoreFileKit';
import { AppTheme } from '../common/AppTheme';
import { AppRepository } from '../data/AppRepository';
import { PdfFileService } from '../data/PdfFileService';
import {
  EmptyState,
  FilterPill,
  PageHeader,
  ProgressBar,
  SearchField,
  TagChip
} from '../components/CommonComponents';
import { Literature, LiteratureLanguage, RepositoryState } from '../model/Models';
import { AppStorageV2 } from '@kit.ArkUI';

class LiteratureFilterOption {
  key: string;
  label: string;

  constructor(key: string, label: string) {
    this.key = key;
    this.label = label;
  }
}

@CustomDialog
struct AddLiteratureDialog {
  controller?: CustomDialogController;
  onCreate: (title: string, authors: string, year: number, language: LiteratureLanguage) => void = () => {
  };
  @State title: string = '';
  @State authors: string = '';
  @State yearText: string = `${new Date().getFullYear()}`;
  @State language: LiteratureLanguage = LiteratureLanguage.EN;

  private yearValue(): number {
    const parsed = Number(this.yearText);
    if (Number.isNaN(parsed) || parsed < 1900 || parsed > 2100) {
      return new Date().getFullYear();
    }
    return parsed;
  }

  build() {
    Column({ space: 15 }) {
      Row() {
        Text('添加文献')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
          .layoutWeight(1)
        Text('×')
          .fontSize(24)
          .fontColor($r('app.color.text_tertiary'))
          .onClick(() => {
            this.controller?.close();
          })
      }
      .width('100%')

      Column({ space: 7 }) {
        Text('标题')
          .fontSize(12)
          .fontColor($r('app.color.text_secondary'))
        TextInput({ text: this.title, placeholder: '论文或书籍标题' })
          .height(46)
          .fontSize(14)
          .fontColor($r('app.color.text_primary'))
          .placeholderColor($r('app.color.text_tertiary'))
          .backgroundColor($r('app.color.input_bg'))
          .borderRadius(12)
          .onChange((value: string) => {
            this.title = value;
          })
      }
      .width('100%')
      .alignItems(HorizontalAlign.Start)

      Row({ space: 10 }) {
        Column({ space: 7 }) {
          Text('作者')
            .fontSize(12)
            .fontColor($r('app.color.text_secondary'))
          TextInput({ text: this.authors, placeholder: '例如：Vaswani et al.' })
            .height(46)
            .fontSize(13)
            .fontColor($r('app.color.text_primary'))
            .placeholderColor($r('app.color.text_tertiary'))
            .backgroundColor($r('app.color.input_bg'))
            .borderRadius(12)
            .onChange((value: string) => {
              this.authors = value;
            })
        }
        .layoutWeight(2)
        .alignItems(HorizontalAlign.Start)

        Column({ space: 7 }) {
          Text('年份')
            .fontSize(12)
            .fontColor($r('app.color.text_secondary'))
          TextInput({ text: this.yearText })
            .height(46)
            .fontSize(13)
            .type(InputType.Number)
            .fontColor($r('app.color.text_primary'))
            .backgroundColor($r('app.color.input_bg'))
            .borderRadius(12)
            .onChange((value: string) => {
              this.yearText = value;
            })
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start)
      }
      .width('100%')

      Column({ space: 7 }) {
        Text('语言')
          .fontSize(12)
          .fontColor($r('app.color.text_secondary'))
        Row({ space: 8 }) {
          FilterPill({
            label: '英文',
            selected: this.language === LiteratureLanguage.EN,
            onSelect: () => {
              this.language = LiteratureLanguage.EN;
            }
          })
          FilterPill({
            label: '中文',
            selected: this.language === LiteratureLanguage.ZH,
            onSelect: () => {
              this.language = LiteratureLanguage.ZH;
            }
          })
        }
        .width('100%')
      }
      .width('100%')
      .alignItems(HorizontalAlign.Start)

      Button('加入文献库')
        .width('100%')
        .height(46)
        .fontSize(14)
        .fontWeight(FontWeight.Medium)
        .fontColor($r('app.color.text_on_primary'))
        .backgroundColor($r('app.color.primary'))
        .borderRadius(13)
        .enabled(this.title.trim().length > 0)
        .opacity(this.title.trim().length > 0 ? 1 : 0.5)
        .onClick(() => {
          const author = this.authors.trim().length > 0 ? this.authors.trim() : '待补充';
          this.onCreate(this.title.trim(), author, this.yearValue(), this.language);
          this.controller?.close();
        })
    }
    .width(340)
    .padding(22)
    .backgroundColor($r('app.color.bg_elevated'))
    .borderRadius(24)
  }
}

@ComponentV2
export struct LiteratureView {
  @Local state: RepositoryState = AppStorageV2.connect(RepositoryState, () => new RepositoryState())!;
  @Local keyword: string = '';
  @Local filterKey: string = 'all';
  @Local contentWidth: number = 0;
  @Local importing: boolean = false;
  @Param onOpenLiterature: (id: string) => void = () => {
  };

  private isWide(): boolean {
    return this.contentWidth >= 900;
  }

  private cardWidth(): string {
    return this.isWide() ? '48.8%' : '100%';
  }
  private filters: LiteratureFilterOption[] = [
    new LiteratureFilterOption('all', '全部'),
    new LiteratureFilterOption('en', '英文'),
    new LiteratureFilterOption('zh', '中文'),
    new LiteratureFilterOption('starred', '重点'),
    new LiteratureFilterOption('read', '已读'),
    new LiteratureFilterOption('unread', '未读')
  ];
  private addDialog: CustomDialogController = new CustomDialogController({
    builder: AddLiteratureDialog({
      onCreate: (title: string, authors: string, year: number, language: LiteratureLanguage) => {
        AppRepository.addLiterature(title, authors, year, language);
      }
    }),
    autoCancel: true,
    customStyle: true,
    alignment: DialogAlignment.Bottom,
    offset: { dx: 0, dy: -18 }
  });

  private filteredLiterature(): Literature[] {
    const keyword = this.keyword.trim().toLowerCase();
    return this.state.literature.filter((item: Literature) => {
      if (keyword.length > 0) {
        const titleMatch = item.title.toLowerCase().includes(keyword);
        const authorMatch = item.authors.toLowerCase().includes(keyword);
        let tagMatch = false;
        for (let i = 0; i < item.tags.length; i++) {
          if (item.tags[i].toLowerCase().includes(keyword)) {
            tagMatch = true;
          }
        }
        if (!titleMatch && !authorMatch && !tagMatch) {
          return false;
        }
      }
      if (this.filterKey === 'en' && item.language !== LiteratureLanguage.EN) {
        return false;
      }
      if (this.filterKey === 'zh' && item.language !== LiteratureLanguage.ZH) {
        return false;
      }
      if (this.filterKey === 'starred' && !item.starred) {
        return false;
      }
      if (this.filterKey === 'read' && item.progress < 100) {
        return false;
      }
      if (this.filterKey === 'unread' && item.progress >= 100) {
        return false;
      }
      return true;
    });
  }

  private async importPdf(): Promise<void> {
    if (this.importing) {
      return;
    }
    try {
      const context = this.getUIContext().getHostContext() as common.UIAbilityContext;
      const documentPicker = new picker.DocumentViewPicker(context);
      const options = new picker.DocumentSelectOptions();
      options.maxSelectNumber = 1;
      options.fileSuffixFilters = ['PDF 文档|.pdf'];
      const uris = await documentPicker.select(options);
      if (uris.length === 0) {
        return;
      }
      this.importing = true;
      const fileName = PdfFileService.fileNameFromUri(uris[0]);
      const title = PdfFileService.titleFromFileName(fileName);
      const language = PdfFileService.languageFromFileName(fileName);
      const id = await AppRepository.importLiteraturePdf(
        title, '待补充', new Date().getFullYear(), language, uris[0], fileName);
      if (id.length > 0) {
        this.getUIContext().getPromptAction().showToast({ message: '已导入 PDF，可在文献详情中编辑标题和作者' });
      } else {
        this.getUIContext().getPromptAction().showToast({ message: 'PDF 导入失败，请重试' });
      }
    } catch (error) {
      this.getUIContext().getPromptAction().showToast({ message: '文件选择已取消或导入失败' });
    } finally {
      this.importing = false;
    }
  }

  @Builder
  LiteratureCard(item: Literature, cardWidth: string) {
    Column({ space: 11 }) {
      Row({ space: 8 }) {
        Text(item.title)
          .fontSize(17)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .layoutWeight(1)
        Image($r('app.media.ic_star'))
          .width(20)
          .height(20)
          .fillColor(item.starred ? AppTheme.WARNING : $r('app.color.text_tertiary'))
          .opacity(item.starred ? 1 : 0.45)
          .padding(6)
          .onClick(() => {
            AppRepository.toggleLiteratureStar(item.id);
          })
          .accessibilityText(item.starred ? '取消重点' : '标记为重点')
      }
      .width('100%')
      .alignItems(VerticalAlign.Top)

      Text(`${item.authors} · ${item.year} · ${item.language === LiteratureLanguage.EN ? '英文' : '中文'}${item.pdfPath !== undefined && item.pdfPath.length > 0 ? ' · PDF' : ''}`)
        .fontSize(11)
        .fontColor($r('app.color.text_tertiary'))
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .width('100%')

      Row({ space: 6 }) {
        ForEach(item.tags.slice(0, 4), (tag: string) => {
          TagChip({ text: tag, compact: true })
        }, (tag: string) => tag)
      }
      .width('100%')

      Column({ space: 6 }) {
        Row() {
          Text(item.progress >= 100 ? '已读完' : item.progress === 0 ? '未开始阅读' : '阅读进度')
            .fontSize(10)
            .fontColor($r('app.color.text_tertiary'))
          Blank()
          Text(`${item.progress}%`)
            .fontSize(11)
            .fontWeight(FontWeight.Medium)
            .fontColor(item.progress >= 100 ? AppTheme.SUCCESS : $r('app.color.text_secondary'))
        }
        .width('100%')

        ProgressBar({
          value: item.progress,
          barColor: item.progress >= 100 ? AppTheme.SUCCESS : AppTheme.CHART_EXPERIMENT,
          barHeight: 4
        })
      }
      .width('100%')
    }
    .width(cardWidth)
    .padding(16)
    .backgroundColor($r('app.color.bg_elevated'))
    .borderRadius(AppTheme.RADIUS_LG)
    .border({ width: 1, color: $r('app.color.border') })
    .margin({ bottom: 14 })
    .onClick(() => {
      this.onOpenLiterature(item.id);
    })
  }

  build() {
    Stack({ alignContent: Alignment.BottomEnd }) {
      Scroll() {
        Row() {
          Column({ space: 14 }) {
            PageHeader({
              title: '文献库',
              subtitle: '把读过的，变成可复用的研究材料',
              actionLabel: '添加',
              actionIcon: $r('app.media.ic_plus'),
              onAction: () => {
                this.addDialog.open();
              }
            })

            Row({ space: 11 }) {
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
                Text('导入 PDF 文献')
                  .fontSize(14)
                  .fontWeight(FontWeight.Medium)
                  .fontColor($r('app.color.text_primary'))
                Text('复制到本机，使用系统 PDF 服务阅读')
                  .fontSize(10)
                  .fontColor($r('app.color.text_tertiary'))
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)

              Text(this.importing ? '导入中…' : '选择 PDF')
                .fontSize(12)
                .fontWeight(FontWeight.Medium)
                .fontColor($r('app.color.primary'))
            }
            .width('100%')
            .padding({ left: 14, right: 14, top: 11, bottom: 11 })
            .backgroundColor($r('app.color.bg_elevated'))
            .borderRadius(AppTheme.RADIUS_LG)
            .border({ width: 1, color: $r('app.color.border') })
            .onClick(() => {
              this.importPdf();
            })

            SearchField({
              placeholder: '搜索标题、作者、关键词',
              keyword: this.keyword,
              onChanged: (value: string) => {
                this.keyword = value;
              }
            })

            Scroll() {
              Row({ space: 8 }) {
                ForEach(this.filters, (item: LiteratureFilterOption) => {
                  FilterPill({
                    label: item.label,
                    selected: this.filterKey === item.key,
                    onSelect: () => {
                      this.filterKey = item.key;
                    }
                  })
                }, (item: LiteratureFilterOption) => item.key)
              }
            }
            .width('100%')
            .scrollable(ScrollDirection.Horizontal)
            .scrollBar(BarState.Off)
            .edgeEffect(EdgeEffect.Spring)

            Row() {
              Text(`${this.filteredLiterature().length} 篇文献`)
                .fontSize(11)
                .fontColor($r('app.color.text_tertiary'))
              Blank()
              Text('按添加时间')
                .fontSize(11)
                .fontColor($r('app.color.text_tertiary'))
            }
            .width('100%')
            .padding({ left: 2, right: 2 })

            if (this.filteredLiterature().length === 0) {
              EmptyState({
                title: this.keyword.length > 0 ? '没有找到匹配的文献' : '这里还没有文献',
                subtitle: this.keyword.length > 0 ? '换个关键词，或清除筛选条件。' : '添加第一篇论文，建立自己的知识库。',
                icon: $r('app.media.ic_literature')
              })
            } else {
              Flex({
                wrap: FlexWrap.Wrap,
                justifyContent: FlexAlign.SpaceBetween,
                alignItems: ItemAlign.Start
              }) {
                ForEach(this.filteredLiterature(), (item: Literature) => {
                  this.LiteratureCard(item, this.cardWidth())
                }, (item: Literature) => `${item.id}_${item.progress}_${item.starred}_${this.isWide() ? 'w' : 'n'}`)
              }
              .width('100%')
            }

            Text('阅读进度会同步到首页统计')
              .fontSize(10)
              .fontColor($r('app.color.text_tertiary'))
              .textAlign(TextAlign.Center)
              .width('100%')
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
          .onAreaChange((_oldValue: Area, newValue: Area) => {
            const width = Number(newValue.width);
            if (width > 0) {
              this.contentWidth = width;
            }
          })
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
    .width('100%')
    .height('100%')
  }
}
