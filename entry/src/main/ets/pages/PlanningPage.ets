/**
 * 规划页：周目标、某日时间安排、阶段里程碑。
 * 用 7 日日期条替代拥挤的迷你月历，保证点击区域与可读性。
 */
import { AppTheme } from '../common/AppTheme';
import { DateUtil } from '../common/DateUtil';
import { AppRepository } from '../data/AppRepository';
import { FilterPill, MilestoneBadge, PageHeader, ProgressBar } from '../components/CommonComponents';
import {
  FocusCategory,
  Milestone,
  MilestoneStatus,
  ModelLabels,
  RepositoryState,
  ScheduleItem,
  WeeklyGoal
} from '../model/Models';
import { AppStorageV2 } from '@kit.ArkUI';

@CustomDialog
struct AddGoalDialog {
  controller?: CustomDialogController;
  onCreate: (title: string) => void = () => {
  };
  @State title: string = '';

  build() {
    Column({ space: 16 }) {
      Row() {
        Text('添加本周目标')
          .fontSize(19)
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

      TextInput({ text: this.title, placeholder: '一个具体、可完成的目标' })
        .height(46)
        .fontSize(14)
        .fontColor($r('app.color.text_primary'))
        .placeholderColor($r('app.color.text_tertiary'))
        .backgroundColor($r('app.color.input_bg'))
        .borderRadius(12)
        .onChange((value: string) => {
          this.title = value;
        })

      Button('添加目标')
        .width('100%')
        .height(46)
        .fontSize(14)
        .fontColor($r('app.color.text_on_primary'))
        .backgroundColor($r('app.color.primary'))
        .borderRadius(13)
        .enabled(this.title.trim().length > 0)
        .opacity(this.title.trim().length > 0 ? 1 : 0.5)
        .onClick(() => {
          this.onCreate(this.title.trim());
          this.controller?.close();
        })
    }
    .width(340)
    .padding(22)
    .backgroundColor($r('app.color.bg_elevated'))
    .borderRadius(24)
  }
}

@CustomDialog
struct AddScheduleDialog {
  controller?: CustomDialogController;
  onCreate: (title: string, start: string, end: string, category: FocusCategory) => void = () => {
  };
  @State title: string = '';
  @State startTime: string = '09:00';
  @State endTime: string = '10:00';
  @State category: FocusCategory = FocusCategory.READING;

  private timeToDate(value: string): Date {
    const parts = value.split(':');
    const date = new Date();
    if (parts.length === 2) {
      date.setHours(Number(parts[0]), Number(parts[1]), 0, 0);
    }
    return date;
  }

  private formatTime(hour: number, minute: number): string {
    const hourText = hour < 10 ? `0${hour}` : `${hour}`;
    const minuteText = minute < 10 ? `0${minute}` : `${minute}`;
    return `${hourText}:${minuteText}`;
  }

  private selectTime(isStart: boolean): void {
    this.getUIContext().showTimePickerDialog({
      selected: this.timeToDate(isStart ? this.startTime : this.endTime),
      useMilitaryTime: true,
      onAccept: (value: TimePickerResult) => {
        const time = this.formatTime(value.hour, value.minute);
        if (isStart) {
          this.startTime = time;
        } else {
          this.endTime = time;
        }
      }
    });
  }

  private validRange(): boolean {
    return DateUtil.toMinutes(this.endTime) > DateUtil.toMinutes(this.startTime);
  }

  build() {
    Column({ space: 15 }) {
      Row() {
        Text('添加时间安排')
          .fontSize(19)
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

      TextInput({ text: this.title, placeholder: '安排内容，例如：论文写作' })
        .height(46)
        .fontSize(14)
        .fontColor($r('app.color.text_primary'))
        .placeholderColor($r('app.color.text_tertiary'))
        .backgroundColor($r('app.color.input_bg'))
        .borderRadius(12)
        .onChange((value: string) => {
          this.title = value;
        })

      Row({ space: 10 }) {
        Column({ space: 6 }) {
          Text('开始')
            .fontSize(11)
            .fontColor($r('app.color.text_secondary'))
          Row() {
            Text(this.startTime)
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .fontColor($r('app.color.text_primary'))
              .layoutWeight(1)
            Image($r('app.media.ic_clock'))
              .width(16)
              .height(16)
              .fillColor($r('app.color.text_tertiary'))
          }
            .height(44)
            .padding({ left: 12, right: 10 })
            .backgroundColor($r('app.color.input_bg'))
            .borderRadius(11)
            .onClick(() => {
              this.selectTime(true);
            })
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start)
        Column({ space: 6 }) {
          Text('结束')
            .fontSize(11)
            .fontColor($r('app.color.text_secondary'))
          Row() {
            Text(this.endTime)
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .fontColor($r('app.color.text_primary'))
              .layoutWeight(1)
            Image($r('app.media.ic_clock'))
              .width(16)
              .height(16)
              .fillColor($r('app.color.text_tertiary'))
          }
            .height(44)
            .padding({ left: 12, right: 10 })
            .backgroundColor($r('app.color.input_bg'))
            .borderRadius(11)
            .onClick(() => {
              this.selectTime(false);
            })
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start)
      }
      .width('100%')

      if (!this.validRange()) {
        Text('结束时间需要晚于开始时间')
          .fontSize(10)
          .fontColor(AppTheme.DANGER)
          .width('100%')
      }

      Column({ space: 8 }) {
        Text('类型')
          .fontSize(11)
          .fontColor($r('app.color.text_secondary'))
        Row({ space: 6 }) {
          FilterPill({
            label: '阅读',
            selected: this.category === FocusCategory.READING,
            onSelect: () => {
              this.category = FocusCategory.READING;
            }
          })
          FilterPill({
            label: '写作',
            selected: this.category === FocusCategory.WRITING,
            onSelect: () => {
              this.category = FocusCategory.WRITING;
            }
          })
          FilterPill({
            label: '实验',
            selected: this.category === FocusCategory.EXPERIMENT,
            onSelect: () => {
              this.category = FocusCategory.EXPERIMENT;
            }
          })
          FilterPill({
            label: '思考',
            selected: this.category === FocusCategory.THINKING,
            onSelect: () => {
              this.category = FocusCategory.THINKING;
            }
          })
        }
      }
      .width('100%')
      .alignItems(HorizontalAlign.Start)

      Button('加入日程')
        .width('100%')
        .height(46)
        .fontSize(14)
        .fontColor($r('app.color.text_on_primary'))
        .backgroundColor($r('app.color.primary'))
        .borderRadius(13)
        .enabled(this.title.trim().length > 0 && this.validRange())
        .opacity(this.title.trim().length > 0 && this.validRange() ? 1 : 0.5)
        .onClick(() => {
          this.onCreate(this.title.trim(), this.startTime, this.endTime, this.category);
          this.controller?.close();
        })
    }
    .width(340)
    .padding(22)
    .backgroundColor($r('app.color.bg_elevated'))
    .borderRadius(24)
  }
}

@CustomDialog
struct AddMilestoneDialog {
  controller?: CustomDialogController;
  onCreate: (title: string, date: string, status: MilestoneStatus) => void = () => {
  };
  @State title: string = '';
  @State date: string = DateUtil.todayKey();
  @State status: MilestoneStatus = MilestoneStatus.NOT_STARTED;

  private validDate(): boolean {
    const parts = this.date.split('-');
    if (parts.length !== 3) {
      return false;
    }
    const year = Number(parts[0]);
    const month = Number(parts[1]);
    const day = Number(parts[2]);
    return year >= 2000 && year <= 2100 && month >= 1 && month <= 12 && day >= 1 && day <= 31;
  }

  build() {
    Column({ space: 15 }) {
      Row() {
        Text('添加阶段里程碑')
          .fontSize(19)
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

      TextInput({ text: this.title, placeholder: '例如：开题答辩、实验完成、论文初稿' })
        .height(46)
        .fontSize(14)
        .fontColor($r('app.color.text_primary'))
        .placeholderColor($r('app.color.text_tertiary'))
        .backgroundColor($r('app.color.input_bg'))
        .borderRadius(12)
        .onChange((value: string) => {
          this.title = value;
        })

      TextInput({ text: this.date, placeholder: '日期，例如 2026-12-31' })
        .height(46)
        .fontSize(14)
        .fontColor($r('app.color.text_primary'))
        .placeholderColor($r('app.color.text_tertiary'))
        .backgroundColor($r('app.color.input_bg'))
        .borderRadius(12)
        .onChange((value: string) => {
          this.date = value;
        })

      Row({ space: 6 }) {
        FilterPill({
          label: '未开始',
          selected: this.status === MilestoneStatus.NOT_STARTED,
          onSelect: () => {
            this.status = MilestoneStatus.NOT_STARTED;
          }
        })
        FilterPill({
          label: '进行中',
          selected: this.status === MilestoneStatus.IN_PROGRESS,
          onSelect: () => {
            this.status = MilestoneStatus.IN_PROGRESS;
          }
        })
        FilterPill({
          label: '已完成',
          selected: this.status === MilestoneStatus.COMPLETED,
          onSelect: () => {
            this.status = MilestoneStatus.COMPLETED;
          }
        })
      }
      .width('100%')

      Button('添加里程碑')
        .width('100%')
        .height(46)
        .fontSize(14)
        .fontColor($r('app.color.text_on_primary'))
        .backgroundColor($r('app.color.primary'))
        .borderRadius(13)
        .enabled(this.title.trim().length > 0 && this.validDate())
        .opacity(this.title.trim().length > 0 && this.validDate() ? 1 : 0.5)
        .onClick(() => {
          this.onCreate(this.title.trim(), this.date, this.status);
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
export struct PlanningPage {  @Param navStack: NavPathStack = new NavPathStack();
  @Local state: RepositoryState = AppStorageV2.connect(RepositoryState, () => new RepositoryState())!;
  @Local selectedDate: string = DateUtil.todayKey();
  private goalDialog: CustomDialogController = new CustomDialogController({
    builder: AddGoalDialog({
      onCreate: (title: string) => {
        AppRepository.addGoal(title);
      }
    }),
    autoCancel: true,
    customStyle: true,
    alignment: DialogAlignment.Bottom,
    offset: { dx: 0, dy: -18 }
  });
  private scheduleDialog: CustomDialogController = new CustomDialogController({
    builder: AddScheduleDialog({
      onCreate: (title: string, start: string, end: string, category: FocusCategory) => {
        AppRepository.addSchedule(title, start, end, category, this.selectedDate);
      }
    }),
    autoCancel: true,
    customStyle: true,
    alignment: DialogAlignment.Bottom,
    offset: { dx: 0, dy: -18 }
  });
  private milestoneDialog: CustomDialogController = new CustomDialogController({
    builder: AddMilestoneDialog({
      onCreate: (title: string, date: string, status: MilestoneStatus) => {
        AppRepository.addMilestone(title, date, status);
      }
    }),
    autoCancel: true,
    customStyle: true,
    alignment: DialogAlignment.Bottom,
    offset: { dx: 0, dy: -18 }
  });

  private confirmDeleteSchedule(item: ScheduleItem): void {
    this.getUIContext().showAlertDialog({
      title: '删除日程？',
      message: `确定删除“${item.title}”吗？删除后无法恢复。`,
      primaryButton: {
        value: '取消',
        action: () => {
        }
      },
      secondaryButton: {
        value: '删除',
        fontColor: AppTheme.DANGER,
        action: () => {
          AppRepository.deleteSchedule(item.id);
        }
      }
    });
  }

  private confirmDeleteGoal(item: WeeklyGoal): void {
    this.getUIContext().showAlertDialog({
      title: '删除周目标？',
      message: `确定删除“${item.title}”吗？删除后无法恢复。`,
      primaryButton: {
        value: '取消',
        action: () => {
        }
      },
      secondaryButton: {
        value: '删除',
        fontColor: AppTheme.DANGER,
        action: () => {
          AppRepository.deleteGoal(item.id);
        }
      }
    });
  }

  private confirmDeleteMilestone(item: Milestone): void {
    this.getUIContext().showAlertDialog({
      title: '删除里程碑？',
      message: `确定删除“${item.title}”吗？删除后无法恢复。`,
      primaryButton: {
        value: '取消',
        action: () => {
        }
      },
      secondaryButton: {
        value: '删除',
        fontColor: AppTheme.DANGER,
        action: () => {
          AppRepository.deleteMilestone(item.id);
        }
      }
    });
  }

  private completedGoals(): number {
    let count = 0;
    for (let i = 0; i < this.state.goals.length; i++) {
      if (this.state.goals[i].done) {
        count++;
      }
    }
    return count;
  }

  private goalPercent(): number {
    if (this.state.goals.length === 0) {
      return 0;
    }
    return Math.round(this.completedGoals() / this.state.goals.length * 100);
  }

  private weekRange(): string {
    const days = DateUtil.currentWeek();
    return `${DateUtil.monthDayNumeric(days[0])} — ${DateUtil.monthDayNumeric(days[days.length - 1])}`;
  }

  private selectedDayTitle(): string {
    if (this.selectedDate === DateUtil.todayKey()) {
      return '今日安排';
    }
    const date = DateUtil.parseDate(this.selectedDate);
    return `${DateUtil.monthDay(date)} · ${DateUtil.weekday(date)}`;
  }

  private schedulesForSelected(): ScheduleItem[] {
    const items = this.state.schedules.filter((item: ScheduleItem) => item.date === this.selectedDate);
    items.sort((a: ScheduleItem, b: ScheduleItem) =>
      DateUtil.toMinutes(a.startTime) - DateUtil.toMinutes(b.startTime));
    return items;
  }

  private isCurrent(item: ScheduleItem): boolean {
    if (item.date !== DateUtil.todayKey()) {
      return false;
    }
    const now = DateUtil.nowMinutes();
    return now >= DateUtil.toMinutes(item.startTime) && now <= DateUtil.toMinutes(item.endTime);
  }

  private statusText(item: ScheduleItem): string {
    if (item.done) {
      return '已完成';
    }
    if (this.isCurrent(item)) {
      return '进行中';
    }
    if (item.date === DateUtil.todayKey() && DateUtil.nowMinutes() > DateUtil.toMinutes(item.endTime)) {
      return '已结束';
    }
    return '待开始';
  }

  private statusColor(item: ScheduleItem): string {
    if (item.done) {
      return AppTheme.SUCCESS;
    }
    if (this.isCurrent(item)) {
      return AppTheme.PRIMARY;
    }
    return AppTheme.NEUTRAL;
  }

  @Builder
  DayCell(date: Date) {
    Column({ space: 6 }) {
      Text(DateUtil.weekdayShort(date))
        .fontSize(10)
        .fontColor(this.selectedDate === DateUtil.dateKey(date) ? '#DCE6FF' : $r('app.color.text_tertiary'))
      Text(`${date.getDate()}`)
        .fontSize(17)
        .fontWeight(FontWeight.Bold)
        .fontColor(this.selectedDate === DateUtil.dateKey(date) ? '#FFFFFF' : $r('app.color.text_primary'))
      Row()
        .width(4)
        .height(4)
        .borderRadius(2)
        .backgroundColor(DateUtil.dateKey(date) === DateUtil.todayKey() ?
          (this.selectedDate === DateUtil.dateKey(date) ? '#FFFFFF' : $r('app.color.primary')) :
          Color.Transparent)
    }
    .width(40)
    .height(64)
    .justifyContent(FlexAlign.Center)
    .borderRadius(14)
    .backgroundColor(this.selectedDate === DateUtil.dateKey(date) ? $r('app.color.primary') : Color.Transparent)
    .onClick(() => {
      this.selectedDate = DateUtil.dateKey(date);
    })
  }

  @Builder
  ScheduleRow(item: ScheduleItem, isLast: boolean) {
    Row({ space: 0 }) {
      Column({ space: 2 }) {
        Text(item.startTime)
          .fontSize(11)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.text_primary'))
        Text(item.endTime)
          .fontSize(9)
          .fontColor($r('app.color.text_tertiary'))
      }
      .width(48)
      .alignItems(HorizontalAlign.Start)
      .padding({ top: 2 })

      Column() {
        Row()
          .width(9)
          .height(9)
          .borderRadius(5)
          .backgroundColor(this.isCurrent(item) ? AppTheme.PRIMARY : ModelLabels.focusColor(item.category))
        if (!isLast) {
          Divider()
            .vertical(true)
            .height(50)
            .strokeWidth(2)
            .color($r('app.color.divider'))
        }
      }
      .width(18)
      .alignItems(HorizontalAlign.Center)

      Row({ space: 10 }) {
        Row()
          .width(3)
          .height(32)
          .borderRadius(2)
          .backgroundColor(ModelLabels.focusColor(item.category))

        Column({ space: 4 }) {
          Text(item.title)
            .fontSize(14)
            .fontWeight(FontWeight.Medium)
            .fontColor(item.done ? $r('app.color.text_tertiary') : $r('app.color.text_primary'))
            .decoration({
              type: item.done ? TextDecorationType.LineThrough : TextDecorationType.None,
              color: $r('app.color.text_tertiary')
            })
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
          Row({ space: 6 }) {
            Text(ModelLabels.focus(item.category))
              .fontSize(9)
              .fontColor(ModelLabels.focusColor(item.category))
            Text(this.statusText(item))
              .fontSize(9)
              .fontColor(this.statusColor(item))
          }
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)
        .onClick(() => {
          AppRepository.toggleSchedule(item.id);
        })

        Image($r('app.media.ic_check'))
          .width(14)
          .height(14)
          .fillColor(item.done ? AppTheme.SUCCESS : $r('app.color.text_tertiary'))
          .opacity(item.done ? 1 : 0.35)
          .padding(5)
          .onClick(() => {
            AppRepository.toggleSchedule(item.id);
          })

        Image($r('app.media.ic_trash'))
          .width(24)
          .height(24)
          .fillColor($r('app.color.text_tertiary'))
          .padding(5)
          .onClick(() => {
            this.confirmDeleteSchedule(item);
          })
      }
      .layoutWeight(1)
      .padding({ left: 12, right: 12, top: 10, bottom: 10 })
      .backgroundColor($r('app.color.bg_elevated'))
      .borderRadius(13)
      .border({ width: 1, color: $r('app.color.border') })
      .margin({ bottom: isLast ? 0 : 10 })
    }
    .width('100%')
    .alignItems(VerticalAlign.Top)
  }

  @Builder
  GoalRow(item: WeeklyGoal, isLast: boolean) {
    Column() {
      Row({ space: 10 }) {
        Stack({ alignContent: Alignment.Center }) {
          Row()
            .width(20)
            .height(20)
            .borderRadius(6)
            .border({
              width: 1.5,
              color: item.done ? AppTheme.PRIMARY : $r('app.color.border')
            })
            .backgroundColor(item.done ? AppTheme.PRIMARY : Color.Transparent)
          if (item.done) {
            Image($r('app.media.ic_check'))
              .width(12)
              .height(12)
              .fillColor('#FFFFFF')
          }
        }
        .width(20)
        .height(20)
        .onClick(() => {
          AppRepository.toggleGoal(item.id);
        })

        Text(item.title)
          .fontSize(13)
          .fontColor(item.done ? $r('app.color.text_tertiary') : $r('app.color.text_primary'))
          .decoration({
            type: item.done ? TextDecorationType.LineThrough : TextDecorationType.None,
            color: $r('app.color.text_tertiary')
          })
          .layoutWeight(1)
          .onClick(() => {
            AppRepository.toggleGoal(item.id);
          })

        Image($r('app.media.ic_trash'))
          .width(24)
          .height(24)
          .fillColor($r('app.color.text_tertiary'))
          .padding(5)
          .onClick(() => {
            this.confirmDeleteGoal(item);
          })
      }
      .width('100%')
      .padding({ top: 10, bottom: 10 })

      if (!isLast) {
        Divider()
          .color($r('app.color.divider'))
          .strokeWidth(0.5)
          .margin({ left: 30 })
      }
    }
    .width('100%')
  }

  @Builder
  MilestoneRow(item: Milestone, isLast: boolean) {
    Row({ space: 10 }) {
      Column() {
        Stack({ alignContent: Alignment.Center }) {
          Row()
            .width(22)
            .height(22)
            .borderRadius(11)
            .backgroundColor(item.status === MilestoneStatus.COMPLETED ? AppTheme.SUCCESS :
              item.status === MilestoneStatus.IN_PROGRESS ? AppTheme.PRIMARY : AppTheme.SURFACE_ALT)
            .border({
              width: item.status === MilestoneStatus.NOT_STARTED ? 1.5 : 0,
              color: $r('app.color.border')
            })
          if (item.status === MilestoneStatus.COMPLETED) {
            Image($r('app.media.ic_check'))
              .width(12)
              .height(12)
              .fillColor('#FFFFFF')
          } else if (item.status === MilestoneStatus.IN_PROGRESS) {
            Row()
              .width(7)
              .height(7)
              .borderRadius(4)
              .backgroundColor('#FFFFFF')
          }
        }
        .width(22)
        .height(22)

        if (!isLast) {
          Divider()
            .vertical(true)
            .height(38)
            .strokeWidth(1.5)
            .color(item.status === MilestoneStatus.COMPLETED ? AppTheme.SUCCESS : $r('app.color.divider'))
        }
      }
      .width(22)
      .alignItems(HorizontalAlign.Center)

      Column({ space: 4 }) {
        Row({ space: 8 }) {
          Text(item.title)
            .fontSize(14)
            .fontWeight(FontWeight.Medium)
            .fontColor($r('app.color.text_primary'))
            .layoutWeight(1)
          Row() {
            MilestoneBadge({ status: item.status })
          }
          .onClick(() => {
            AppRepository.cycleMilestoneStatus(item.id);
          })
          Image($r('app.media.ic_trash'))
            .width(24)
            .height(24)
            .fillColor($r('app.color.text_tertiary'))
            .padding(5)
            .onClick(() => {
              this.confirmDeleteMilestone(item);
            })
        }
        .width('100%')
        Text(item.date)
          .fontSize(10)
          .fontColor($r('app.color.text_tertiary'))
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
      .padding({ top: 1, bottom: 18 })
    }
    .width('100%')
    .alignItems(VerticalAlign.Top)
  }

  build() {
    NavDestination() {
      Scroll() {
        Row() {
          Column({ space: 15 }) {
            PageHeader({
              title: '规划',
              subtitle: '把目标放进时间，把时间留给重要的事',
              showBack: true,
              actionLabel: '目标',
              actionIcon: $r('app.media.ic_goal'),
              onBack: () => {
                this.navStack.pop();
              },
              onAction: () => {
                this.goalDialog.open();
              }
            })

            // Week strip
            Column({ space: 10 }) {
              Row() {
                Text('本周')
                  .fontSize(12)
                  .fontWeight(FontWeight.Medium)
                  .fontColor($r('app.color.text_primary'))
                Text(this.weekRange())
                  .fontSize(11)
                  .fontColor($r('app.color.text_tertiary'))
                  .margin({ left: 8 })
                Blank()
                Text('今天')
                  .fontSize(10)
                  .fontColor($r('app.color.primary'))
                  .onClick(() => {
                    this.selectedDate = DateUtil.todayKey();
                  })
              }
              .width('100%')

              Row() {
                ForEach(DateUtil.currentWeek(), (date: Date) => {
                  this.DayCell(date)
                }, (date: Date) => DateUtil.dateKey(date))
              }
              .width('100%')
              .justifyContent(FlexAlign.SpaceBetween)
            }
            .width('100%')
            .padding(14)
            .backgroundColor($r('app.color.bg_elevated'))
            .borderRadius(AppTheme.RADIUS_LG)
            .border({ width: 1, color: $r('app.color.border') })

            // Weekly goals
            Column({ space: 10 }) {
              Row({ space: 8 }) {
                Text('本周科研目标')
                  .fontSize(16)
                  .fontWeight(FontWeight.Bold)
                  .fontColor($r('app.color.text_primary'))
                  .layoutWeight(1)
                Text(`${this.completedGoals()}/${this.state.goals.length}`)
                  .fontSize(11)
                  .fontWeight(FontWeight.Medium)
                  .fontColor($r('app.color.primary'))
                Text('＋')
                  .fontSize(18)
                  .fontColor($r('app.color.primary'))
                  .onClick(() => {
                    this.goalDialog.open();
                  })
              }
              .width('100%')

              ProgressBar({
                value: this.goalPercent(),
                barHeight: 5
              })

              Column() {
                ForEach(this.state.goals, (item: WeeklyGoal, index: number) => {
                  this.GoalRow(item, index === this.state.goals.length - 1)
                }, (item: WeeklyGoal) => `${item.id}_${item.done}`)
                if (this.state.goals.length === 0) {
                  Text('还没有本周目标，先添加一个。')
                    .fontSize(12)
                    .fontColor($r('app.color.text_tertiary'))
                    .padding({ top: 12, bottom: 6 })
                }
                Row({ space: 5 }) {
                  Text('＋')
                    .fontSize(14)
                    .fontColor($r('app.color.primary'))
                  Text('添加目标')
                    .fontSize(11)
                    .fontColor($r('app.color.primary'))
                }
                .padding({ top: 9, bottom: 2 })
                .onClick(() => {
                  this.goalDialog.open();
                })
              }
              .width('100%')
            }
            .width('100%')
            .padding(16)
            .backgroundColor($r('app.color.bg_elevated'))
            .borderRadius(AppTheme.RADIUS_LG)
            .border({ width: 1, color: $r('app.color.border') })

            // Schedule
            Row() {
              Text(this.selectedDayTitle())
                .fontSize(16)
                .fontWeight(FontWeight.Bold)
                .fontColor($r('app.color.text_primary'))
                .layoutWeight(1)
              Row({ space: 4 }) {
                Text('＋')
                  .fontSize(14)
                  .fontColor($r('app.color.primary'))
                Text('添加安排')
                  .fontSize(11)
                  .fontColor($r('app.color.primary'))
              }
              .onClick(() => {
                this.scheduleDialog.open();
              })
            }
            .width('100%')
            .padding({ top: 2 })

            if (this.schedulesForSelected().length === 0) {
              Column({ space: 8 }) {
                Image($r('app.media.ic_calendar'))
                  .width(26)
                  .height(26)
                  .fillColor($r('app.color.text_tertiary'))
                Text('这一天还没有安排')
                  .fontSize(13)
                  .fontColor($r('app.color.text_secondary'))
                Text('给重要的事留一段时间。')
                  .fontSize(10)
                  .fontColor($r('app.color.text_tertiary'))
              }
              .width('100%')
              .padding({ top: 28, bottom: 28 })
              .backgroundColor($r('app.color.bg_elevated'))
              .borderRadius(AppTheme.RADIUS_LG)
              .border({ width: 1, color: $r('app.color.border') })
              .alignItems(HorizontalAlign.Center)
            } else {
              Column() {
                ForEach(this.schedulesForSelected(), (item: ScheduleItem, index: number) => {
                  this.ScheduleRow(item, index === this.schedulesForSelected().length - 1)
                }, (item: ScheduleItem) => `${item.id}_${item.done}`)
              }
              .width('100%')
            }

            // Milestones
            Row() {
              Text('阶段里程碑')
                .fontSize(16)
                .fontWeight(FontWeight.Bold)
                .fontColor($r('app.color.text_primary'))
                .layoutWeight(1)
              Text('按时间推进 · 点状态切换')
                .fontSize(10)
                .fontColor($r('app.color.text_tertiary'))
              Text('＋ 添加')
                .fontSize(11)
                .fontColor($r('app.color.primary'))
                .margin({ left: 12 })
                .onClick(() => {
                  this.milestoneDialog.open();
                })
            }
            .width('100%')
            .padding({ top: 2 })

            Column() {
              ForEach(this.state.milestones, (item: Milestone, index: number) => {
                this.MilestoneRow(item, index === this.state.milestones.length - 1)
              }, (item: Milestone) => `${item.id}_${item.status}`)
            }
            .width('100%')
            .padding({ left: 16, right: 16, top: 14, bottom: 2 })
            .backgroundColor($r('app.color.bg_elevated'))
            .borderRadius(AppTheme.RADIUS_LG)
            .border({ width: 1, color: $r('app.color.border') })

            Text('目标负责方向，日程负责今天，里程碑负责节奏。')
              .fontSize(10)
              .fontColor($r('app.color.text_tertiary'))
              .width('100%')
              .textAlign(TextAlign.Center)
              .padding({ top: 3, bottom: 16 })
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
