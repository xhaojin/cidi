/**
 * 文献编辑：修改元数据与摘要，并可重新选择 PDF 原文。
 */
import { common } from '@kit.AbilityKit';
import { picker } from '@kit.CoreFileKit';
import { AppTheme } from '../common/AppTheme';
import { AppRepository } from '../data/AppRepository';
import { PdfFileService } from '../data/PdfFileService';
import { FilterPill, PageHeader } from '../components/CommonComponents';
import { Literature, LiteratureLanguage, RepositoryState } from '../model/Models';
import { AppStorageV2 } from '@kit.ArkUI';

@ComponentV2
export struct LiteratureEditPage {
  @Param navStack: NavPathStack = new NavPathStack();
  @Param literatureId: string = '';
  @Local state: RepositoryState = AppStorageV2.connect(RepositoryState, () => new RepositoryState())!;
  @Local title: string = '';
  @Local authors: string = '';
  @Local yearText: string = '';
  @Local language: LiteratureLanguage = LiteratureLanguage.EN;
  @Local abstractText: string = '';
  @Local tagsText: string = '';
  @Local titleError: boolean = false;
  @Local newPdfUri: string = '';
  @Local newPdfName: string = '';
  @Local saving: boolean = false;

  aboutToAppear(): void {
    const item = this.currentLiterature();
    this.title = item.title;
    this.authors = item.authors;
    this.yearText = `${item.year}`;
    this.language = item.language;
    this.abstractText = item.abstract;
    this.tagsText = item.tags.join('、');
  }

  private currentLiterature(): Literature {
    for (let i = 0; i < this.state.literature.length; i++) {
      if (this.state.literature[i].id === this.literatureId) {
        return this.state.literature[i];
      }
    }
    return {
      id: '',
      title: '',
      authors: '',
      year: new Date().getFullYear(),
      language: LiteratureLanguage.EN,
      progress: 0,
      tags: [],
      abstract: '',
      starred: false,
      addedAt: new Date().toISOString(),
      pdfPath: '',
      pdfName: ''
    };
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
    return name !== undefined && name.length > 0 ? name : '尚未关联 PDF';
  }

  private pdfActionLabel(): string {
    if (this.newPdfUri.length > 0) {
      return '重新选择';
    }
    return this.hasPdf() || this.hasPdfRecord() ? '更换 PDF' : '选择 PDF';
  }

  private yearValue(): number {
    const parsed = Number(this.yearText);
    if (Number.isNaN(parsed) || parsed < 1900 || parsed > 2100) {
      return this.currentLiterature().year > 0 ? this.currentLiterature().year : new Date().getFullYear();
    }
    return parsed;
  }

  private parseTags(): string[] {
    const parts = this.tagsText.split(/[,，]/);
    const tags: string[] = [];
    for (let i = 0; i < parts.length; i++) {
      const tag = parts[i].trim();
      if (tag.length > 0 && tags.indexOf(tag) < 0) {
        tags.push(tag);
      }
    }
    return tags;
  }

  private async choosePdf(): Promise<void> {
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
      this.newPdfUri = uris[0];
      this.newPdfName = PdfFileService.fileNameFromUri(uris[0]);
    } catch (error) {
      this.getUIContext().getPromptAction().showToast({ message: '文件选择已取消或失败' });
    }
  }

  private async save(): Promise<void> {
    if (this.saving) {
      return;
    }
    const title = this.title.trim();
    if (title.length === 0) {
      this.titleError = true;
      this.getUIContext().getPromptAction().showToast({ message: '请填写文献标题' });
      return;
    }
    const authors = this.authors.trim().length > 0 ? this.authors.trim() : '待补充';
    AppRepository.updateLiterature(this.literatureId, title, authors, this.yearValue(), this.language,
      this.abstractText.trim(), this.parseTags());
    if (this.newPdfUri.length > 0) {
      this.saving = true;
      const ok = await AppRepository.replaceLiteraturePdf(this.literatureId, this.newPdfUri, this.newPdfName);
      this.saving = false;
      if (!ok) {
        this.getUIContext().getPromptAction().showToast({ message: '文献信息已保存，但 PDF 更新失败' });
        return;
      }
    }
    this.getUIContext().getPromptAction().showToast({ message: '文献已更新' });
    this.navStack.pop();
  }

  @Builder
  FieldLabel(text: string, required: boolean) {
    Row({ space: 3 }) {
      Text(text)
        .fontSize(12)
        .fontWeight(FontWeight.Medium)
        .fontColor($r('app.color.text_primary'))
      if (required) {
        Text('*')
          .fontSize(12)
          .fontColor(AppTheme.DANGER)
      }
    }
    .width('100%')
  }

  build() {
    NavDestination() {
      Scroll() {
        Row() {
          Column({ space: 16 }) {
            PageHeader({
              title: '编辑文献',
              subtitle: '修改题录信息，或更换 PDF 原文',
              showBack: true,
              actionLabel: this.saving ? '保存中' : '保存',
              actionIcon: $r('app.media.ic_check'),
              onBack: () => {
                this.navStack.pop();
              },
              onAction: () => {
                this.save();
              }
            })

            Column({ space: 10 }) {
              Text('PDF 原文')
                .fontSize(13)
                .fontWeight(FontWeight.Medium)
                .fontColor($r('app.color.text_primary'))
                .width('100%')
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
                  Text(this.newPdfName.length > 0 ? this.newPdfName : this.pdfDisplayName())
                    .fontSize(13)
                    .fontWeight(FontWeight.Medium)
                    .fontColor($r('app.color.text_primary'))
                    .maxLines(2)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                  Text(this.newPdfUri.length > 0 ? '保存后复制到本机' :
                    (this.hasPdf() ? '已保存在本机' : (this.hasPdfRecord() ? '文件缺失，请重新选择' : '仅导入题录时可以为空')))
                    .fontSize(10)
                    .fontColor(this.hasPdfRecord() && !this.hasPdf() && this.newPdfUri.length === 0 ?
                      AppTheme.DANGER : $r('app.color.text_tertiary'))
                }
                .alignItems(HorizontalAlign.Start)
                .layoutWeight(1)

                Button(this.pdfActionLabel())
                  .height(34)
                  .fontSize(11)
                  .fontColor($r('app.color.primary'))
                  .backgroundColor($r('app.color.bg_primary_soft'))
                  .borderRadius(10)
                  .onClick(() => {
                    this.choosePdf();
                  })
              }
              .width('100%')
            }
            .width('100%')
            .padding(16)
            .backgroundColor($r('app.color.bg_elevated'))
            .borderRadius(AppTheme.RADIUS_LG)
            .border({ width: 1, color: $r('app.color.border') })

            Column({ space: 15 }) {
              this.FieldLabel('文献标题', true)
              TextInput({ text: this.title, placeholder: '论文或书籍标题' })
                .height(46)
                .fontSize(14)
                .fontColor($r('app.color.text_primary'))
                .placeholderColor($r('app.color.text_tertiary'))
                .backgroundColor($r('app.color.input_bg'))
                .borderRadius(12)
                .border({
                  width: this.titleError ? 1 : 0,
                  color: this.titleError ? AppTheme.DANGER : Color.Transparent
                })
                .onChange((value: string) => {
                  this.title = value;
                  this.titleError = false;
                })

              this.FieldLabel('作者', false)
              TextInput({ text: this.authors, placeholder: '例如：Vaswani et al.' })
                .height(46)
                .fontSize(14)
                .fontColor($r('app.color.text_primary'))
                .placeholderColor($r('app.color.text_tertiary'))
                .backgroundColor($r('app.color.input_bg'))
                .borderRadius(12)
                .onChange((value: string) => {
                  this.authors = value;
                })

              Row({ space: 10 }) {
                Column({ space: 7 }) {
                  this.FieldLabel('年份', false)
                  TextInput({ text: this.yearText, placeholder: '2026' })
                    .height(46)
                    .fontSize(14)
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

                Column({ space: 7 }) {
                  this.FieldLabel('语言', false)
                  Row({ space: 7 }) {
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
                }
                .layoutWeight(1)
                .alignItems(HorizontalAlign.Start)
              }
              .width('100%')

              this.FieldLabel('标签', false)
              TextInput({ text: this.tagsText, placeholder: '用逗号分隔，例如：综述，注意力机制' })
                .height(46)
                .fontSize(14)
                .fontColor($r('app.color.text_primary'))
                .placeholderColor($r('app.color.text_tertiary'))
                .backgroundColor($r('app.color.input_bg'))
                .borderRadius(12)
                .onChange((value: string) => {
                  this.tagsText = value;
                })

              this.FieldLabel('摘要 / 阅读目标', false)
              TextArea({
                text: this.abstractText,
                placeholder: '记录摘要、关键结论或阅读目标'
              })
                .height(120)
                .fontSize(13)
                .fontColor($r('app.color.text_primary'))
                .placeholderColor($r('app.color.text_tertiary'))
                .backgroundColor($r('app.color.input_bg'))
                .borderRadius(12)
                .onChange((value: string) => {
                  this.abstractText = value;
                })
            }
            .width('100%')
            .padding(18)
            .backgroundColor($r('app.color.bg_elevated'))
            .borderRadius(AppTheme.RADIUS_XL)
            .border({ width: 1, color: $r('app.color.border') })

            Button(this.saving ? '保存中…' : '保存修改')
              .width('100%')
              .height(48)
              .fontSize(14)
              .fontWeight(FontWeight.Medium)
              .fontColor($r('app.color.text_on_primary'))
              .backgroundColor($r('app.color.primary'))
              .borderRadius(14)
              .onClick(() => {
                this.save();
              })

            Text('PDF 文件保存在本机，不会包含在 JSON 备份中；换机后需要在编辑页重新选择。')
              .fontSize(10)
              .fontColor($r('app.color.text_tertiary'))
              .width('100%')
              .textAlign(TextAlign.Center)
              .lineHeight(17)
              .padding({ top: 2, bottom: 20 })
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
