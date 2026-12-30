/**
 * 课题编辑：修改名称、描述、下一步与状态。
 */
import { AppTheme } from '../common/AppTheme';
import { AppRepository } from '../data/AppRepository';
import { FilterPill, PageHeader } from '../components/CommonComponents';
import { RepositoryState, Topic, TopicStatus } from '../model/Models';
import { AppStorageV2 } from '@kit.ArkUI';

@ComponentV2
export struct TopicEditPage {
  @Param navStack: NavPathStack = new NavPathStack();
  @Param topicId: string = '';
  @Local state: RepositoryState = AppStorageV2.connect(RepositoryState, () => new RepositoryState())!;
  @Local title: string = '';
  @Local description: string = '';
  @Local nextStep: string = '';
  @Local status: TopicStatus = TopicStatus.ACTIVE;
  @Local titleError: boolean = false;

  aboutToAppear(): void {
    const topic = this.currentTopic();
    this.title = topic.title;
    this.description = topic.description;
    this.nextStep = topic.nextStep;
    this.status = topic.status;
  }

  private currentTopic(): Topic {
    for (let i = 0; i < this.state.topics.length; i++) {
      if (this.state.topics[i].id === this.topicId) {
        return this.state.topics[i];
      }
    }
    return {
      id: '',
      title: '',
      description: '',
      nextStep: '',
      status: TopicStatus.ACTIVE,
      progress: 0,
      startDate: '',
      taskCount: 0,
      noteCount: 0
    };
  }

  private save(): void {
    const title = this.title.trim();
    if (title.length === 0) {
      this.titleError = true;
      this.getUIContext().getPromptAction().showToast({ message: '请填写课题名称' });
      return;
    }
    AppRepository.updateTopic(this.topicId, title, this.description.trim(), this.nextStep.trim(), this.status);
    this.getUIContext().getPromptAction().showToast({ message: '课题已更新' });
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
              title: '编辑课题',
              subtitle: '修改课题名称、描述、下一步与状态',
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

            Column({ space: 15 }) {
              this.FieldLabel('课题名称', true)
              TextInput({ text: this.title, placeholder: '例如：博士论文 · 序列模型研究' })
                .height(46)
                .fontSize(14)
                .fontColor($r('app.color.text_primary'))
                .placeholderColor($r('app.color.text_tertiary'))
                .backgroundColor($r('app.color.input_bg'))
                .borderRadius(12)
                .maxLength(60)
                .border({
                  width: this.titleError ? 1 : 0,
                  color: this.titleError ? AppTheme.DANGER : Color.Transparent
                })
                .onChange((value: string) => {
                  this.title = value;
                  this.titleError = false;
                })

              this.FieldLabel('研究描述', false)
              TextArea({
                text: this.description,
                placeholder: '这项研究要解决什么问题？'
              })
                .height(104)
                .fontSize(13)
                .fontColor($r('app.color.text_primary'))
                .placeholderColor($r('app.color.text_tertiary'))
                .backgroundColor($r('app.color.input_bg'))
                .borderRadius(12)
                .onChange((value: string) => {
                  this.description = value;
                })

              this.FieldLabel('下一步', false)
              TextArea({
                text: this.nextStep,
                placeholder: '接下来最重要的一步是什么？'
              })
                .height(82)
                .fontSize(13)
                .fontColor($r('app.color.text_primary'))
                .placeholderColor($r('app.color.text_tertiary'))
                .backgroundColor($r('app.color.input_bg'))
                .borderRadius(12)
                .onChange((value: string) => {
                  this.nextStep = value;
                })

              this.FieldLabel('课题状态', false)
              Row({ space: 7 }) {
                FilterPill({
                  label: '进行中',
                  selected: this.status === TopicStatus.ACTIVE,
                  onSelect: () => {
                    this.status = TopicStatus.ACTIVE;
                  }
                })
                FilterPill({
                  label: '已暂停',
                  selected: this.status === TopicStatus.PAUSED,
                  onSelect: () => {
                    this.status = TopicStatus.PAUSED;
                  }
                })
                FilterPill({
                  label: '已完成',
                  selected: this.status === TopicStatus.COMPLETED,
                  onSelect: () => {
                    this.status = TopicStatus.COMPLETED;
                  }
                })
              }
              .width('100%')
            }
            .width('100%')
            .padding(18)
            .backgroundColor($r('app.color.bg_elevated'))
            .borderRadius(AppTheme.RADIUS_XL)
            .border({ width: 1, color: $r('app.color.border') })

            Button('保存修改')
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

            Text('课题进度仍可在详情页通过滑杆调整；设为“已完成”时进度会同步为 100%。')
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
