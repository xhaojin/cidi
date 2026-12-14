/**
 * 个人资料编辑：姓名、学校、专业、身份阶段与研究方向。
 * 所有字段由用户自行填写，保存到本地并同步首页问候与头像首字。
 */
import { AppTheme } from '../common/AppTheme';
import { AppRepository } from '../data/AppRepository';
import { FilterPill, PageHeader } from '../components/CommonComponents';
import { RepositoryState, UserProfile } from '../model/Models';
import { AppStorageV2 } from '@kit.ArkUI';

@ComponentV2
export struct ProfileEditPage {
  @Param navStack: NavPathStack = new NavPathStack();
  @Local state: RepositoryState = AppStorageV2.connect(RepositoryState, () => new RepositoryState())!;
  @Local name: string = '';
  @Local school: string = '';
  @Local major: string = '';
  @Local degree: string = '';
  @Local research: string = '';
  @Local nameError: boolean = false;
  private degreeOptions: string[] = ['硕士在读', '博士在读', '博士后', '教师/研究员'];

  aboutToAppear(): void {
    this.name = this.state.profile.name;
    this.school = this.state.profile.school;
    this.major = this.state.profile.major;
    this.degree = this.state.profile.degree;
    this.research = this.state.profile.research;
  }

  private initial(): string {
    const value = this.name.trim();
    return value.length > 0 ? value.charAt(0) : '研';
  }

  private previewName(): string {
    const value = this.name.trim();
    return value.length > 0 ? value : '你的名字';
  }

  private previewDegree(): string {
    const value = this.degree.trim();
    return value.length > 0 ? value : '身份待完善';
  }

  private save(): void {
    const name = this.name.trim();
    if (name.length === 0) {
      this.nameError = true;
      this.getUIContext().getPromptAction().showToast({ message: '请先填写姓名或昵称' });
      return;
    }
    const next: UserProfile = {
      name: name,
      school: this.school.trim(),
      major: this.major.trim(),
      degree: this.degree.trim(),
      research: this.research.trim()
    };
    AppRepository.updateProfile(next);
    this.getUIContext().getPromptAction().showToast({ message: '个人资料已保存' });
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
              title: '编辑资料',
              subtitle: '这些信息只保存在本机',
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

            // Live preview
            Row({ space: 14 }) {
              Column() {
                Text(this.initial())
                  .fontSize(27)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#FFFFFF')
              }
              .width(64)
              .height(64)
              .borderRadius(22)
              .justifyContent(FlexAlign.Center)
              .alignItems(HorizontalAlign.Center)
              .linearGradient({
                angle: 145,
                colors: [[$r('app.color.hero_start'), 0], [$r('app.color.hero_end'), 1]]
              })

              Column({ space: 5 }) {
                Row({ space: 7 }) {
                  Text(this.previewName())
                    .fontSize(20)
                    .fontWeight(FontWeight.Bold)
                    .fontColor($r('app.color.text_primary'))
                    .maxLines(1)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                  Text(this.previewDegree())
                    .fontSize(10)
                    .fontColor($r('app.color.primary'))
                    .backgroundColor($r('app.color.bg_primary_soft'))
                    .borderRadius(6)
                    .padding({ left: 6, right: 6, top: 3, bottom: 3 })
                }
                Text('资料预览')
                  .fontSize(10)
                  .fontColor($r('app.color.text_tertiary'))
                Text('保存后，首页问候与头像会同步更新')
                  .fontSize(10)
                  .fontColor($r('app.color.text_tertiary'))
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)
            }
            .width('100%')
            .padding(18)
            .backgroundColor($r('app.color.bg_elevated'))
            .borderRadius(AppTheme.RADIUS_XL)
            .border({ width: 1, color: $r('app.color.border') })

            // Basic information
            Column({ space: 15 }) {
              this.FieldLabel('姓名 / 昵称', true)
              TextInput({ text: this.name, placeholder: '请输入姓名或昵称' })
                .height(46)
                .fontSize(14)
                .fontColor($r('app.color.text_primary'))
                .placeholderColor($r('app.color.text_tertiary'))
                .backgroundColor($r('app.color.input_bg'))
                .borderRadius(12)
                .maxLength(20)
                .border({
                  width: this.nameError ? 1 : 0,
                  color: this.nameError ? AppTheme.DANGER : Color.Transparent
                })
                .onChange((value: string) => {
                  this.name = value;
                  this.nameError = false;
                })
              if (this.nameError) {
                Text('姓名为必填项，会用于首页问候')
                  .fontSize(10)
                  .fontColor(AppTheme.DANGER)
                  .width('100%')
              }

              this.FieldLabel('学校', false)
              TextInput({ text: this.school, placeholder: '例如：某某大学' })
                .height(46)
                .fontSize(14)
                .fontColor($r('app.color.text_primary'))
                .placeholderColor($r('app.color.text_tertiary'))
                .backgroundColor($r('app.color.input_bg'))
                .borderRadius(12)
                .maxLength(40)
                .onChange((value: string) => {
                  this.school = value;
                })

              this.FieldLabel('专业', false)
              TextInput({ text: this.major, placeholder: '例如：计算机科学与技术' })
                .height(46)
                .fontSize(14)
                .fontColor($r('app.color.text_primary'))
                .placeholderColor($r('app.color.text_tertiary'))
                .backgroundColor($r('app.color.input_bg'))
                .borderRadius(12)
                .maxLength(40)
                .onChange((value: string) => {
                  this.major = value;
                })

              this.FieldLabel('身份 / 阶段', false)
              TextInput({ text: this.degree, placeholder: '例如：博士在读' })
                .height(46)
                .fontSize(14)
                .fontColor($r('app.color.text_primary'))
                .placeholderColor($r('app.color.text_tertiary'))
                .backgroundColor($r('app.color.input_bg'))
                .borderRadius(12)
                .maxLength(20)
                .onChange((value: string) => {
                  this.degree = value;
                })
              Flex({ wrap: FlexWrap.Wrap }) {
                ForEach(this.degreeOptions, (option: string) => {
                  Row() {
                    FilterPill({
                      label: option,
                      selected: this.degree.trim() === option,
                      onSelect: () => {
                        this.degree = option;
                      }
                    })
                  }
                  .margin({ right: 7, bottom: 7 })
                }, (option: string) => option)
              }
              .width('100%')

              this.FieldLabel('研究方向', false)
              TextInput({ text: this.research, placeholder: '例如：序列建模 · 小样本学习' })
                .height(46)
                .fontSize(14)
                .fontColor($r('app.color.text_primary'))
                .placeholderColor($r('app.color.text_tertiary'))
                .backgroundColor($r('app.color.input_bg'))
                .borderRadius(12)
                .maxLength(60)
                .onChange((value: string) => {
                  this.research = value;
                })
            }
            .width('100%')
            .padding(18)
            .backgroundColor($r('app.color.bg_elevated'))
            .borderRadius(AppTheme.RADIUS_XL)
            .border({ width: 1, color: $r('app.color.border') })

            Row({ space: 6 }) {
              Image($r('app.media.ic_shield'))
                .width(12)
                .height(12)
                .fillColor($r('app.color.text_tertiary'))
              Text('资料只保存在本机；可在“我的 → 备份与迁移”中备份')
                .fontSize(10)
                .fontColor($r('app.color.text_tertiary'))
                .layoutWeight(1)
            }
            .width('100%')
            .padding({ left: 2, right: 2 })

            Button('保存资料')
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

            Text('姓名、学校、专业和身份阶段都可以随时回来修改')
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
