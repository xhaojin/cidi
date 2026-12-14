/**
 * 课题页：按状态筛选长期研究项目，并支持新建课题。
 */
import { AppTheme } from '../common/AppTheme';
import { AppRepository } from '../data/AppRepository';
import { EmptyState, FilterPill, PageHeader, ProgressBar, StatusBadge } from '../components/CommonComponents';
import { RepositoryState, Topic, TopicStatus } from '../model/Models';
import { AppStorageV2 } from '@kit.ArkUI';

class TopicFilterOption {
  key: string;
  label: string;

  constructor(key: string, label: string) {
    this.key = key;
    this.label = label;
  }
}

@CustomDialog
struct CreateTopicDialog {
  controller?: CustomDialogController;
  onCreate: (title: string, description: string) => void = () => {
  };
  @State title: string = '';
  @State description: string = '';

  build() {
    Column({ space: 16 }) {
      Row() {
        Text('新建课题')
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
        Text('课题名称')
          .fontSize(12)
          .fontColor($r('app.color.text_secondary'))
        TextInput({ text: this.title, placeholder: '例如：博士论文 · 序列模型研究' })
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

      Column({ space: 7 }) {
        Text('一句话描述')
          .fontSize(12)
          .fontColor($r('app.color.text_secondary'))
        TextArea({ text: this.description, placeholder: '这项研究要解决什么问题？' })
          .height(92)
          .fontSize(14)
          .fontColor($r('app.color.text_primary'))
          .placeholderColor($r('app.color.text_tertiary'))
          .backgroundColor($r('app.color.input_bg'))
          .borderRadius(12)
          .onChange((value: string) => {
            this.description = value;
          })
      }
      .width('100%')
      .alignItems(HorizontalAlign.Start)

      Button('创建课题')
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
          this.onCreate(this.title.trim(), this.description.trim());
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
export struct TopicsView {
  @Local state: RepositoryState = AppStorageV2.connect(RepositoryState, () => new RepositoryState())!;
  @Local filterKey: string = 'all';
  @Local contentWidth: number = 0;
  @Param onOpenTopic: (id: string) => void = () => {
  };

  private isWide(): boolean {
    return this.contentWidth >= 900;
  }

  private cardWidth(): string {
    return this.isWide() ? '48.8%' : '100%';
  }
  private filters: TopicFilterOption[] = [
    new TopicFilterOption('all', '全部'),
    new TopicFilterOption('active', '进行中'),
    new TopicFilterOption('completed', '已完成'),
    new TopicFilterOption('paused', '已暂停')
  ];
  private createDialog: CustomDialogController = new CustomDialogController({
    builder: CreateTopicDialog({
      onCreate: (title: string, description: string) => {
        AppRepository.addTopic(title, description);
      }
    }),
    autoCancel: true,
    customStyle: true,
    alignment: DialogAlignment.Bottom,
    offset: { dx: 0, dy: -18 }
  });

  private filteredTopics(): Topic[] {
    if (this.filterKey === 'all') {
      return this.state.topics;
    }
    let status = TopicStatus.ACTIVE;
    if (this.filterKey === 'completed') {
      status = TopicStatus.COMPLETED;
    } else if (this.filterKey === 'paused') {
      status = TopicStatus.PAUSED;
    }
    return this.state.topics.filter((item: Topic) => item.status === status);
  }

  private averageProgress(): number {
    if (this.filteredTopics().length === 0) {
      return 0;
    }
    let total = 0;
    const items = this.filteredTopics();
    for (let i = 0; i < items.length; i++) {
      total += items[i].progress;
    }
    return Math.round(total / items.length);
  }

  @Builder
  TopicCard(item: Topic, cardWidth: string) {
    Column({ space: 12 }) {
      Row({ space: 10 }) {
        Text(item.title)
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .layoutWeight(1)
        StatusBadge({ status: item.status })
      }
      .width('100%')
      .alignItems(VerticalAlign.Top)

      Column({ space: 7 }) {
        Row() {
          Text('研究进度')
            .fontSize(11)
            .fontColor($r('app.color.text_tertiary'))
          Blank()
          Text(`${item.progress}%`)
            .fontSize(12)
            .fontWeight(FontWeight.Medium)
            .fontColor($r('app.color.text_primary'))
        }
        .width('100%')

        ProgressBar({
          value: item.progress,
          barColor: item.status === TopicStatus.COMPLETED ? AppTheme.SUCCESS : AppTheme.PRIMARY,
          barHeight: 7
        })
      }
      .width('100%')

      if (item.nextStep.length > 0 && item.status === TopicStatus.ACTIVE) {
        Row({ space: 7 }) {
          Row()
            .width(4)
            .height(4)
            .borderRadius(2)
            .backgroundColor($r('app.color.primary'))
          Text(item.nextStep)
            .fontSize(11)
            .fontColor($r('app.color.text_secondary'))
            .layoutWeight(1)
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
          Image($r('app.media.ic_chevron_right'))
            .width(12)
            .height(12)
            .fillColor($r('app.color.text_tertiary'))
        }
        .width('100%')
        .padding({ left: 10, right: 10, top: 8, bottom: 8 })
        .backgroundColor($r('app.color.bg_subtle'))
        .borderRadius(9)
      }

      Divider()
        .color($r('app.color.divider'))
        .strokeWidth(0.5)

      Row() {
        Column({ space: 2 }) {
          Text('开始')
            .fontSize(9)
            .fontColor($r('app.color.text_tertiary'))
          Text(item.startDate)
            .fontSize(11)
            .fontColor($r('app.color.text_secondary'))
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)

        Column({ space: 2 }) {
          Text('任务')
            .fontSize(9)
            .fontColor($r('app.color.text_tertiary'))
          Text(`${item.taskCount}`)
            .fontSize(11)
            .fontColor($r('app.color.text_secondary'))
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)

        Column({ space: 2 }) {
          Text('笔记')
            .fontSize(9)
            .fontColor($r('app.color.text_tertiary'))
          Text(`${item.noteCount}`)
            .fontSize(11)
            .fontColor($r('app.color.text_secondary'))
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)
      }
      .width('100%')
    }
    .width(cardWidth)
    .padding(17)
    .backgroundColor($r('app.color.bg_elevated'))
    .borderRadius(AppTheme.RADIUS_LG)
    .border({ width: 1, color: $r('app.color.border') })
    .margin({ bottom: 14 })
    .onClick(() => {
      this.onOpenTopic(item.id);
    })
  }

  build() {
    Scroll() {
      Row() {
        Column({ space: 14 }) {
          PageHeader({
            title: '课题',
            subtitle: '把长期研究，拆成可推进的阶段',
            actionLabel: '新建',
            actionIcon: $r('app.media.ic_plus'),
            onAction: () => {
              this.createDialog.open();
            }
          })

          Row({ space: 8 }) {
            ForEach(this.filters, (item: TopicFilterOption) => {
              FilterPill({
                label: item.label,
                selected: this.filterKey === item.key,
                onSelect: () => {
                  this.filterKey = item.key;
                }
              })
            }, (item: TopicFilterOption) => item.key)
          }
          .width('100%')

          if (this.filteredTopics().length > 0) {
            Row() {
              Text(`${this.filteredTopics().length} 个课题`)
                .fontSize(11)
                .fontColor($r('app.color.text_tertiary'))
              Text('·')
                .fontSize(11)
                .fontColor($r('app.color.text_tertiary'))
                .margin({ left: 5, right: 5 })
              Text(`平均进度 ${this.averageProgress()}%`)
                .fontSize(11)
                .fontColor($r('app.color.text_tertiary'))
              Blank()
              Text('最近更新')
                .fontSize(11)
                .fontColor($r('app.color.text_tertiary'))
            }
            .width('100%')
            .padding({ left: 2, right: 2 })
          }

          if (this.filteredTopics().length === 0) {
            EmptyState({
              title: '这个状态下还没有课题',
              subtitle: '新建一个课题，或切换到其他状态看看。',
              icon: $r('app.media.ic_folder')
            })
          } else {
            Flex({
              wrap: FlexWrap.Wrap,
              justifyContent: FlexAlign.SpaceBetween,
              alignItems: ItemAlign.Start
            }) {
              ForEach(this.filteredTopics(), (item: Topic) => {
                this.TopicCard(item, this.cardWidth())
              }, (item: Topic) => `${item.id}_${item.progress}_${item.status}_${this.isWide() ? 'w' : 'n'}`)
            }
            .width('100%')
          }

          Text('课题状态会随进度自动流转 · 完成度以里程碑与任务汇总')
            .fontSize(10)
            .fontColor($r('app.color.text_tertiary'))
            .textAlign(TextAlign.Center)
            .width('100%')
            .padding({ top: 4, bottom: 10 })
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
