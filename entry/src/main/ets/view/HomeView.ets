/**
 * 首页：今日行动 + 本周节奏 + 下一里程碑。
 */
import { AppTheme } from '../common/AppTheme';
import { DateUtil } from '../common/DateUtil';
import { AppRepository, StoreKeys } from '../data/AppRepository';
import { SeedData } from '../data/SeedData';
import { FocusDonut } from '../components/FocusDonut';
import { EmptyState, MetricCard, SectionHeader } from '../components/CommonComponents';
import {
  FocusCategory,
  Literature,
  Milestone,
  MilestoneStatus,
  ModelLabels,
  Task,
  Topic,
  TopicStatus,
  UserProfile,
  WeeklyFocus,
  WeeklyGoal
} from '../model/Models';

@Component
export struct HomeView {
  @StorageLink(StoreKeys.TASKS) tasks: Task[] = [];
  @StorageLink(StoreKeys.TOPICS) topics: Topic[] = [];
  @StorageLink(StoreKeys.LITERATURE) literature: Literature[] = [];
  @StorageLink(StoreKeys.GOALS) goals: WeeklyGoal[] = [];
  @StorageLink(StoreKeys.FOCUS) focus: WeeklyFocus[] = [];
  @StorageLink(StoreKeys.MILESTONES) milestones: Milestone[] = [];
  @StorageLink(StoreKeys.PROFILE) profile: UserProfile = SeedData.profile();
  @State composerOpen: boolean = false;
  @State newTaskTitle: string = '';
  onOpenPlanning: () => void = () => {
  };
  onOpenProfile: () => void = () => {
  };

  private todayTasks(): Task[] {
    const today = DateUtil.todayKey();
    return this.tasks.filter((item: Task) => item.dueDate === today);
  }

  private remainingTaskCount(): number {
    let count = 0;
    const items = this.todayTasks();
    for (let i = 0; i < items.length; i++) {
      if (!items[i].done) {
        count++;
      }
    }
    return count;
  }

  private activeTopicCount(): number {
    let count = 0;
    for (let i = 0; i < this.topics.length; i++) {
      if (this.topics[i].status === TopicStatus.ACTIVE) {
        count++;
      }
    }
    return count;
  }

  private completedGoals(): number {
    let count = 0;
    for (let i = 0; i < this.goals.length; i++) {
      if (this.goals[i].done) {
        count++;
      }
    }
    return count;
  }

  private goalPercent(): number {
    if (this.goals.length === 0) {
      return 0;
    }
    return Math.round(this.completedGoals() / this.goals.length * 100);
  }

  private focusHours(): string {
    return `${Math.round(AppRepository.totalFocusMinutes() / 60 * 10) / 10}`;
  }

  private unreadCount(): number {
    let count = 0;
    for (let i = 0; i < this.literature.length; i++) {
      if (this.literature[i].progress < 100) {
        count++;
      }
    }
    return count;
  }

  private nextMilestone(): Milestone | undefined {
    for (let i = 0; i < this.milestones.length; i++) {
      if (this.milestones[i].status !== MilestoneStatus.COMPLETED) {
        return this.milestones[i];
      }
    }
    return undefined;
  }

  private todayLabel(): string {
    const now = new Date();
    return `${DateUtil.monthDay(now)} · ${DateUtil.weekday(now)}`;
  }

  private heroInitial(): string {
    if (this.profile.name.length === 0) {
      return '研';
    }
    return this.profile.name.charAt(0);
  }

  private displayName(): string {
    const name = this.profile.name.trim();
    return name.length > 0 ? name : '研究员';
  }

  private submitTask(): void {
    const value = this.newTaskTitle.trim();
    if (value.length === 0) {
      return;
    }
    AppRepository.addTask(value, FocusCategory.THINKING);
    this.newTaskTitle = '';
    this.composerOpen = false;
  }

  build() {
    Scroll() {
      Row() {
        Column({ space: 16 }) {
          // Brand header
          Row({ space: 12 }) {
            Column({ space: 3 }) {
              Text('次第')
                .fontSize(28)
                .fontWeight(FontWeight.Bold)
                .fontColor($r('app.color.text_primary'))
                .letterSpacing(1)
              Text('让研究，循序渐进')
                .fontSize(12)
                .fontColor($r('app.color.text_tertiary'))
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)

            Button({ type: ButtonType.Circle, stateEffect: true }) {
              Text(this.heroInitial())
                .fontSize(15)
                .fontWeight(FontWeight.Bold)
                .fontColor($r('app.color.primary'))
            }
            .width(40)
            .height(40)
            .backgroundColor($r('app.color.bg_primary_soft'))
            .onClick(() => {
              this.onOpenProfile();
            })
            .accessibilityText('我的')
          }
          .width('100%')
          .padding({ top: 8 })

          // Weekly focus hero
          Stack({ alignContent: Alignment.TopEnd }) {
            Row()
              .width(170)
              .height(170)
              .borderRadius(85)
              .backgroundColor('#12FFFFFF')
              .margin({ top: -62, right: -54 })
            Row()
              .width(92)
              .height(92)
              .borderRadius(46)
              .backgroundColor('#0EFFFFFF')
              .margin({ top: 48, right: 26 })

            Column({ space: 14 }) {
              Row() {
                Text(this.todayLabel())
                  .fontSize(11)
                  .fontColor('#D8E3FF')
                  .padding({ left: 9, right: 9, top: 5, bottom: 5 })
                  .backgroundColor('#1FFFFFFF')
                  .borderRadius(8)
                Blank()
                Row({ space: 3 }) {
                  Image($r('app.media.ic_goal'))
                    .width(12)
                    .height(12)
                    .fillColor('#FFFFFF')
                  Text('本周规划')
                    .fontSize(11)
                    .fontColor('#FFFFFF')
                }
                .padding({ left: 9, right: 9, top: 5, bottom: 5 })
                .backgroundColor('#1FFFFFFF')
                .borderRadius(8)
                .onClick(() => {
                  this.onOpenPlanning();
                })
              }
              .width('100%')

              Column({ space: 5 }) {
                Text(`${DateUtil.greeting()}，${this.displayName()}`)
                  .fontSize(24)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#FFFFFF')
                  .maxLines(1)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
                Text('把重要的事，按次第推进。')
                  .fontSize(12)
                  .fontColor('#DCE6FF')
              }
              .alignItems(HorizontalAlign.Start)
              .width('100%')

              Column({ space: 7 }) {
                Row() {
                  Text('本周目标')
                    .fontSize(11)
                    .fontColor('#DCE6FF')
                  Blank()
                  Text(`${this.completedGoals()} / ${this.goals.length}`)
                    .fontSize(11)
                    .fontWeight(FontWeight.Medium)
                    .fontColor('#FFFFFF')
                }
                .width('100%')

                Stack({ alignContent: Alignment.Start }) {
                  Row()
                    .width('100%')
                    .height(6)
                    .backgroundColor('#33FFFFFF')
                    .borderRadius(3)
                  Row()
                    .width(`${this.goalPercent()}%`)
                    .height(6)
                    .backgroundColor('#FFFFFF')
                    .borderRadius(3)
                }
                .width('100%')
                .height(6)
              }
              .width('100%')
            }
            .width('100%')
            .padding(20)
            .alignItems(HorizontalAlign.Start)
          }
          .width('100%')
          .borderRadius(AppTheme.RADIUS_XL)
          .linearGradient({
            angle: 135,
            colors: [[$r('app.color.hero_start'), 0], [$r('app.color.hero_end'), 1]]
          })
          .clip(true)
          .shadow({
            radius: 24,
            color: '#292454D6',
            offsetX: 0,
            offsetY: 12
          })

          // Metrics
          Row({ space: 12 }) {
            MetricCard({
              label: '在研课题',
              value: `${this.activeTopicCount()}`,
              icon: $r('app.media.ic_folder'),
              accent: AppTheme.PRIMARY,
              soft: AppTheme.PRIMARY_SOFT
            })
              .layoutWeight(1)
            MetricCard({
              label: '今日待办',
              value: `${this.remainingTaskCount()}`,
              icon: $r('app.media.ic_check'),
              accent: AppTheme.WARNING,
              soft: AppTheme.WARNING_SOFT
            })
              .layoutWeight(1)
          }
          .width('100%')

          Row({ space: 12 }) {
            MetricCard({
              label: '未读文献',
              value: `${this.unreadCount()}`,
              icon: $r('app.media.ic_literature'),
              accent: AppTheme.CHART_EXPERIMENT,
              soft: '#E8F5F9'
            })
              .layoutWeight(1)
            MetricCard({
              label: '本周专注',
              value: this.focusHours(),
              unit: '小时',
              icon: $r('app.media.ic_clock'),
              accent: AppTheme.CHART_READING,
              soft: '#EFEDFF'
            })
              .layoutWeight(1)
          }
          .width('100%')

          // Today's tasks
          SectionHeader({
            title: '今日任务',
            actionLabel: '查看规划',
            onAction: () => {
              this.onOpenPlanning();
            }
          })

          Column() {
            if (this.todayTasks().length === 0) {
              EmptyState({
                title: '今天还没有安排',
                subtitle: '先写下一件最重要的小事。',
                icon: $r('app.media.ic_check')
              })
            } else {
              ForEach(this.todayTasks(), (task: Task, index: number) => {
                Row({ space: 11 }) {
                  Stack({ alignContent: Alignment.Center }) {
                    Row()
                      .width(22)
                      .height(22)
                      .borderRadius(7)
                      .border({
                        width: 1.5,
                        color: task.done ? AppTheme.PRIMARY : $r('app.color.border')
                      })
                      .backgroundColor(task.done ? AppTheme.PRIMARY : Color.Transparent)
                    if (task.done) {
                      Image($r('app.media.ic_check'))
                        .width(13)
                        .height(13)
                        .fillColor('#FFFFFF')
                    }
                  }
                  .width(22)
                  .height(22)

                  Column({ space: 3 }) {
                    Text(task.title)
                      .fontSize(14)
                      .fontColor(task.done ? $r('app.color.text_tertiary') : $r('app.color.text_primary'))
                      .decoration({
                        type: task.done ? TextDecorationType.LineThrough : TextDecorationType.None,
                        color: $r('app.color.text_tertiary')
                      })
                      .maxLines(2)
                    Row({ space: 6 }) {
                      Text(ModelLabels.focus(task.category))
                        .fontSize(10)
                        .fontColor(ModelLabels.focusColor(task.category))
                      Text(`预计 ${task.estimatedMinutes} 分钟`)
                        .fontSize(10)
                        .fontColor($r('app.color.text_tertiary'))
                    }
                  }
                  .alignItems(HorizontalAlign.Start)
                  .layoutWeight(1)

                  Image($r('app.media.ic_chevron_right'))
                    .width(14)
                    .height(14)
                    .fillColor($r('app.color.text_tertiary'))
                    .opacity(task.done ? 0.4 : 0.8)
                }
                .width('100%')
                .padding({ top: 12, bottom: 12 })
                .onClick(() => {
                  AppRepository.toggleTask(task.id);
                })

                if (index < this.todayTasks().length - 1) {
                  Divider()
                    .color($r('app.color.divider'))
                    .strokeWidth(0.5)
                    .margin({ left: 33 })
                }
              }, (task: Task) => `${task.id}_${task.done}`)
            }

            if (this.composerOpen) {
              Row({ space: 8 }) {
                TextInput({ text: this.newTaskTitle, placeholder: '下一件要推进的事…' })
                  .layoutWeight(1)
                  .height(40)
                  .fontSize(13)
                  .fontColor($r('app.color.text_primary'))
                  .placeholderColor($r('app.color.text_tertiary'))
                  .backgroundColor($r('app.color.input_bg'))
                  .borderRadius(10)
                  .onChange((value: string) => {
                    this.newTaskTitle = value;
                  })
                  .onSubmit(() => {
                    this.submitTask();
                  })
                Button('添加')
                  .height(38)
                  .fontSize(12)
                  .fontColor($r('app.color.text_on_primary'))
                  .backgroundColor($r('app.color.primary'))
                  .borderRadius(10)
                  .onClick(() => {
                    this.submitTask();
                  })
              }
              .width('100%')
              .padding({ top: 8, bottom: 4 })
            } else {
              Row({ space: 6 }) {
                Text('＋')
                  .fontSize(16)
                  .fontColor($r('app.color.primary'))
                Text('添加今日任务')
                  .fontSize(12)
                  .fontColor($r('app.color.primary'))
              }
              .padding({ top: 10, bottom: 6 })
              .onClick(() => {
                this.composerOpen = true;
              })
            }
          }
          .width('100%')
          .padding({ left: 16, right: 16, top: 6, bottom: 8 })
          .backgroundColor($r('app.color.bg_elevated'))
          .borderRadius(AppTheme.RADIUS_LG)
          .border({ width: 1, color: $r('app.color.border') })

          // Weekly focus
          SectionHeader({
            title: '本周科研时间',
            actionLabel: '查看规划',
            onAction: () => {
              this.onOpenPlanning();
            }
          })
          FocusDonut({ slices: AppRepository.focusSlices() })

          Row({ space: 8 }) {
            Text('洞察')
              .fontSize(10)
              .fontWeight(FontWeight.Medium)
              .fontColor($r('app.color.primary'))
              .backgroundColor($r('app.color.bg_primary_soft'))
              .borderRadius(6)
              .padding({ left: 7, right: 7, top: 3, bottom: 3 })
            Text('写作占比 28%，下一段写作可以安排在精力最好的时段。')
              .fontSize(11)
              .fontColor($r('app.color.text_tertiary'))
              .layoutWeight(1)
              .lineHeight(17)
          }
          .width('100%')
          .padding({ left: 2, right: 2 })

          // Milestone teaser
          SectionHeader({
            title: '阶段里程碑',
            actionLabel: '全部',
            onAction: () => {
              this.onOpenPlanning();
            }
          })
          if (this.nextMilestone() !== undefined) {
            Row({ space: 12 }) {
              Column() {
                Image($r('app.media.ic_goal'))
                  .width(20)
                  .height(20)
                  .fillColor($r('app.color.primary'))
              }
              .width(42)
              .height(42)
              .borderRadius(13)
              .backgroundColor($r('app.color.bg_primary_soft'))
              .justifyContent(FlexAlign.Center)
              .alignItems(HorizontalAlign.Center)

              Column({ space: 4 }) {
                Text('下一里程碑')
                  .fontSize(10)
                  .fontColor($r('app.color.text_tertiary'))
                Text(this.nextMilestone()?.title ?? '')
                  .fontSize(15)
                  .fontWeight(FontWeight.Medium)
                  .fontColor($r('app.color.text_primary'))
                Text(this.nextMilestone()?.date ?? '')
                  .fontSize(10)
                  .fontColor($r('app.color.text_tertiary'))
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)

              Image($r('app.media.ic_chevron_right'))
                .width(16)
                .height(16)
                .fillColor($r('app.color.text_tertiary'))
            }
            .width('100%')
            .padding(16)
            .backgroundColor($r('app.color.bg_elevated'))
            .borderRadius(AppTheme.RADIUS_LG)
            .border({ width: 1, color: $r('app.color.border') })
            .onClick(() => {
              this.onOpenPlanning();
            })
          }

          Text('数据仅保存在本机 · 可随时导出')
            .fontSize(10)
            .fontColor($r('app.color.text_tertiary'))
            .margin({ top: 4, bottom: 8 })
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
