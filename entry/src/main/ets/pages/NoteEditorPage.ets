/**
 * 笔记编辑页：新建或编辑一条研究笔记。
 */
import { AppTheme } from '../common/AppTheme';
import { DateUtil } from '../common/DateUtil';
import { AppRepository } from '../data/AppRepository';
import { FilterPill, PageHeader, TagChip } from '../components/CommonComponents';
import { Note, NoteCategory, RepositoryState } from '../model/Models';
import { AppStorageV2 } from '@kit.ArkUI';

@ComponentV2
export struct NoteEditorPage {
  @Param navStack: NavPathStack = new NavPathStack();
  @Param noteId: string = '';
  @Local state: RepositoryState = AppStorageV2.connect(RepositoryState, () => new RepositoryState())!;
  @Local title: string = '';
  @Local content: string = '';
  @Local tagsText: string = '';
  @Local category: NoteCategory = NoteCategory.IDEA;

  aboutToAppear(): void {
    if (this.noteId.length === 0) {
      return;
    }
    for (let i = 0; i < this.state.notes.length; i++) {
      if (this.state.notes[i].id === this.noteId) {
        const item = this.state.notes[i];
        this.title = item.title;
        this.content = item.content;
        this.tagsText = item.tags.join('，');
        this.category = item.category;
        return;
      }
    }
  }

  private parseTags(): string[] {
    const normalized = this.tagsText.replace(/，/g, ',');
    const parts = normalized.split(',');
    const result: string[] = [];
    for (let i = 0; i < parts.length; i++) {
      const value = parts[i].trim();
      if (value.length > 0) {
        result.push(value);
      }
    }
    return result;
  }

  private subtitle(): string {
    if (this.noteId.length === 0) {
      return '先记下来，再慢慢整理';
    }
    for (let i = 0; i < this.state.notes.length; i++) {
      if (this.state.notes[i].id === this.noteId) {
        return `最后更新 ${DateUtil.relative(this.state.notes[i].updatedAt)}`;
      }
    }
    return '最后更新于刚才';
  }

  private save(): void {
    const title = this.title.trim().length > 0 ? this.title.trim() : '无标题笔记';
    const tags = this.parseTags();
    if (tags.length === 0) {
      tags.push(this.category === NoteCategory.IDEA ? '想法' :
        this.category === NoteCategory.METHOD ? '方法' :
          this.category === NoteCategory.RESULT ? '结果' : '待验证');
    }
    AppRepository.saveNote(title, this.content.trim(), this.category, tags, this.noteId);
    this.getUIContext().getPromptAction().showToast({ message: '笔记已保存' });
    this.navStack.pop();
  }

  private confirmDelete(): void {
      this.getUIContext().showAlertDialog({
      title: '删除这条笔记？',
      message: '删除后无法恢复。',
      primaryButton: {
        value: '取消',
        action: () => {
        }
      },
      secondaryButton: {
        value: '删除',
        action: () => {
          AppRepository.deleteNote(this.noteId);
          this.getUIContext().getPromptAction().showToast({ message: '笔记已删除' });
          this.navStack.pop();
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
              title: this.noteId.length === 0 ? '新建笔记' : '编辑笔记',
              subtitle: this.subtitle(),
              showBack: true,
              actionLabel: '保存',
              actionIcon: $r('app.media.ic_check'),
              onBack: () => {
                this.navStack.pop();
              },
              onAction: () => {
                this.save();
              }
            })

            Column({ space: 12 }) {
              TextInput({ text: this.title, placeholder: '给这条笔记一个标题' })
                .width('100%')
                .fontSize(23)
                .fontWeight(FontWeight.Bold)
                .fontColor($r('app.color.text_primary'))
                .placeholderColor($r('app.color.text_tertiary'))
                .backgroundColor(Color.Transparent)
                .padding({ left: 0, right: 0, top: 4, bottom: 4 })
                .onChange((value: string) => {
                  this.title = value;
                })

              Divider()
                .color($r('app.color.divider'))
                .strokeWidth(0.5)

              TextArea({
                text: this.content,
                placeholder: '记录实验现象、一个想法、一个待验证的假设……'
              })
                .width('100%')
                .height(310)
                .fontSize(14)
                .fontColor($r('app.color.text_primary'))
                .placeholderColor($r('app.color.text_tertiary'))
                .lineHeight(24)
                .backgroundColor(Color.Transparent)
                .padding({ left: 0, right: 0, top: 8, bottom: 8 })
                .onChange((value: string) => {
                  this.content = value;
                })
            }
            .width('100%')
            .padding(18)
            .backgroundColor($r('app.color.bg_elevated'))
            .borderRadius(AppTheme.RADIUS_XL)
            .border({ width: 1, color: $r('app.color.border') })

            Column({ space: 9 }) {
              Text('归类')
                .fontSize(12)
                .fontWeight(FontWeight.Medium)
                .fontColor($r('app.color.text_primary'))
              Row({ space: 7 }) {
                FilterPill({
                  label: '想法',
                  selected: this.category === NoteCategory.IDEA,
                  onSelect: () => {
                    this.category = NoteCategory.IDEA;
                  }
                })
                FilterPill({
                  label: '方法',
                  selected: this.category === NoteCategory.METHOD,
                  onSelect: () => {
                    this.category = NoteCategory.METHOD;
                  }
                })
                FilterPill({
                  label: '结果',
                  selected: this.category === NoteCategory.RESULT,
                  onSelect: () => {
                    this.category = NoteCategory.RESULT;
                  }
                })
                FilterPill({
                  label: '待验证',
                  selected: this.category === NoteCategory.VERIFY,
                  onSelect: () => {
                    this.category = NoteCategory.VERIFY;
                  }
                })
              }
            }
            .width('100%')
            .padding(16)
            .backgroundColor($r('app.color.bg_elevated'))
            .borderRadius(AppTheme.RADIUS_LG)
            .border({ width: 1, color: $r('app.color.border') })
            .alignItems(HorizontalAlign.Start)

            Column({ space: 8 }) {
              Text('标签')
                .fontSize(12)
                .fontWeight(FontWeight.Medium)
                .fontColor($r('app.color.text_primary'))
              TextInput({ text: this.tagsText, placeholder: '用逗号分隔，例如：实验，注意力机制' })
                .height(44)
                .fontSize(13)
                .fontColor($r('app.color.text_primary'))
                .placeholderColor($r('app.color.text_tertiary'))
                .backgroundColor($r('app.color.input_bg'))
                .borderRadius(11)
                .onChange((value: string) => {
                  this.tagsText = value;
                })
              if (this.parseTags().length > 0) {
                Row({ space: 6 }) {
                  ForEach(this.parseTags(), (tag: string) => {
                    TagChip({ text: tag, compact: true })
                  }, (tag: string) => tag)
                }
                .width('100%')
              }
            }
            .width('100%')
            .padding(16)
            .backgroundColor($r('app.color.bg_elevated'))
            .borderRadius(AppTheme.RADIUS_LG)
            .border({ width: 1, color: $r('app.color.border') })
            .alignItems(HorizontalAlign.Start)

            Row({ space: 6 }) {
              Image($r('app.media.ic_shield'))
                .width(12)
                .height(12)
                .fillColor($r('app.color.text_tertiary'))
              Text('笔记仅保存在本机，可在「我的」中备份')
                .fontSize(10)
                .fontColor($r('app.color.text_tertiary'))
            }
            .width('100%')
            .padding({ left: 2 })

            if (this.noteId.length > 0) {
              Button({ type: ButtonType.Normal }) {
                Row({ space: 6 }) {
                  Image($r('app.media.ic_trash'))
                    .width(15)
                    .height(15)
                    .fillColor(AppTheme.DANGER)
                  Text('删除这条笔记')
                    .fontSize(12)
                    .fontColor(AppTheme.DANGER)
                }
              }
              .height(42)
              .width('100%')
              .backgroundColor($r('app.color.bg_danger_soft'))
              .borderRadius(12)
              .onClick(() => {
                this.confirmDelete();
              })
            }

            Text(`记录于 ${DateUtil.fullDate(new Date())}`)
              .fontSize(10)
              .fontColor($r('app.color.text_tertiary'))
              .width('100%')
              .textAlign(TextAlign.Center)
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
