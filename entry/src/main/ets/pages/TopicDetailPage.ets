/**
 * 课题详情：查看研究目标、推进任务与更新进度。
 */
import { AppTheme } from '../common/AppTheme';
import { AppRepository } from '../data/AppRepository';
import { PageHeader, ProgressBar, StatusBadge } from '../components/CommonComponents';
import {
  ModelLabels, RepositoryState, RouteName, RouteParam, Task,
  Topic,
  TopicStatus
} from '../model/Models';
import { AppStorageV2 } from '@kit.ArkUI';

@ComponentV2
export struct TopicDetailPage {
  @Param navStack: NavPathStack = new NavPathStack();
  @Param topicId: string = '';
  @Local state: RepositoryState = AppStorageV2.connect(RepositoryState, () => new RepositoryState())!;
  @Local draftProgress: number = 0;

  aboutToAppear(): void {
    this.draftProgress = this.currentTopic().progress;
  }

  private currentTopic(): Topic {
    for (let i = 0; i < this.state.topics.length; i++) {
      if (this.state.topics[i].id === this.topicId) {
        return this.state.topics[i];
      }
    }
    return {
      id: '',
      title: '课题不存在',
      description: '该课题可能已被删除。',
      nextStep: '',
      status: TopicStatus.PAUSED,
      progress: 0,
      startDate: '',
      taskCount: 0,
      noteCount: 0
    };
  }

  private relatedTasks(): Task[] {
    return this.state.tasks.filter((item: Task) => item.topicId === this.topicId);
  }

  private saveProgress(): void {
    const value = Math.round(this.draftProgress);
    AppRepository.updateTopicProgress(this.topicId, value);
    this.getUIContext().getPromptAction().showToast({ message: value >= 100 ? '课题已完成' : `进度已更新为 ${value}%` });
  }

  private completeTopic(): void {
    this.draftProgress = 100;
    AppRepository.updateTopicProgress(this.topicId, 100);
    this.getUIContext().getPromptAction().showToast({ message: '已标记为完成' });
  }

  private openEdit(): void {
    this.navStack.pushPathByName(RouteName.TOPIC_EDIT, new RouteParam(this.topicId));
  }

  private confirmDeleteTopic(): void {
    const title = this.currentTopic().title;
    const taskCount = this.relatedTasks().length;
    const message = taskCount > 0 ?
      `确定删除“${title}”吗？其关联的 ${taskCount} 项任务也会一并删除，且无法恢复。` :
      `确定删除“${title}”吗？删除后无法恢复。`;
    this.getUIContext().showAlertDialog({
      title: '删除课题？',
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
          AppRepository.deleteTopic(this.topicId);
          this.navStack.pop();
          this.getUIContext().getPromptAction().showToast({ message: '课题已删除' });
        }
      }
    });
  }

  private confirmDeleteTask(task: Task): void {
    this.getUIContext().showAlertDialog({
      title: '删除任务？',
      message: `确定删除“${task.title}”吗？删除后无法恢复。`,
      primaryButton: {
        value: '取消',
        action: () => {
        }
      },
      secondaryButton: {
        value: '删除',
        fontColor: AppTheme.DANGER,
        action: () => {
          AppRepository.deleteTask(task.id);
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
              title: '课题详情',
              showBack: true,
              actionLabel: this.currentTopic().progress >= 100 ? '已完成' : '完成',
              actionIcon: $r('app.media.ic_check'),
              onBack: () => {
                this.navStack.pop();
              },
              onAction: () => {
                this.completeTopic();
              }
            })

            // Hero
            Column({ space: 13 }) {
              Row({ space: 9 }) {
                StatusBadge({ status: this.currentTopic().status })
                Text('长期研究')
                  .fontSize(10)
                  .fontColor($r('app.color.text_tertiary'))
                Blank()
              }
              .width('100%')

              Text(this.currentTopic().title)
                .fontSize(25)
                .fontWeight(FontWeight.Bold)
                .fontColor($r('app.color.text_primary'))
                .lineHeight(34)
                .width('100%')

              Text(this.currentTopic().description)
                .fontSize(13)
                .fontColor($r('app.color.text_secondary'))
                .lineHeight(22)
                .width('100%')

              Column({ space: 7 }) {
                Row() {
                  Text('研究进度')
                    .fontSize(11)
                    .fontColor($r('app.color.text_tertiary'))
                  Blank()
                  Text(`${this.currentTopic().progress}%`)
                    .fontSize(18)
                    .fontWeight(FontWeight.Bold)
                    .fontColor($r('app.color.primary'))
                }
                .width('100%')
                ProgressBar({
                  value: this.currentTopic().progress,
                  barColor: this.currentTopic().status === TopicStatus.COMPLETED ? AppTheme.SUCCESS : AppTheme.PRIMARY,
                  barHeight: 8
                })
              }
              .width('100%')

              Row() {
                Column({ space: 3 }) {
                  Text('开始日期')
                    .fontSize(9)
                    .fontColor($r('app.color.text_tertiary'))
                  Text(this.currentTopic().startDate)
                    .fontSize(12)
                    .fontColor($r('app.color.text_primary'))
                }
                .layoutWeight(1)
                .alignItems(HorizontalAlign.Start)

                Column({ space: 3 }) {
                  Text('关联任务')
                    .fontSize(9)
                    .fontColor($r('app.color.text_tertiary'))
                  Text(`${this.currentTopic().taskCount}`)
                    .fontSize(12)
                    .fontColor($r('app.color.text_primary'))
                }
                .layoutWeight(1)
                .alignItems(HorizontalAlign.Start)

                Column({ space: 3 }) {
                  Text('研究笔记')
                    .fontSize(9)
                    .fontColor($r('app.color.text_tertiary'))
                  Text(`${this.currentTopic().noteCount}`)
                    .fontSize(12)
                    .fontColor($r('app.color.text_primary'))
                }
                .layoutWeight(1)
                .alignItems(HorizontalAlign.Start)
              }
              .width('100%')
              .padding({ top: 2 })
            }
            .width('100%')
            .padding(18)
            .backgroundColor($r('app.color.bg_elevated'))
            .borderRadius(AppTheme.RADIUS_XL)
            .border({ width: 1, color: $r('app.color.border') })

            Row({ space: 10 }) {
              Button('编辑课题')
                .layoutWeight(1)
                .height(40)
                .fontSize(12)
                .fontColor($r('app.color.primary'))
                .backgroundColor($r('app.color.bg_elevated'))
                .border({ width: 1, color: $r('app.color.border') })
                .borderRadius(12)
                .onClick(() => {
                  this.openEdit();
                })
              Button('删除课题')
                .layoutWeight(1)
                .height(40)
                .fontSize(12)
                .fontColor(AppTheme.DANGER)
                .backgroundColor($r('app.color.bg_danger_soft'))
                .borderRadius(12)
                .onClick(() => {
                  this.confirmDeleteTopic();
                })
            }
            .width('100%')

            if (this.currentTopic().nextStep.length > 0) {
              Row({ space: 12 }) {
                Column() {
                  Image($r('app.media.ic_goal'))
                    .width(18)
                    .height(18)
                    .fillColor($r('app.color.primary'))
                }
                .width(38)
                .height(38)
                .borderRadius(12)
                .backgroundColor($r('app.color.bg_primary_soft'))
                .justifyContent(FlexAlign.Center)
                .alignItems(HorizontalAlign.Center)

                Column({ space: 3 }) {
                  Text('下一步')
                    .fontSize(10)
                    .fontColor($r('app.color.text_tertiary'))
                  Text(this.currentTopic().nextStep)
                    .fontSize(12)
                    .fontColor($r('app.color.text_primary'))
                    .lineHeight(19)
                }
                .alignItems(HorizontalAlign.Start)
                .layoutWeight(1)
              }
              .width('100%')
              .padding(14)
              .backgroundColor($r('app.color.bg_primary_soft'))
              .borderRadius(AppTheme.RADIUS_MD)
            }

            // Progress editor
            Column({ space: 9 }) {
              Row() {
                Text('更新进度')
                  .fontSize(14)
                  .fontWeight(FontWeight.Medium)
                  .fontColor($r('app.color.text_primary'))
                Blank()
                Text(`${Math.round(this.draftProgress)}%`)
                  .fontSize(13)
                  .fontWeight(FontWeight.Bold)
                  .fontColor($r('app.color.primary'))
              }
              .width('100%')

              Slider({
                value: this.draftProgress,
                min: 0,
                max: 100,
                step: 1,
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
                Text('拖动记录当前推进程度')
                  .fontSize(9)
                  .fontColor($r('app.color.text_tertiary'))
                Blank()
                Button('保存进度')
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

            // Tasks
            Row() {
              Text('关联任务')
                .fontSize(16)
                .fontWeight(FontWeight.Bold)
                .fontColor($r('app.color.text_primary'))
                .layoutWeight(1)
              Text(`${this.relatedTasks().length} 项`)
                .fontSize(10)
                .fontColor($r('app.color.text_tertiary'))
            }
            .width('100%')
            .padding({ top: 2 })

            Column() {
              if (this.relatedTasks().length === 0) {
                Text('这个课题暂时没有关联任务。')
                  .fontSize(12)
                  .fontColor($r('app.color.text_tertiary'))
                  .padding(16)
              } else {
                ForEach(this.relatedTasks(), (task: Task, index: number) => {
                  Row({ space: 10 }) {
                    Stack({ alignContent: Alignment.Center }) {
                      Row()
                        .width(20)
                        .height(20)
                        .borderRadius(6)
                        .border({
                          width: 1.5,
                          color: task.done ? AppTheme.PRIMARY : $r('app.color.border')
                        })
                        .backgroundColor(task.done ? AppTheme.PRIMARY : Color.Transparent)
                      if (task.done) {
                        Image($r('app.media.ic_check'))
                          .width(12)
                          .height(12)
                          .fillColor('#FFFFFF')
                      }
                    }
                    .width(20)
                    .height(20)
                    .onClick(() => {
                      AppRepository.toggleTask(task.id);
                    })

                    Column({ space: 3 }) {
                      Text(task.title)
                        .fontSize(13)
                        .fontColor(task.done ? $r('app.color.text_tertiary') : $r('app.color.text_primary'))
                        .decoration({
                          type: task.done ? TextDecorationType.LineThrough : TextDecorationType.None,
                          color: $r('app.color.text_tertiary')
                        })
                      Text(`${ModelLabels.focus(task.category)} · ${task.dueDate}`)
                        .fontSize(9)
                        .fontColor($r('app.color.text_tertiary'))
                    }
                    .alignItems(HorizontalAlign.Start)
                    .layoutWeight(1)
                    .onClick(() => {
                      AppRepository.toggleTask(task.id);
                    })

                    Image($r('app.media.ic_trash'))
                      .width(24)
                      .height(24)
                      .fillColor($r('app.color.text_tertiary'))
                      .padding(5)
                      .onClick(() => {
                        this.confirmDeleteTask(task);
                      })
                  }
                  .width('100%')
                  .padding({ left: 14, right: 14, top: 11, bottom: 11 })

                  if (index < this.relatedTasks().length - 1) {
                    Divider().color($r('app.color.divider')).strokeWidth(0.5).margin({ left: 44 })
                  }
                }, (task: Task) => `${task.id}_${task.done}`)
              }
            }
            .width('100%')
            .backgroundColor($r('app.color.bg_elevated'))
            .borderRadius(AppTheme.RADIUS_LG)
            .border({ width: 1, color: $r('app.color.border') })

            Text('进度变化会同步到课题列表与首页统计')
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
      this.draftProgress = this.currentTopic().progress;
    })
    .backgroundColor($r('app.color.bg_page'))
  }
}
