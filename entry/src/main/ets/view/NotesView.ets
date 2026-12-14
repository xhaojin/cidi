/**
 * 研究笔记：按研究阶段筛选，支持搜索、置顶与快速记录。
 */
import { AppTheme } from '../common/AppTheme';
import { DateUtil } from '../common/DateUtil';
import { AppRepository } from '../data/AppRepository';
import {
  EmptyState,
  FilterPill,
  PageHeader,
  SearchField,
  TagChip
} from '../components/CommonComponents';
import { ModelLabels, Note, NoteCategory, RepositoryState } from '../model/Models';
import { AppStorageV2 } from '@kit.ArkUI';

class NoteFilterOption {
  key: string;
  label: string;

  constructor(key: string, label: string) {
    this.key = key;
    this.label = label;
  }
}

@ComponentV2
export struct NotesView {
  @Local state: RepositoryState = AppStorageV2.connect(RepositoryState, () => new RepositoryState())!;
  @Local keyword: string = '';
  @Local filterKey: string = 'all';
  @Local contentWidth: number = 0;
  @Param onOpenNote: (id: string) => void = () => {
  };

  private isWide(): boolean {
    return this.contentWidth >= 900;
  }

  private cardWidth(): string {
    return this.isWide() ? '48.8%' : '100%';
  }

  private filters: NoteFilterOption[] = [
    new NoteFilterOption('all', '全部'),
    new NoteFilterOption('idea', '想法'),
    new NoteFilterOption('method', '方法'),
    new NoteFilterOption('result', '结果'),
    new NoteFilterOption('verify', '待验证')
  ];

  private filteredNotes(): Note[] {
    const keyword = this.keyword.trim().toLowerCase();
    const result = this.state.notes.filter((item: Note) => {
      if (this.filterKey !== 'all' && `${item.category}` !== this.filterKey) {
        return false;
      }
      if (keyword.length === 0) {
        return true;
      }
      if (item.title.toLowerCase().includes(keyword) || item.content.toLowerCase().includes(keyword)) {
        return true;
      }
      for (let i = 0; i < item.tags.length; i++) {
        if (item.tags[i].toLowerCase().includes(keyword)) {
          return true;
        }
      }
      return false;
    });
    result.sort((a: Note, b: Note) => {
      if (a.pinned !== b.pinned) {
        return a.pinned ? -1 : 1;
      }
      return new Date(b.updatedAt).getTime() - new Date(a.updatedAt).getTime();
    });
    return result;
  }

  private showNoteMenu(item: Note): void {
    this.getUIContext().showAlertDialog({
      title: item.title,
      message: '选择要执行的操作。删除后不可撤销。',
      primaryButton: {
        value: item.pinned ? '取消置顶' : '置顶笔记',
        action: () => {
          AppRepository.toggleNotePin(item.id);
        }
      },
      secondaryButton: {
        value: '删除',
        fontColor: AppTheme.DANGER,
        action: () => {
          this.confirmDeleteNote(item);
        }
      }
    });
  }

  private confirmDeleteNote(item: Note): void {
    this.getUIContext().showAlertDialog({
      title: '删除这条笔记？',
      message: `“${item.title}”删除后无法恢复。`,
      primaryButton: {
        value: '取消',
        action: () => {
        }
      },
      secondaryButton: {
        value: '确认删除',
        fontColor: AppTheme.DANGER,
        action: () => {
          AppRepository.deleteNote(item.id);
        }
      }
    });
  }

  @Builder
  NoteCard(item: Note, cardWidth: string) {
    Column({ space: 10 }) {
      Row({ space: 8 }) {
        TagChip({
          text: ModelLabels.noteCategory(item.category),
          tone: ModelLabels.noteBadgeColor(item.category),
          bgColor: ModelLabels.noteBadgeBackground(item.category),
          compact: true
        })
        if (item.pinned) {
          Row({ space: 3 }) {
            Image($r('app.media.ic_bookmark'))
              .width(10)
              .height(10)
              .fillColor($r('app.color.primary'))
            Text('置顶')
              .fontSize(9)
              .fontColor($r('app.color.primary'))
          }
          .padding({ left: 2 })
        }
        Blank()
        Image($r('app.media.ic_more'))
          .width(18)
          .height(18)
          .fillColor($r('app.color.text_tertiary'))
          .padding({ left: 4, top: 4, bottom: 4 })
          .onClick(() => {
            this.showNoteMenu(item);
          })
          .accessibilityText('笔记菜单')
      }
      .width('100%')

      Text(item.title)
        .fontSize(17)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .width('100%')

      Text(item.content)
        .fontSize(13)
        .fontColor($r('app.color.text_secondary'))
        .lineHeight(21)
        .maxLines(3)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .width('100%')

      Row({ space: 6 }) {
        ForEach(item.tags.slice(0, 3), (tag: string) => {
          TagChip({ text: tag, compact: true })
        }, (tag: string) => tag)
      }
      .width('100%')

      Row({ space: 5 }) {
        Image($r('app.media.ic_clock'))
          .width(11)
          .height(11)
          .fillColor($r('app.color.text_tertiary'))
        Text(DateUtil.relative(item.updatedAt))
          .fontSize(10)
          .fontColor($r('app.color.text_tertiary'))
        Blank()
        Text('编辑 ›')
          .fontSize(10)
          .fontColor($r('app.color.primary'))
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
      this.onOpenNote(item.id);
    })
  }

  build() {
    Scroll() {
      Row() {
        Column({ space: 14 }) {
          PageHeader({
            title: '研究笔记',
            subtitle: '随手记下，之后再连成线',
            actionLabel: '记录',
            actionIcon: $r('app.media.ic_edit'),
            onAction: () => {
              this.onOpenNote('');
            }
          })

          SearchField({
            placeholder: '搜索标题、内容、标签',
            keyword: this.keyword,
            onChanged: (value: string) => {
              this.keyword = value;
            }
          })

          Scroll() {
            Row({ space: 8 }) {
              ForEach(this.filters, (item: NoteFilterOption) => {
                FilterPill({
                  label: item.label,
                  selected: this.filterKey === item.key,
                  onSelect: () => {
                    this.filterKey = item.key;
                  }
                })
              }, (item: NoteFilterOption) => item.key)
            }
          }
          .width('100%')
          .scrollable(ScrollDirection.Horizontal)
          .scrollBar(BarState.Off)
          .edgeEffect(EdgeEffect.Spring)

          Row() {
            Text(`${this.filteredNotes().length} 条笔记`)
              .fontSize(11)
              .fontColor($r('app.color.text_tertiary'))
            Blank()
            Text('置顶优先 · 最近更新')
              .fontSize(11)
              .fontColor($r('app.color.text_tertiary'))
          }
          .width('100%')
          .padding({ left: 2, right: 2 })

          if (this.filteredNotes().length === 0) {
            EmptyState({
              title: this.keyword.length > 0 ? '没有找到相关笔记' : '还没有研究笔记',
              subtitle: this.keyword.length > 0 ? '试试更短的关键词。' : '记录一个想法、一条方法，或一个待验证假设。',
              icon: $r('app.media.ic_note')
            })
          } else {
            Flex({
              wrap: FlexWrap.Wrap,
              justifyContent: FlexAlign.SpaceBetween,
              alignItems: ItemAlign.Start
            }) {
              ForEach(this.filteredNotes(), (item: Note) => {
                this.NoteCard(item, this.cardWidth())
              }, (item: Note) => `${item.id}_${item.updatedAt}_${item.pinned}_${this.isWide() ? 'w' : 'n'}`)
            }
            .width('100%')
          }

          Row({ space: 8 }) {
            Text('提示')
              .fontSize(10)
              .fontWeight(FontWeight.Medium)
              .fontColor($r('app.color.primary'))
              .backgroundColor($r('app.color.bg_primary_soft'))
              .borderRadius(6)
              .padding({ left: 7, right: 7, top: 3, bottom: 3 })
            Text('把“待验证”的假设定期回看，是研究推进的关键。')
              .fontSize(11)
              .fontColor($r('app.color.text_tertiary'))
              .layoutWeight(1)
              .lineHeight(17)
          }
          .width('100%')
          .padding({ top: 2, bottom: 18 })
        }
        .width('100%')
        .constraintSize({ maxWidth: AppTheme.PAGE_MAX_WIDTH })
        .padding({
          left: AppTheme.PAGE_PADDING,
          right: AppTheme.PAGE_PADDING,
          top: 8,
          bottom: 28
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
}
