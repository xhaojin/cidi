/**
 * 跨页面复用的基础组件。所有组件只接收数据与回调，不直接读写仓库。
 */
import { AppTheme } from '../common/AppTheme';
import { MilestoneStatus, ModelLabels, TopicStatus } from '../model/Models';

@Component
export struct PageHeader {
  @Prop title: string = '';
  @Prop subtitle: string = '';
  @Prop showBack: boolean = false;
  @Prop actionLabel: string = '';
  @Prop actionIcon: Resource = $r('app.media.ic_plus');
  onBack: () => void = () => {
  };
  onAction: () => void = () => {
  };

  build() {
    Row({ space: 8 }) {
      if (this.showBack) {
        Button({ type: ButtonType.Circle, stateEffect: true }) {
          Image($r('app.media.ic_back'))
            .width(20)
            .height(20)
            .fillColor($r('app.color.text_primary'))
        }
        .width(40)
        .height(40)
        .backgroundColor($r('app.color.bg_elevated'))
        .margin({ right: 4 })
        .onClick(() => {
          this.onBack();
        })
        .accessibilityText('返回')
      }

      Column({ space: 4 }) {
        Text(this.title)
          .fontSize(this.showBack ? 22 : 28)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
        if (this.subtitle.length > 0) {
          Text(this.subtitle)
            .fontSize(12)
            .fontColor($r('app.color.text_tertiary'))
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
        }
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      if (this.actionLabel.length > 0) {
        Button({ type: ButtonType.Normal, stateEffect: true }) {
          Row({ space: 4 }) {
            Image(this.actionIcon)
              .width(15)
              .height(15)
              .fillColor($r('app.color.text_on_primary'))
            Text(this.actionLabel)
              .fontSize(13)
              .fontWeight(FontWeight.Medium)
              .fontColor($r('app.color.text_on_primary'))
          }
          .padding({ left: 12, right: 14 })
        }
        .height(38)
        .backgroundColor($r('app.color.primary'))
        .borderRadius(19)
        .onClick(() => {
          this.onAction();
        })
      }
    }
    .width('100%')
    .padding({ top: 8, bottom: 14 })
  }
}

@Component
export struct SectionHeader {
  @Prop title: string = '';
  @Prop actionLabel: string = '';
  onAction: () => void = () => {
  };

  build() {
    Row() {
      Text(this.title)
        .fontSize(AppTheme.FONT_HEADING)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .layoutWeight(1)
      if (this.actionLabel.length > 0) {
        Row({ space: 2 }) {
          Text(this.actionLabel)
            .fontSize(12)
            .fontColor($r('app.color.text_tertiary'))
          Image($r('app.media.ic_chevron_right'))
            .width(14)
            .height(14)
            .fillColor($r('app.color.text_tertiary'))
        }
        .padding({ top: 6, bottom: 6, left: 8 })
        .onClick(() => {
          this.onAction();
        })
      }
    }
    .width('100%')
    .margin({ top: 4, bottom: 12 })
  }
}

@Component
export struct TagChip {
  @Prop text: string = '';
  @Prop tone: string = AppTheme.PRIMARY;
  @Prop bgColor: string = AppTheme.PRIMARY_SOFT;
  @Prop compact: boolean = false;

  build() {
    Text(this.text)
      .fontSize(this.compact ? 10 : 11)
      .fontWeight(FontWeight.Medium)
      .fontColor(this.tone)
      .backgroundColor(this.bgColor)
      .borderRadius(7)
      .padding({
        left: this.compact ? 7 : 9,
        right: this.compact ? 7 : 9,
        top: this.compact ? 3 : 5,
        bottom: this.compact ? 3 : 5
      })
      .maxLines(1)
  }
}

@Component
export struct StatusBadge {
  @Prop status: TopicStatus = TopicStatus.ACTIVE;

  private tone(): string {
    if (this.status === TopicStatus.COMPLETED) {
      return AppTheme.SUCCESS;
    }
    if (this.status === TopicStatus.PAUSED) {
      return AppTheme.NEUTRAL;
    }
    return AppTheme.PRIMARY;
  }

  private soft(): string {
    if (this.status === TopicStatus.COMPLETED) {
      return AppTheme.SUCCESS_SOFT;
    }
    if (this.status === TopicStatus.PAUSED) {
      return AppTheme.NEUTRAL_SOFT;
    }
    return AppTheme.PRIMARY_SOFT;
  }

  build() {
    Text(ModelLabels.topicStatus(this.status))
      .fontSize(11)
      .fontWeight(FontWeight.Medium)
      .fontColor(this.tone())
      .backgroundColor(this.soft())
      .borderRadius(8)
      .padding({ left: 9, right: 9, top: 5, bottom: 5 })
  }
}

@Component
export struct MilestoneBadge {
  @Prop status: MilestoneStatus = MilestoneStatus.NOT_STARTED;

  private tone(): string {
    if (this.status === MilestoneStatus.COMPLETED) {
      return AppTheme.SUCCESS;
    }
    if (this.status === MilestoneStatus.IN_PROGRESS) {
      return AppTheme.PRIMARY;
    }
    return AppTheme.NEUTRAL;
  }

  private soft(): string {
    if (this.status === MilestoneStatus.COMPLETED) {
      return AppTheme.SUCCESS_SOFT;
    }
    if (this.status === MilestoneStatus.IN_PROGRESS) {
      return AppTheme.PRIMARY_SOFT;
    }
    return AppTheme.NEUTRAL_SOFT;
  }

  build() {
    Text(ModelLabels.milestoneStatus(this.status))
      .fontSize(11)
      .fontWeight(FontWeight.Medium)
      .fontColor(this.tone())
      .backgroundColor(this.soft())
      .borderRadius(8)
      .padding({ left: 9, right: 9, top: 5, bottom: 5 })
  }
}

@Component
export struct ProgressBar {
  @Prop value: number = 0;
  @Prop barColor: string = AppTheme.PRIMARY;
  @Prop trackColor: string = AppTheme.SURFACE_ALT;
  @Prop barHeight: number = 6;

  private widthValue(): string {
    const clamped = Math.max(0, Math.min(100, this.value));
    return `${clamped}%`;
  }

  build() {
    Stack({ alignContent: Alignment.Start }) {
      Row()
        .width('100%')
        .height(this.barHeight)
        .backgroundColor(this.trackColor)
        .borderRadius(this.barHeight / 2)
      Row()
        .width(this.widthValue())
        .height(this.barHeight)
        .backgroundColor(this.barColor)
        .borderRadius(this.barHeight / 2)
    }
    .width('100%')
    .height(this.barHeight)
  }
}

@Component
export struct EmptyState {
  @Prop title: string = '暂无内容';
  @Prop subtitle: string = '从一个小的行动开始。';
  @Prop icon: Resource = $r('app.media.ic_folder');

  build() {
    Column({ space: 10 }) {
      Column() {
        Image(this.icon)
          .width(28)
          .height(28)
          .fillColor($r('app.color.primary'))
      }
      .width(56)
      .height(56)
      .borderRadius(18)
      .backgroundColor($r('app.color.bg_primary_soft'))
      .justifyContent(FlexAlign.Center)
      .alignItems(HorizontalAlign.Center)

      Text(this.title)
        .fontSize(15)
        .fontWeight(FontWeight.Medium)
        .fontColor($r('app.color.text_primary'))
        .textAlign(TextAlign.Center)
      Text(this.subtitle)
        .fontSize(12)
        .fontColor($r('app.color.text_tertiary'))
        .textAlign(TextAlign.Center)
        .lineHeight(19)
    }
    .width('100%')
    .padding({ top: 32, bottom: 32, left: 20, right: 20 })
    .alignItems(HorizontalAlign.Center)
  }
}

@Component
export struct FilterPill {
  @Prop label: string = '';
  @Prop selected: boolean = false;
  onSelect: () => void = () => {
  };

  build() {
    Text(this.label)
      .fontSize(12)
      .fontWeight(this.selected ? FontWeight.Medium : FontWeight.Regular)
      .fontColor(this.selected ? $r('app.color.text_on_primary') : $r('app.color.text_secondary'))
      .backgroundColor(this.selected ? $r('app.color.primary') : $r('app.color.bg_elevated'))
      .border({
        width: this.selected ? 0 : 1,
        color: $r('app.color.border')
      })
      .borderRadius(16)
      .padding({ left: 11, right: 11, top: 8, bottom: 8 })
      .onClick(() => {
        this.onSelect();
      })
  }
}

@Component
export struct SearchField {
  @Prop placeholder: string = '搜索';
  @Prop keyword: string = '';
  onChanged: (value: string) => void = () => {
  };

  build() {
    Row({ space: 8 }) {
      Image($r('app.media.ic_search'))
        .width(18)
        .height(18)
        .fillColor($r('app.color.text_tertiary'))
      TextInput({ text: this.keyword, placeholder: this.placeholder })
        .layoutWeight(1)
        .height(44)
        .fontSize(14)
        .fontColor($r('app.color.text_primary'))
        .placeholderColor($r('app.color.text_tertiary'))
        .backgroundColor(Color.Transparent)
        .padding(0)
        .onChange((value: string) => {
          this.onChanged(value);
        })
      if (this.keyword.length > 0) {
        Text('×')
          .fontSize(20)
          .fontColor($r('app.color.text_tertiary'))
          .padding({ left: 6, right: 2 })
          .onClick(() => {
            this.onChanged('');
          })
      }
    }
    .width('100%')
    .height(48)
    .padding({ left: 14, right: 14 })
    .backgroundColor($r('app.color.bg_elevated'))
    .borderRadius(16)
    .border({ width: 1, color: $r('app.color.border') })
  }
}

@Component
export struct MetricCard {
  @Prop label: string = '';
  @Prop value: string = '';
  @Prop unit: string = '';
  @Prop icon: Resource = $r('app.media.ic_folder');
  @Prop accent: string = AppTheme.PRIMARY;
  @Prop soft: string = AppTheme.PRIMARY_SOFT;

  build() {
    Column({ space: 10 }) {
      Row({ space: 8 }) {
        Column() {
          Image(this.icon)
            .width(16)
            .height(16)
            .fillColor(this.accent)
        }
        .width(28)
        .height(28)
        .borderRadius(9)
        .backgroundColor(this.soft)
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)

        Text(this.label)
          .fontSize(12)
          .fontColor($r('app.color.text_secondary'))
          .layoutWeight(1)
      }
      .width('100%')

      Row({ space: 3 }) {
        Text(this.value)
          .fontSize(26)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
        if (this.unit.length > 0) {
          Text(this.unit)
            .fontSize(11)
            .fontColor($r('app.color.text_tertiary'))
            .margin({ bottom: 4 })
        }
      }
      .width('100%')
      .alignItems(VerticalAlign.Bottom)
    }
    .width('100%')
    .height(92)
    .padding({ left: 14, right: 14, top: 13, bottom: 12 })
    .backgroundColor($r('app.color.bg_elevated'))
    .borderRadius(AppTheme.RADIUS_MD)
    .border({ width: 1, color: $r('app.color.border') })
  }
}

@Component
export struct SettingsRow {
  @Prop icon: Resource = $r('app.media.ic_info');
  @Prop title: string = '';
  @Prop subtitle: string = '';
  @Prop value: string = '';
  @Prop danger: boolean = false;
  onTap: () => void = () => {
  };

  build() {
    Row({ space: 12 }) {
      Column() {
        Image(this.icon)
          .width(18)
          .height(18)
          .fillColor(this.danger ? AppTheme.DANGER : AppTheme.PRIMARY)
      }
      .width(36)
      .height(36)
      .borderRadius(11)
      .backgroundColor(this.danger ? AppTheme.DANGER_SOFT : AppTheme.PRIMARY_SOFT)
      .justifyContent(FlexAlign.Center)
      .alignItems(HorizontalAlign.Center)

      Column({ space: 3 }) {
        Text(this.title)
          .fontSize(14)
          .fontColor(this.danger ? AppTheme.DANGER : $r('app.color.text_primary'))
        if (this.subtitle.length > 0) {
          Text(this.subtitle)
            .fontSize(10)
            .fontColor($r('app.color.text_tertiary'))
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
        }
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      if (this.value.length > 0) {
        Text(this.value)
          .fontSize(11)
          .fontColor($r('app.color.text_tertiary'))
      }
      Image($r('app.media.ic_chevron_right'))
        .width(14)
        .height(14)
        .fillColor($r('app.color.text_tertiary'))
    }
    .width('100%')
    .padding({ left: 14, right: 14, top: 11, bottom: 11 })
    .onClick(() => {
      this.onTap();
    })
    .accessibilityText(this.title)
  }
}

