/**
 * 文献 PDF 阅读页：使用系统 PDF Kit 在应用内预览 PDF。
 */
import { AppTheme } from '../common/AppTheme';
import { PdfFileService } from '../data/PdfFileService';
import { PageHeader } from '../components/CommonComponents';
import { Literature, LiteratureLanguage, RepositoryState } from '../model/Models';
import { AppStorageV2 } from '@kit.ArkUI';
import { pdfService, pdfViewManager, PdfView } from '@kit.PDFKit';

@ComponentV2
export struct LiteraturePdfPage {
  @Param navStack: NavPathStack = new NavPathStack();
  @Param literatureId: string = '';
  @Local state: RepositoryState = AppStorageV2.connect(RepositoryState, () => new RepositoryState())!;
  @Local loading: boolean = true;
  @Local errorMessage: string = '';
  @Local pageCount: number = 0;
  private controller: pdfViewManager.PdfController = new pdfViewManager.PdfController();
  private loaded: boolean = false;

  aboutToAppear(): void {
    this.openPdf().catch((error: Error) => {
      this.errorMessage = 'PDF 加载失败';
      this.loading = false;
    });
  }

  aboutToDisappear(): void {
    if (this.loaded) {
      this.controller.releaseDocument();
      this.loaded = false;
    }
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
      abstract: '',
      starred: false,
      addedAt: '',
      pdfPath: '',
      pdfName: ''
    };
  }

  private pdfName(): string {
    const name = this.currentLiterature().pdfName;
    return name !== undefined && name.length > 0 ? name : 'PDF 原文';
  }

  private async openPdf(): Promise<void> {
    const literature = this.currentLiterature();
    if (literature.id.length === 0) {
      this.errorMessage = '文献不存在';
      this.loading = false;
      return;
    }
    if (!PdfFileService.exists(literature.pdfPath)) {
      this.errorMessage = 'PDF 文件不存在或已被移除，请回到文献编辑页重新选择 PDF。';
      this.loading = false;
      return;
    }
    try {
      this.controller.registerPageCountChangedListener((count: number) => {
        this.pageCount = count;
      });
      const result = await this.controller.loadDocument(literature.pdfPath as string);
      if (result === pdfService.ParseResult.PARSE_SUCCESS) {
        this.loaded = true;
        this.pageCount = this.controller.getPageCount();
        this.loading = false;
      } else {
        this.loading = false;
        if (result === pdfService.ParseResult.PARSE_ERROR_PASSWORD) {
          this.errorMessage = '该 PDF 已加密，当前暂不支持带密码浏览。';
        } else if (result === pdfService.ParseResult.PARSE_ERROR_FORMAT) {
          this.errorMessage = 'PDF 文件格式不正确。';
        } else {
          this.errorMessage = 'PDF 加载失败或文件已损坏。';
        }
      }
    } catch (error) {
      this.errorMessage = 'PDF 加载失败，请重试。';
      this.loading = false;
    }
  }

  build() {
    NavDestination() {
      Column() {
        Row() {
          PageHeader({
            title: 'PDF 阅读',
            subtitle: this.currentLiterature().title.length > 0 ?
              this.currentLiterature().title : this.pdfName(),
            showBack: true,
            onBack: () => {
              this.navStack.pop();
            }
          })
        }
        .width('100%')
        .constraintSize({ maxWidth: AppTheme.PAGE_MAX_WIDTH })
        .padding({
          left: AppTheme.PAGE_PADDING,
          right: AppTheme.PAGE_PADDING
        })

        if (this.loading) {
          Column({ space: 12 }) {
            LoadingProgress()
              .width(34)
              .height(34)
              .color($r('app.color.primary'))
            Text('正在加载 PDF…')
              .fontSize(13)
              .fontColor($r('app.color.text_secondary'))
          }
          .width('100%')
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
        } else if (this.errorMessage.length > 0) {
          Column({ space: 12 }) {
            Image($r('app.media.ic_literature'))
              .width(42)
              .height(42)
              .fillColor($r('app.color.text_tertiary'))
            Text('无法打开 PDF')
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.text_primary'))
            Text(this.errorMessage)
              .fontSize(12)
              .fontColor($r('app.color.text_secondary'))
              .textAlign(TextAlign.Center)
              .lineHeight(20)
              .padding({ left: 40, right: 40 })
            Button('返回文献')
              .height(40)
              .fontSize(13)
              .fontColor($r('app.color.primary'))
              .backgroundColor($r('app.color.bg_primary_soft'))
              .borderRadius(12)
              .onClick(() => {
                this.navStack.pop();
              })
          }
          .width('100%')
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
          .alignItems(HorizontalAlign.Center)
        } else {
          Row() {
            Text(this.pdfName())
              .fontSize(11)
              .fontColor($r('app.color.text_tertiary'))
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .layoutWeight(1)
            Text(this.pageCount > 0 ? `共 ${this.pageCount} 页` : '')
              .fontSize(11)
              .fontColor($r('app.color.text_tertiary'))
          }
          .width('100%')
          .constraintSize({ maxWidth: AppTheme.PAGE_MAX_WIDTH })
          .padding({
            left: AppTheme.PAGE_PADDING,
            right: AppTheme.PAGE_PADDING,
            bottom: 8
          })

          PdfView({
            controller: this.controller,
            pageLayout: pdfService.PageLayout.LAYOUT_SINGLE,
            isContinuous: true,
            showScroll: true,
            pageFit: pdfService.PageFit.FIT_WIDTH
          })
            .width('100%')
            .layoutWeight(1)
            .backgroundColor('#FFFFFF')
        }
      }
      .width('100%')
      .height('100%')
      .backgroundColor($r('app.color.bg_page'))
    }
    .hideTitleBar(true)
    .backgroundColor($r('app.color.bg_page'))
  }
}
