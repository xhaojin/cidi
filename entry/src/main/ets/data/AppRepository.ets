/**
 * 本地优先的数据仓库。
 * UI 通过 AppStorageV2 订阅数组，所有写操作统一经过这里并持久化到 Preferences。
 * 后续接入云同步时，只需替换 Repository 实现，页面无需改动。
 */
import { common } from '@kit.AbilityKit';
import { preferences } from '@kit.ArkData';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { DateUtil } from '../common/DateUtil';
import { PdfFileService } from './PdfFileService';
import {
  FocusCategory,
  FocusSlice,
  Literature,
  LiteratureLanguage,
  Milestone,
  MilestoneStatus,
  Note,
  NoteCategory,
  PersistedState,
  RepositoryState,
  ScheduleItem,
  Task,
  Topic,
  TopicStatus,
  UserProfile,
  WeeklyFocus,
  WeeklyGoal
} from '../model/Models';
import { AppStorageV2 } from '@kit.ArkUI';

const DOMAIN: number = 0x0001;
const TAG: string = 'CidiRepository';
const STORE_NAME: string = 'cidi_preferences';
const SNAPSHOT_KEY: string = 'snapshot_v2';
const LEGACY_SNAPSHOT_KEY: string = 'snapshot_v1';
const SCHEMA_VERSION: number = 2;

export class AppRepository {
  private static context: common.UIAbilityContext | null = null;
  // 在 Repository 内部维护一个唯一的连接实例
  private static state: RepositoryState = AppStorageV2.connect(RepositoryState, () => new RepositoryState())!;

  //初始化程序
  static bootstrap(context: common.UIAbilityContext): void {
    //获取应用上下文
    AppRepository.context = context;
    //读取历史数据
    AppRepository.restore();
  }

  //将数据从preferences中读到内存里交给AppStorageV2管理
  private static async restore(): Promise<void> {
    if (AppRepository.context === null) {
      return;
    }
    try {
      const store = await preferences.getPreferences(AppRepository.context, STORE_NAME);
      let raw = await store.get(SNAPSHOT_KEY, '') as string;
      if (raw.length === 0) {
        raw = await store.get(LEGACY_SNAPSHOT_KEY, '') as string;
      }
      if (raw.length === 0) {
        return;
      }
      const state = JSON.parse(raw) as PersistedState;
      const migrated = AppRepository.migrate(state);
      AppRepository.applySnapshot(migrated);
      if (state.version !== SCHEMA_VERSION) {
        AppRepository.persist();
      }
      hilog.info(DOMAIN, TAG, 'Snapshot restored.');
    } catch (error) {
      hilog.error(DOMAIN, TAG, 'Restore failed: %{public}s', JSON.stringify(error));
    }
  }

  private static normalizeLiterature(item: Literature): Literature {
    return {
      id: item.id,
      title: item.title,
      authors: item.authors,
      year: item.year,
      language: item.language,
      progress: item.progress,
      tags: item.tags,
      abstract: item.abstract,
      starred: item.starred,
      addedAt: item.addedAt,
      pdfPath: item.pdfPath !== undefined ? item.pdfPath : '',
      pdfName: item.pdfName !== undefined ? item.pdfName : ''
    };
  }

  private static migrate(state: PersistedState): PersistedState {
    const literature: Literature[] = [];
    for (let i = 0; i < state.literature.length; i++) {
      literature.push(AppRepository.normalizeLiterature(state.literature[i]));
    }
    return {
      version: SCHEMA_VERSION,
      savedAt: state.savedAt,
      topics: state.topics,
      tasks: state.tasks,
      literature: literature,
      notes: state.notes,
      goals: state.goals,
      schedules: state.schedules,
      milestones: state.milestones,
      focus: state.focus,
      profile: state.profile
    };
  }

  private static applySnapshot(state: PersistedState): void {
    AppRepository.state.topics = state.topics;
    AppRepository.state.tasks = state.tasks;
    const literature: Literature[] = [];
    for (let i = 0; i < state.literature.length; i++) {
      literature.push(AppRepository.normalizeLiterature(state.literature[i]));
    }
    AppRepository.state.literature = literature;
    AppRepository.state.notes = state.notes;
    AppRepository.state.goals = state.goals;
    AppRepository.state.schedules = state.schedules;
    AppRepository.state.milestones = state.milestones;
    AppRepository.state.focus = state.focus;
    AppRepository.state.profile = state.profile;
  }

  //数据快照，通过AppRepository提供的get方法快速获取
  private static snapshot(): PersistedState {
    return {
      version: SCHEMA_VERSION,
      savedAt: new Date().toISOString(),
      topics: AppRepository.topics(),
      tasks: AppRepository.tasks(),
      literature: AppRepository.literature(),
      notes: AppRepository.notes(),
      goals: AppRepository.goals(),
      schedules: AppRepository.schedules(),
      milestones: AppRepository.milestones(),
      focus: AppRepository.focus(),
      profile: AppRepository.profile()
    };
  }

  //数据持久化，使用的是preferences
  private static persist(): void {
    if (AppRepository.context === null) {
      return;
    }
    const context = AppRepository.context;
    const state = AppRepository.snapshot();
    const save = async (): Promise<void> => {
      try {
        const store = await preferences.getPreferences(context, STORE_NAME);
        await store.put(SNAPSHOT_KEY, JSON.stringify(state));
        await store.flush();
      } catch (error) {
        console.error(TAG, error)
      }
    };
    save().catch((error: Error) => {
      hilog.error(DOMAIN, TAG, 'Persist failed: %{public}s', error.message);
    });
  }

  static topics(): Topic[] {
    return AppRepository.state.topics;
  }

  static tasks(): Task[] {
    return AppRepository.state.tasks;
  }

  static literature(): Literature[] {
    return AppRepository.state.literature;
  }

  static notes(): Note[] {
    return AppRepository.state.notes;
  }

  static goals(): WeeklyGoal[] {
    return AppRepository.state.goals;
  }

  static schedules(): ScheduleItem[] {
    return AppRepository.state.schedules;
  }

  static milestones(): Milestone[] {
    return AppRepository.state.milestones;
  }

  static focus(): WeeklyFocus[] {
    const totals: number[] = [0, 0, 0, 0];
    const categories: FocusCategory[] = [
      FocusCategory.READING,
      FocusCategory.WRITING,
      FocusCategory.EXPERIMENT,
      FocusCategory.THINKING
    ];
    const tasks = AppRepository.tasks();
    for (let i = 0; i < tasks.length; i++) {
      const task = tasks[i];
      if (!task.done || !DateUtil.isInCurrentWeek(task.dueDate)) {
        continue;
      }
      const index = categories.indexOf(task.category);
      if (index >= 0) {
        totals[index] += task.estimatedMinutes;
      }
    }
    const schedules = AppRepository.schedules();
    for (let i = 0; i < schedules.length; i++) {
      const item = schedules[i];
      if (!item.done || !DateUtil.isInCurrentWeek(item.date)) {
        continue;
      }
      const index = categories.indexOf(item.category);
      if (index >= 0) {
        totals[index] += DateUtil.durationMinutes(item.startTime, item.endTime);
      }
    }
    const result: WeeklyFocus[] = [];
    for (let i = 0; i < categories.length; i++) {
      if (totals[i] > 0) {
        result.push({ category: categories[i], minutes: totals[i] });
      }
    }
    return result;
  }

  static profile(): UserProfile {
    return AppRepository.state.profile;
  }

  //更新个人信息
  static updateProfile(profile: UserProfile): void {
    AppRepository.state.profile = profile;
    AppRepository.persist();
  }

  //清空当前用户所有数据
  static clearAllData(): void {
    const currentLiterature = AppRepository.literature();
    for (let i = 0; i < currentLiterature.length; i++) {
      PdfFileService.deleteFile(currentLiterature[i].pdfPath);
    }
    AppRepository.state.topics = []
    AppRepository.state.tasks = []
    AppRepository.state.literature = []
    AppRepository.state.notes = []
    AppRepository.state.goals = []
    AppRepository.state.schedules = []
    AppRepository.state.milestones = []
    AppRepository.state.focus = []
    const emptyProfile: UserProfile = {
      name: '',
      school: '',
      major: '',
      degree: '',
      research: ''
    };
    AppRepository.state.profile = emptyProfile
    AppRepository.persist();
  }

  static importFromJson(raw: string): boolean {
    try {
      const state = JSON.parse(raw) as PersistedState;
      if ((state.version !== 1 && state.version !== 2) || state.topics === undefined || state.tasks === undefined ||
        state.literature === undefined || state.notes === undefined || state.goals === undefined ||
        state.schedules === undefined || state.milestones === undefined || state.focus === undefined ||
        state.profile === undefined) {
        return false;
      }
      AppRepository.applySnapshot(AppRepository.migrate(state));
      AppRepository.persist();
      return true;
    } catch (error) {
      hilog.error(DOMAIN, TAG, 'Import failed: %{public}s', JSON.stringify(error));
      return false;
    }
  }

  static exportJson(): string {
    return JSON.stringify(AppRepository.snapshot());
  }

  static focusSlices(): FocusSlice[] {
    const items = AppRepository.focus();
    let total = 0;
    for (let i = 0; i < items.length; i++) {
      total += items[i].minutes;
    }
    const slices: FocusSlice[] = [];
    for (let i = 0; i < items.length; i++) {
      const percent = total === 0 ? 0 : Math.round(items[i].minutes / total * 1000) / 10;
      slices.push(new FocusSlice(items[i].category, items[i].minutes, percent));
    }
    return slices;
  }

  static totalFocusMinutes(): number {
    const items = AppRepository.focus();
    let total = 0;
    for (let i = 0; i < items.length; i++) {
      total += items[i].minutes;
    }
    return total;
  }

  static unreadLiteratureCount(): number {
    const items = AppRepository.literature();
    let count = 0;
    for (let i = 0; i < items.length; i++) {
      if (items[i].progress < 100) {
        count++;
      }
    }
    return count;
  }

  static todayTasks(): Task[] {
    const today = DateUtil.todayKey();
    return AppRepository.tasks().filter((task: Task) => task.dueDate === today);
  }

  static toggleTask(id: string): void {
    const next: Task[] = [];
    const current = AppRepository.tasks();
    for (let i = 0; i < current.length; i++) {
      const item = current[i];
      if (item.id === id) {
        next.push({
          id: item.id,
          title: item.title,
          done: !item.done,
          dueDate: item.dueDate,
          topicId: item.topicId,
          category: item.category,
          estimatedMinutes: item.estimatedMinutes
        });
      } else {
        next.push(item);
      }
    }
    AppRepository.state.tasks = next;
    AppRepository.persist();
  }

  static addTask(title: string, category: FocusCategory): void {
    const task: Task = {
      id: AppRepository.newId('task'),
      title: title,
      done: false,
      dueDate: DateUtil.todayKey(),
      topicId: 'topic_phd',
      category: category,
      estimatedMinutes: 30
    };
    const next = AppRepository.tasks().slice();
    next.unshift(task);
    AppRepository.state.tasks = next;
    AppRepository.persist();
  }

  static addTopic(title: string, description: string): void {
    const topic: Topic = {
      id: AppRepository.newId('topic'),
      title: title,
      description: description,
      nextStep: '先拆解第一阶段任务',
      status: TopicStatus.ACTIVE,
      progress: 0,
      startDate: DateUtil.todayKey(),
      taskCount: 0,
      noteCount: 0
    };
    const next = AppRepository.topics().slice();
    next.unshift(topic);
    AppRepository.state.topics = next;
    AppRepository.persist();
  }

  static deleteTask(id: string): void {
    AppRepository.state.tasks = AppRepository.tasks().filter((task: Task) => task.id !== id);
    AppRepository.persist();
  }

  static updateTopic(id: string, title: string, description: string, nextStep: string,
    status: TopicStatus): void {
    const next: Topic[] = [];
    const current = AppRepository.topics();
    for (let i = 0; i < current.length; i++) {
      const item = current[i];
      if (item.id === id) {
        next.push({
          id: item.id,
          title: title,
          description: description,
          nextStep: nextStep,
          status: status,
          progress: status === TopicStatus.COMPLETED ? 100 : item.progress,
          startDate: item.startDate,
          taskCount: item.taskCount,
          noteCount: item.noteCount
        });
      } else {
        next.push(item);
      }
    }
    AppRepository.state.topics = next;
    AppRepository.persist();
  }

  static deleteTopic(id: string): void {
    AppRepository.state.topics = AppRepository.topics().filter((topic: Topic) => topic.id !== id);
    // 课题是关联任务的归属，删除课题时一并清理其任务，避免留下悬空引用。
    AppRepository.state.tasks = AppRepository.tasks().filter((task: Task) => task.topicId !== id);
    AppRepository.persist();
  }

  static updateTopicProgress(id: string, progress: number): void {
    const next: Topic[] = [];
    const current = AppRepository.topics();
    for (let i = 0; i < current.length; i++) {
      const item = current[i];
      if (item.id === id) {
        const status: TopicStatus = progress >= 100 ? TopicStatus.COMPLETED : item.status;
        next.push({
          id: item.id,
          title: item.title,
          description: item.description,
          nextStep: item.nextStep,
          status: status,
          progress: progress,
          startDate: item.startDate,
          taskCount: item.taskCount,
          noteCount: item.noteCount
        });
      } else {
        next.push(item);
      }
    }
    AppRepository.state.topics = next;
    AppRepository.persist();
  }

  static addLiterature(title: string, authors: string, year: number, language: LiteratureLanguage): void {
    const item: Literature = {
      id: AppRepository.newId('lit'),
      title: title,
      authors: authors,
      year: year,
      language: language,
      progress: 0,
      tags: [language === LiteratureLanguage.EN ? '英文' : '中文'],
      abstract: '暂未填写摘要。可在文献详情中补充阅读目标与关键结论。',
      starred: false,
      addedAt: new Date().toISOString(),
      pdfPath: '',
      pdfName: ''
    };
    const next = AppRepository.literature().slice();
    next.unshift(item);
    AppRepository.state.literature = next;
    AppRepository.persist();
  }

  static async importLiteraturePdf(title: string, authors: string, year: number,
    language: LiteratureLanguage, sourceUri: string, fileName: string): Promise<string> {
    if (AppRepository.context === null) {
      return '';
    }
    const id = AppRepository.newId('lit');
    const pdfPath = await PdfFileService.copyToSandbox(AppRepository.context, sourceUri, id);
    if (pdfPath.length === 0) {
      return '';
    }
    const item: Literature = {
      id: id,
      title: title,
      authors: authors,
      year: year,
      language: language,
      progress: 0,
      tags: [language === LiteratureLanguage.EN ? '英文' : '中文', 'PDF'],
      abstract: '已导入 PDF 原文。可在文献详情中补充摘要、标签和阅读进度。',
      starred: false,
      addedAt: new Date().toISOString(),
      pdfPath: pdfPath,
      pdfName: fileName
    };
    const next = AppRepository.literature().slice();
    next.unshift(item);
    AppRepository.state.literature = next;
    AppRepository.persist();
    return id;
  }

  static updateLiterature(id: string, title: string, authors: string, year: number,
    language: LiteratureLanguage, abstract: string, tags: string[]): void {
    const next: Literature[] = [];
    const current = AppRepository.literature();
    for (let i = 0; i < current.length; i++) {
      const item = current[i];
      if (item.id === id) {
        next.push({
          id: item.id,
          title: title,
          authors: authors,
          year: year,
          language: language,
          progress: item.progress,
          tags: tags,
          abstract: abstract,
          starred: item.starred,
          addedAt: item.addedAt,
          pdfPath: item.pdfPath !== undefined ? item.pdfPath : '',
          pdfName: item.pdfName !== undefined ? item.pdfName : ''
        });
      } else {
        next.push(item);
      }
    }
    AppRepository.state.literature = next;
    AppRepository.persist();
  }

  static async replaceLiteraturePdf(id: string, sourceUri: string, fileName: string): Promise<boolean> {
    if (AppRepository.context === null) {
      return false;
    }
    const current = AppRepository.literature();
    let oldPath = '';
    let found = false;
    for (let i = 0; i < current.length; i++) {
      const item = current[i];
      if (item.id === id) {
        found = true;
        oldPath = item.pdfPath !== undefined ? item.pdfPath : '';
        break;
      }
    }
    if (!found) {
      return false;
    }
    const pdfPath = await PdfFileService.copyToSandbox(
      AppRepository.context, sourceUri, `${id}_${Date.now().toString(36)}`);
    if (pdfPath.length === 0) {
      return false;
    }
    const next: Literature[] = [];
    for (let i = 0; i < current.length; i++) {
      const item = current[i];
      if (item.id === id) {
        next.push({
          id: item.id,
          title: item.title,
          authors: item.authors,
          year: item.year,
          language: item.language,
          progress: item.progress,
          tags: item.tags,
          abstract: item.abstract,
          starred: item.starred,
          addedAt: item.addedAt,
          pdfPath: pdfPath,
          pdfName: fileName
        });
      } else {
        next.push(item);
      }
    }
    AppRepository.state.literature = next;
    AppRepository.persist();
    PdfFileService.deleteFile(oldPath);
    return true;
  }

  static deleteLiterature(id: string): void {
    let pdfPath = '';
    const current = AppRepository.literature();
    for (let i = 0; i < current.length; i++) {
      const item = current[i];
      if (item.id === id) {
        pdfPath = item.pdfPath !== undefined ? item.pdfPath : '';
        break;
      }
    }
    AppRepository.state.literature = current.filter((item: Literature) => item.id !== id);
    PdfFileService.deleteFile(pdfPath);
    AppRepository.persist();
  }

  static toggleLiteratureStar(id: string): void {
    const next: Literature[] = [];
    const current = AppRepository.literature();
    for (let i = 0; i < current.length; i++) {
      const item = current[i];
      if (item.id === id) {
        next.push({
          id: item.id,
          title: item.title,
          authors: item.authors,
          year: item.year,
          language: item.language,
          progress: item.progress,
          tags: item.tags,
          abstract: item.abstract,
          starred: !item.starred,
          addedAt: item.addedAt,
          pdfPath: item.pdfPath !== undefined ? item.pdfPath : '',
          pdfName: item.pdfName !== undefined ? item.pdfName : ''
        });
      } else {
        next.push(item);
      }
    }
    AppRepository.state.literature = next;
    AppRepository.persist();
  }

  static updateLiteratureProgress(id: string, progress: number): void {
    const next: Literature[] = [];
    const current = AppRepository.literature();
    for (let i = 0; i < current.length; i++) {
      const item = current[i];
      if (item.id === id) {
        next.push({
          id: item.id,
          title: item.title,
          authors: item.authors,
          year: item.year,
          language: item.language,
          progress: progress,
          tags: item.tags,
          abstract: item.abstract,
          starred: item.starred,
          addedAt: item.addedAt,
          pdfPath: item.pdfPath !== undefined ? item.pdfPath : '',
          pdfName: item.pdfName !== undefined ? item.pdfName : ''
        });
      } else {
        next.push(item);
      }
    }
    AppRepository.state.literature = next;
    AppRepository.persist();
  }

  static saveNote(title: string, content: string, category: NoteCategory, tags: string[], existingId: string): string {
    const now = new Date().toISOString();
    const current = AppRepository.notes();
    const next: Note[] = [];
    let noteId = existingId;
    if (existingId.length === 0) {
      noteId = AppRepository.newId('note');
      const note: Note = {
        id: noteId,
        title: title,
        content: content,
        tags: tags,
        category: category,
        updatedAt: now,
        pinned: false
      };
      next.push(note);
    }
    for (let i = 0; i < current.length; i++) {
      const item = current[i];
      if (item.id === existingId) {
        next.push({
          id: item.id,
          title: title,
          content: content,
          tags: tags,
          category: category,
          updatedAt: now,
          pinned: item.pinned
        });
      } else {
        next.push(item);
      }
    }
    if (existingId.length === 0) {
      for (let i = 0; i < current.length; i++) {
        next.push(current[i]);
      }
    }
    AppRepository.state.notes = next;
    AppRepository.persist();
    return noteId;
  }

  static toggleNotePin(id: string): void {
    const next: Note[] = [];
    const current = AppRepository.notes();
    for (let i = 0; i < current.length; i++) {
      const item = current[i];
      if (item.id === id) {
        next.push({
          id: item.id,
          title: item.title,
          content: item.content,
          tags: item.tags,
          category: item.category,
          updatedAt: item.updatedAt,
          pinned: !item.pinned
        });
      } else {
        next.push(item);
      }
    }
    AppRepository.state.notes = next;
    AppRepository.persist();
  }

  static deleteNote(id: string): void {
    const next = AppRepository.notes().filter((item: Note) => item.id !== id);
    AppRepository.state.notes = next;
    AppRepository.persist();
  }

  static addGoal(title: string): void {
    const goal: WeeklyGoal = {
      id: AppRepository.newId('goal'),
      title: title,
      done: false,
      weekKey: DateUtil.dateKey(DateUtil.startOfWeek(new Date()))
    };
    const next = AppRepository.goals().slice();
    next.push(goal);
    AppRepository.state.goals = next;
    AppRepository.persist();
  }

  static toggleGoal(id: string): void {
    const next: WeeklyGoal[] = [];
    const current = AppRepository.goals();
    for (let i = 0; i < current.length; i++) {
      const item = current[i];
      if (item.id === id) {
        next.push({
          id: item.id,
          title: item.title,
          done: !item.done,
          weekKey: item.weekKey
        });
      } else {
        next.push(item);
      }
    }
    AppRepository.state.goals = next;
    AppRepository.persist();
  }

  static deleteGoal(id: string): void {
    AppRepository.state.goals = AppRepository.goals().filter((goal: WeeklyGoal) => goal.id !== id);
    AppRepository.persist();
  }

  static addMilestone(title: string, date: string, status: MilestoneStatus): void {
    const item: Milestone = {
      id: AppRepository.newId('milestone'),
      title: title,
      date: date,
      status: status
    };
    const next = AppRepository.milestones().slice();
    next.push(item);
    AppRepository.state.milestones = next;
    AppRepository.persist();
  }

  static deleteMilestone(id: string): void {
    AppRepository.state.milestones = AppRepository.milestones().filter((item: Milestone) => item.id !== id);
    AppRepository.persist();
  }

  static cycleMilestoneStatus(id: string): void {
    const next: Milestone[] = [];
    const current = AppRepository.milestones();
    for (let i = 0; i < current.length; i++) {
      const item = current[i];
      if (item.id === id) {
        let status = MilestoneStatus.NOT_STARTED;
        if (item.status === MilestoneStatus.NOT_STARTED) {
          status = MilestoneStatus.IN_PROGRESS;
        } else if (item.status === MilestoneStatus.IN_PROGRESS) {
          status = MilestoneStatus.COMPLETED;
        }
        next.push({
          id: item.id,
          title: item.title,
          date: item.date,
          status: status
        });
      } else {
        next.push(item);
      }
    }
    AppRepository.state.milestones = next;
    AppRepository.persist();
  }

  static addSchedule(title: string, startTime: string, endTime: string, category: FocusCategory,
    date: string): void {
    const item: ScheduleItem = {
      id: AppRepository.newId('schedule'),
      title: title,
      date: date,
      startTime: startTime,
      endTime: endTime,
      category: category,
      done: false
    };
    const next = AppRepository.schedules().slice();
    next.push(item);
    AppRepository.state.schedules = next;
    AppRepository.persist();
  }

  static toggleSchedule(id: string): void {
    const next: ScheduleItem[] = [];
    const current = AppRepository.schedules();
    for (let i = 0; i < current.length; i++) {
      const item = current[i];
      if (item.id === id) {
        next.push({
          id: item.id,
          title: item.title,
          date: item.date,
          startTime: item.startTime,
          endTime: item.endTime,
          category: item.category,
          done: !item.done
        });
      } else {
        next.push(item);
      }
    }
    AppRepository.state.schedules = next;
    AppRepository.persist();
  }

  static deleteSchedule(id: string): void {
    AppRepository.state.schedules =
      AppRepository.schedules().filter((item: ScheduleItem) => item.id !== id);
    AppRepository.persist();
  }

  private static newId(prefix: string): string {
    return `${prefix}_${Date.now().toString(36)}_${Math.floor(Math.random() * 10000).toString(36)}`;
  }
}
