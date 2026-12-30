/**
 * 领域模型。模型只描述数据，不依赖 UI。
 */
import { AppTheme } from '../common/AppTheme';

export enum TopicStatus {
  ACTIVE = 'active',
  COMPLETED = 'completed',
  PAUSED = 'paused'
}

export enum MilestoneStatus {
  COMPLETED = 'completed',
  IN_PROGRESS = 'inProgress',
  NOT_STARTED = 'notStarted'
}

export enum FocusCategory {
  READING = 'reading',
  WRITING = 'writing',
  EXPERIMENT = 'experiment',
  THINKING = 'thinking'
}

export enum NoteCategory {
  IDEA = 'idea',
  METHOD = 'method',
  RESULT = 'result',
  VERIFY = 'verify'
}

export enum LiteratureLanguage {
  EN = 'en',
  ZH = 'zh'
}

export interface Topic {
  id: string;
  title: string;
  description: string;
  nextStep: string;
  status: TopicStatus;
  progress: number;
  startDate: string;
  taskCount: number;
  noteCount: number;
}

export interface Task {
  id: string;
  title: string;
  done: boolean;
  dueDate: string;
  topicId: string;
  category: FocusCategory;
  estimatedMinutes: number;
}

export interface Literature {
  id: string;
  title: string;
  authors: string;
  year: number;
  language: LiteratureLanguage;
  progress: number;
  tags: string[];
  abstract: string;
  starred: boolean;
  addedAt: string;
  pdfPath?: string;
  pdfName?: string;
}

export interface Note {
  id: string;
  title: string;
  content: string;
  tags: string[];
  category: NoteCategory;
  updatedAt: string;
  pinned: boolean;
}

export interface WeeklyGoal {
  id: string;
  title: string;
  done: boolean;
  weekKey: string;
}

export interface ScheduleItem {
  id: string;
  title: string;
  date: string;
  startTime: string;
  endTime: string;
  category: FocusCategory;
  done: boolean;
}

export interface Milestone {
  id: string;
  title: string;
  date: string;
  status: MilestoneStatus;
}

export interface WeeklyFocus {
  category: FocusCategory;
  minutes: number;
}

export interface UserProfile {
  name: string;
  school: string;
  major: string;
  degree: string;
  research: string;
}

export interface PersistedState {
  version: number;
  savedAt: string;
  topics: Topic[];
  tasks: Task[];
  literature: Literature[];
  notes: Note[];
  goals: WeeklyGoal[];
  schedules: ScheduleItem[];
  milestones: Milestone[];
  focus: WeeklyFocus[];
  profile: UserProfile;
}

export class FocusSlice {
  category: FocusCategory;
  minutes: number;
  percent: number;
  color: string;
  label: string;

  constructor(category: FocusCategory, minutes: number, percent: number) {
    this.category = category;
    this.minutes = minutes;
    this.percent = percent;
    this.color = ModelLabels.focusColor(category);
    this.label = ModelLabels.focus(category);
  }
}

export class ModelLabels {
  static topicStatus(status: TopicStatus): string {
    switch (status) {
      case TopicStatus.ACTIVE:
        return '进行中';
      case TopicStatus.COMPLETED:
        return '已完成';
      case TopicStatus.PAUSED:
        return '已暂停';
      default:
        return '未知';
    }
  }

  static milestoneStatus(status: MilestoneStatus): string {
    switch (status) {
      case MilestoneStatus.COMPLETED:
        return '已完成';
      case MilestoneStatus.IN_PROGRESS:
        return '进行中';
      case MilestoneStatus.NOT_STARTED:
        return '未开始';
      default:
        return '未知';
    }
  }

  static focus(category: FocusCategory): string {
    switch (category) {
      case FocusCategory.READING:
        return '阅读';
      case FocusCategory.WRITING:
        return '写作';
      case FocusCategory.EXPERIMENT:
        return '实验';
      case FocusCategory.THINKING:
        return '思考';
      default:
        return '其他';
    }
  }

  static focusColor(category: FocusCategory): string {
    switch (category) {
      case FocusCategory.READING:
        return AppTheme.CHART_READING;
      case FocusCategory.WRITING:
        return AppTheme.CHART_WRITING;
      case FocusCategory.EXPERIMENT:
        return AppTheme.CHART_EXPERIMENT;
      case FocusCategory.THINKING:
        return AppTheme.CHART_THINKING;
      default:
        return AppTheme.NEUTRAL;
    }
  }

  static noteCategory(category: NoteCategory): string {
    switch (category) {
      case NoteCategory.IDEA:
        return '想法';
      case NoteCategory.METHOD:
        return '方法';
      case NoteCategory.RESULT:
        return '结果';
      case NoteCategory.VERIFY:
        return '待验证';
      default:
        return '笔记';
    }
  }

  static noteBadgeColor(category: NoteCategory): string {
    switch (category) {
      case NoteCategory.IDEA:
        return AppTheme.WARNING;
      case NoteCategory.METHOD:
        return AppTheme.PRIMARY;
      case NoteCategory.RESULT:
        return AppTheme.SUCCESS;
      case NoteCategory.VERIFY:
        return AppTheme.CHART_READING;
      default:
        return AppTheme.NEUTRAL;
    }
  }

  static noteBadgeBackground(category: NoteCategory): string {
    switch (category) {
      case NoteCategory.IDEA:
        return AppTheme.WARNING_SOFT;
      case NoteCategory.METHOD:
        return AppTheme.PRIMARY_SOFT;
      case NoteCategory.RESULT:
        return AppTheme.SUCCESS_SOFT;
      case NoteCategory.VERIFY:
        return '#EFEDFF';
      default:
        return AppTheme.NEUTRAL_SOFT;
    }
  }

  static language(language: LiteratureLanguage): string {
    return language === LiteratureLanguage.EN ? '英文' : '中文';
  }
}

export class RouteName {
  static readonly PLANNING: string = 'planning';
  static readonly TOPIC_DETAIL: string = 'topicDetail';
  static readonly TOPIC_EDIT: string = 'topicEdit';
  static readonly LITERATURE_DETAIL: string = 'literatureDetail';
  static readonly LITERATURE_EDIT: string = 'literatureEdit';
  static readonly PDF_VIEWER: string = 'pdfViewer';
  static readonly NOTE_EDITOR: string = 'noteEditor';
  static readonly PROFILE_EDIT: string = 'profileEdit';
  static readonly WEEKLY_REPORT: string = 'weeklyReport';
}

export class RouteParam {
  id: string;
  constructor(id: string) {
    this.id = id;
  }
}

// 定义一个 V2 可观察的仓库状态类
@ObservedV2
export class RepositoryState {
  @Trace topics: Topic[] = [];
  @Trace tasks: Task[] = [];
  @Trace literature: Literature[] = [];
  @Trace notes: Note[] = [];
  @Trace goals: WeeklyGoal[] = [];
  @Trace schedules: ScheduleItem[] = [];
  @Trace milestones: Milestone[] = [];
  @Trace focus: WeeklyFocus[] = [];
  @Trace profile: UserProfile = {
    name: '',
    school: '',
    major: '',
    degree: '',
    research: ''
  };
}
