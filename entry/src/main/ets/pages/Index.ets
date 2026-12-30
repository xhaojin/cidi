/**
 * 次第 · 应用根容器
 * Navigation 负责全屏二级页面，Tabs 负责五个一级入口。
 */
import { HomeView } from '../view/HomeView';
import { TopicsView } from '../view/TopicsView';
import { LiteratureView } from '../view/LiteratureView';
import { NotesView } from '../view/NotesView';
import { ProfileView } from '../view/ProfileView';
import { PlanningPage } from './PlanningPage';
import { TopicDetailPage } from './TopicDetailPage';
import { TopicEditPage } from './TopicEditPage';
import { LiteratureDetailPage } from './LiteratureDetailPage';
import { LiteratureEditPage } from './LiteratureEditPage';
import { LiteraturePdfPage } from './LiteraturePdfPage';
import { NoteEditorPage } from './NoteEditorPage';
import { ProfileEditPage } from './ProfileEditPage';
import { WeeklyReportPage } from './WeeklyReportPage';
import { RouteName, RouteParam } from '../model/Models';

@Entry
@ComponentV2
struct Index {
  private navStack: NavPathStack = new NavPathStack();
  private tabsController: TabsController = new TabsController();
  @Local selectedTab: number = 0;

  private switchTab(index: number): void {
    this.selectedTab = index;
    this.tabsController.changeIndex(index);
  }

  @Builder
  TabItem(index: number, label: string, icon: Resource) {
    Column({ space: 3 }) {
      Image(icon)
        .width(23)
        .height(23)
        .fillColor(this.selectedTab === index ? $r('app.color.primary') : $r('app.color.text_tertiary'))
      Text(label)
        .fontSize(10)
        .fontWeight(this.selectedTab === index ? FontWeight.Medium : FontWeight.Regular)
        .fontColor(this.selectedTab === index ? $r('app.color.primary') : $r('app.color.text_tertiary'))
    }
    .width('100%')
    .height(58)
    .justifyContent(FlexAlign.Center)
    .onClick(() => {
      this.switchTab(index);
    })
  }

  @Builder
  PageMap(name: string, param: Object) {
    if (name === RouteName.PLANNING) {
      PlanningPage({ navStack: this.navStack })
    } else if (name === RouteName.TOPIC_DETAIL) {
      TopicDetailPage({
        navStack: this.navStack,
        topicId: (param as RouteParam).id
      })
    } else if (name === RouteName.TOPIC_EDIT) {
      TopicEditPage({
        navStack: this.navStack,
        topicId: (param as RouteParam).id
      })
    } else if (name === RouteName.LITERATURE_DETAIL) {
      LiteratureDetailPage({
        navStack: this.navStack,
        literatureId: (param as RouteParam).id
      })
    } else if (name === RouteName.LITERATURE_EDIT) {
      LiteratureEditPage({
        navStack: this.navStack,
        literatureId: (param as RouteParam).id
      })
    } else if (name === RouteName.PDF_VIEWER) {
      LiteraturePdfPage({
        navStack: this.navStack,
        literatureId: (param as RouteParam).id
      })
    } else if (name === RouteName.NOTE_EDITOR) {
      NoteEditorPage({
        navStack: this.navStack,
        noteId: (param as RouteParam).id
      })
    } else if (name === RouteName.PROFILE_EDIT) {
      ProfileEditPage({ navStack: this.navStack })
    } else if (name === RouteName.WEEKLY_REPORT) {
      WeeklyReportPage({ navStack: this.navStack })
    }
  }

  build() {
    Navigation(this.navStack) {
      Tabs({ barPosition: BarPosition.End, controller: this.tabsController }) {
        TabContent() {
          HomeView({
            onOpenPlanning: () => {
              this.navStack.pushPathByName(RouteName.PLANNING, null);
            },
            onOpenProfile: () => {
              this.switchTab(4);
            },
            onOpenReport: () => {
              this.navStack.pushPathByName(RouteName.WEEKLY_REPORT, null);
            }
          })
        }
        .tabBar(this.TabItem(0, '首页', $r('app.media.ic_home')))

        TabContent() {
          TopicsView({
            onOpenTopic: (id: string) => {
              this.navStack.pushPathByName(RouteName.TOPIC_DETAIL, new RouteParam(id));
            }
          })
        }
        .tabBar(this.TabItem(1, '课题', $r('app.media.ic_topic')))

        TabContent() {
          LiteratureView({
            onOpenLiterature: (id: string) => {
              this.navStack.pushPathByName(RouteName.LITERATURE_DETAIL, new RouteParam(id));
            }
          })
        }
        .tabBar(this.TabItem(2, '文献', $r('app.media.ic_literature')))

        TabContent() {
          NotesView({
            onOpenNote: (id: string) => {
              this.navStack.pushPathByName(RouteName.NOTE_EDITOR, new RouteParam(id));
            }
          })
        }
        .tabBar(this.TabItem(3, '笔记', $r('app.media.ic_note')))

        TabContent() {
          ProfileView({
            onOpenPlanning: () => {
              this.navStack.pushPathByName(RouteName.PLANNING, null);
            },
            onOpenProfileEdit: () => {
              this.navStack.pushPathByName(RouteName.PROFILE_EDIT, null);
            }
          })
        }
        .tabBar(this.TabItem(4, '我的', $r('app.media.ic_profile')))
      }
      .barMode(BarMode.Fixed)
      .barHeight(62)
      .barBackgroundColor($r('app.color.tab_bar'))
      .animationDuration(220)
      .width('100%')
      .height('100%')
      .onChange((index: number) => {
        this.selectedTab = index;
      })
    }
    .hideTitleBar(true)
    .mode(NavigationMode.Stack)
    .navDestination(this.PageMap)
    .backgroundColor($r('app.color.bg_page'))
    .width('100%')
    .height('100%')
  }
}
