/**
 * 我的：个人信息、研究统计、数据管理与隐私入口。
 */
import { common } from '@kit.AbilityKit';
import { fileIo, picker } from '@kit.CoreFileKit';
import { util } from '@kit.ArkTS';
import { AppTheme } from '../common/AppTheme';
import { DateUtil } from '../common/DateUtil';
import { AppRepository, StoreKeys } from '../data/AppRepository';
import { SeedData } from '../data/SeedData';
import { PageHeader, SettingsRow } from '../components/CommonComponents';
import { Literature, Note, Topic, TopicStatus, UserProfile } from '../model/Models';

@Component
export struct ProfileView {
  @StorageLink(StoreKeys.NOTES) notes: Note[] = [];
  @StorageLink(StoreKeys.TOPICS) topics: Topic[] = [];
  @StorageLink(StoreKeys.LITERATURE) literature: Literature[] = [];
  @StorageLink(StoreKeys.PROFILE) profile: UserProfile = SeedData.profile();
  onOpenPlanning: () => void = () => {
  };
  onOpenProfileEdit: () => void = () => {
  };

  private activeTopics(): number {
    let count = 0;
    for (let i = 0; i < this.topics.length; i++) {
      if (this.topics[i].status === TopicStatus.ACTIVE) {
        count++;
      }
    }
    return count;
  }

  private readLiterature(): number {
    let count = 0;
    for (let i = 0; i < this.literature.length; i++) {
      if (this.literature[i].progress >= 100) {
        count++;
      }
    }
    return count;
  }

  private initial(): string {
    return this.profile.name.length > 0 ? this.profile.name.charAt(0) : '研';
  }

  private displayName(): string {
    return this.profile.name.trim().length > 0 ? this.profile.name : '未填写姓名';
  }

  private displayDegree(): string {
    return this.profile.degree.trim().length > 0 ? this.profile.degree : '待完善';
  }

  private displaySchoolMajor(): string {
    const school = this.profile.school.trim().length > 0 ? this.profile.school : '未填写学校';
    const major = this.profile.major.trim().length > 0 ? this.profile.major : '未填写专业';
    return `${school} · ${major}`;
  }

  private displayResearch(): string {
    return this.profile.research.trim().length > 0 ? this.profile.research : '研究方向未填写';
  }

  private async exportBackup(): Promise<void> {
    try {
      const context = this.getUIContext().getHostContext() as common.UIAbilityContext;
      const documentPicker = new picker.DocumentViewPicker(context);
      const options = new picker.DocumentSaveOptions();
      options.newFileNames = [`cidi-backup-${DateUtil.todayKey()}.json`];
      options.fileSuffixChoices = ['JSON 备份|.json'];
      const uris = await documentPicker.save(options);
      if (uris.length === 0) {
        return;
      }
      const file = fileIo.openSync(uris[0],
        fileIo.OpenMode.READ_WRITE | fileIo.OpenMode.CREATE | fileIo.OpenMode.TRUNC);
      fileIo.writeSync(file.fd, AppRepository.exportJson());
      fileIo.closeSync(file);
      this.getUIContext().getPromptAction().showToast({ message: '备份文件已保存' });
    } catch (error) {
      this.getUIContext().getPromptAction().showToast({ message: '导出已取消或失败' });
    }
  }

  private confirmImport(): void {
    this.getUIContext().showAlertDialog({
      title: '导入数据备份？',
      message: '导入会覆盖当前全部数据，包括个人资料、课题、任务、文献、笔记、目标和日程。建议先导出当前数据。',
      primaryButton: {
        value: '取消',
        action: () => {
        }
      },
      secondaryButton: {
        value: '选择文件',
        action: () => {
          this.importBackup();
        }
      }
    });
  }

  private async importBackup(): Promise<void> {
    try {
      const context = this.getUIContext().getHostContext() as common.UIAbilityContext;
      const documentPicker = new picker.DocumentViewPicker(context);
      const options = new picker.DocumentSelectOptions();
      options.maxSelectNumber = 1;
      options.fileSuffixFilters = ['JSON 备份|.json'];
      const uris = await documentPicker.select(options);
      if (uris.length === 0) {
        return;
      }
      const file = fileIo.openSync(uris[0], fileIo.OpenMode.READ_ONLY);
      const stat = fileIo.statSync(file.fd);
      if (stat.size > 20 * 1024 * 1024) {
        fileIo.closeSync(file);
        this.getUIContext().getPromptAction().showToast({ message: '备份文件过大，无法导入' });
        return;
      }
      const buffer = new ArrayBuffer(stat.size);
      fileIo.readSync(file.fd, buffer);
      fileIo.closeSync(file);
      const decoder = new util.TextDecoder('utf-8', { fatal: false, ignoreBOM: true });
      const text = decoder.decodeToString(new Uint8Array(buffer));
      if (AppRepository.importFromJson(text)) {
        this.getUIContext().getPromptAction().showToast({ message: '数据已恢复' });
      } else {
        this.getUIContext().getPromptAction().showToast({ message: '备份文件格式不正确或已损坏' });
      }
    } catch (error) {
      this.getUIContext().getPromptAction().showToast({ message: '导入已取消或失败' });
    }
  }

  private confirmClearData(): void {
    this.getUIContext().showAlertDialog({
      title: '清空全部数据？',
      message: '个人资料、课题、任务、文献、笔记、目标、日程和里程碑都会被删除，且无法撤销。建议先导出备份。',
      primaryButton: {
        value: '取消',
        action: () => {
        }
      },
      secondaryButton: {
        value: '确认清空',
        fontColor: AppTheme.DANGER,
        action: () => {
          AppRepository.clearAllData();
          this.getUIContext().getPromptAction().showToast({ message: '全部数据已清空' });
        }
      }
    });
  }

  build() {
    Scroll() {
      Row() {
        Column({ space: 16 }) {
          PageHeader({
            title: '我的',
            subtitle: '研究是一场长跑，留下自己的节奏',
            actionLabel: '编辑',
            actionIcon: $r('app.media.ic_edit'),
            onAction: () => {
              this.onOpenProfileEdit();
            }
          })

          // Profile card
          Column({ space: 14 }) {
            Row({ space: 14 }) {
              Column() {
                Text(this.initial())
                  .fontSize(26)
                  .fontWeight(FontWeight.Bold)
                  .fontColor($r('app.color.text_on_primary'))
              }
              .width(62)
              .height(62)
              .borderRadius(22)
              .justifyContent(FlexAlign.Center)
              .alignItems(HorizontalAlign.Center)
              .linearGradient({
                angle: 145,
                colors: [[$r('app.color.hero_start'), 0], [$r('app.color.hero_end'), 1]]
              })

              Column({ space: 5 }) {
                Row({ space: 7 }) {
                  Text(this.displayName())
                    .fontSize(20)
                    .fontWeight(FontWeight.Bold)
                    .fontColor($r('app.color.text_primary'))
                    .maxLines(1)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                  Text(this.displayDegree())
                    .fontSize(10)
                    .fontColor($r('app.color.primary'))
                    .backgroundColor($r('app.color.bg_primary_soft'))
                    .borderRadius(6)
                    .padding({ left: 6, right: 6, top: 3, bottom: 3 })
                }
                Text(this.displaySchoolMajor())
                  .fontSize(11)
                  .fontColor($r('app.color.text_secondary'))
                  .maxLines(1)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
                Text(this.displayResearch())
                  .fontSize(10)
                  .fontColor($r('app.color.text_tertiary'))
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)
            }
            .width('100%')

            Row() {
              Column({ space: 3 }) {
                Text(`${this.activeTopics()}`)
                  .fontSize(19)
                  .fontWeight(FontWeight.Bold)
                  .fontColor($r('app.color.text_primary'))
                Text('在研课题')
                  .fontSize(9)
                  .fontColor($r('app.color.text_tertiary'))
              }
              .layoutWeight(1)

              Divider()
                .vertical(true)
                .height(26)
                .color($r('app.color.divider'))

              Column({ space: 3 }) {
                Text(`${this.notes.length}`)
                  .fontSize(19)
                  .fontWeight(FontWeight.Bold)
                  .fontColor($r('app.color.text_primary'))
                Text('研究笔记')
                  .fontSize(9)
                  .fontColor($r('app.color.text_tertiary'))
              }
              .layoutWeight(1)

              Divider()
                .vertical(true)
                .height(26)
                .color($r('app.color.divider'))

              Column({ space: 3 }) {
                Text(`${this.readLiterature()}`)
                  .fontSize(19)
                  .fontWeight(FontWeight.Bold)
                  .fontColor($r('app.color.text_primary'))
                Text('读完文献')
                  .fontSize(9)
                  .fontColor($r('app.color.text_tertiary'))
              }
              .layoutWeight(1)
            }
            .width('100%')
            .padding({ top: 12, bottom: 2 })
          }
          .width('100%')
          .padding(18)
          .backgroundColor($r('app.color.bg_elevated'))
          .borderRadius(AppTheme.RADIUS_XL)
          .border({ width: 1, color: $r('app.color.border') })
          .onClick(() => {
            this.onOpenProfileEdit();
          })

          // Planning shortcut
          Row({ space: 12 }) {
            Column() {
              Image($r('app.media.ic_goal'))
                .width(22)
                .height(22)
                .fillColor('#FFFFFF')
            }
            .width(44)
            .height(44)
            .borderRadius(14)
            .backgroundColor('#24FFFFFF')
            .justifyContent(FlexAlign.Center)
            .alignItems(HorizontalAlign.Center)

            Column({ space: 3 }) {
              Text('本周科研规划')
                .fontSize(15)
                .fontWeight(FontWeight.Medium)
                .fontColor('#FFFFFF')
              Text('目标、日程与里程碑，在一个地方推进')
                .fontSize(10)
                .fontColor('#DCE6FF')
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)

            Text('打开')
              .fontSize(11)
              .fontWeight(FontWeight.Medium)
              .fontColor('#FFFFFF')
              .padding({ left: 10, right: 10, top: 6, bottom: 6 })
              .backgroundColor('#2BFFFFFF')
              .borderRadius(8)
          }
          .width('100%')
          .padding(16)
          .borderRadius(AppTheme.RADIUS_LG)
          .linearGradient({
            angle: 120,
            colors: [[$r('app.color.hero_start'), 0], [$r('app.color.hero_end'), 1]]
          })
          .onClick(() => {
            this.onOpenPlanning();
          })

          // Data management
          Column({ space: 0 }) {
            Text('数据管理')
              .fontSize(11)
              .fontColor($r('app.color.text_tertiary'))
              .width('100%')
              .padding({ left: 4, bottom: 8 })
            Column() {
              SettingsRow({
                icon: $r('app.media.ic_download'),
                title: '导出数据备份',
                subtitle: '保存为 JSON 文件，可迁移到其他设备',
                onTap: () => {
                  this.exportBackup();
                }
              })
              Divider().color($r('app.color.divider')).strokeWidth(0.5).margin({ left: 62 })
              SettingsRow({
                icon: $r('app.media.ic_folder'),
                title: '导入数据备份',
                subtitle: '从 JSON 备份文件恢复全部数据',
                onTap: () => {
                  this.confirmImport();
                }
              })
              Divider().color($r('app.color.divider')).strokeWidth(0.5).margin({ left: 62 })
              SettingsRow({
                icon: $r('app.media.ic_trash'),
                title: '清空全部数据',
                subtitle: '删除本机全部研究数据和个人资料',
                danger: true,
                onTap: () => {
                  this.confirmClearData();
                }
              })
            }
            .backgroundColor($r('app.color.bg_elevated'))
            .borderRadius(AppTheme.RADIUS_LG)
            .border({ width: 1, color: $r('app.color.border') })
          }
          .width('100%')

          Column({ space: 5 }) {
            Text('次第 · 让研究循序渐进')
              .fontSize(11)
              .fontColor($r('app.color.text_tertiary'))
            Text('本地优先 · 数据可迁移 · 版本 1.0.0')
              .fontSize(9)
              .fontColor($r('app.color.text_tertiary'))
          }
          .width('100%')
          .padding({ top: 8, bottom: 24 })
          .alignItems(HorizontalAlign.Center)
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
