/**
 * 本地优先的数据仓库。
 * UI 通过 AppStorage 订阅数组，所有写操作统一经过这里并持久化到 Preferences。
 * 后续接入云同步时，只需替换 Repository 实现，页面无需改动。
 */
import { common } from '@kit.AbilityKit';
import { preferences } from '@kit.ArkData';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { DateUtil } from '../common/DateUtil';
import { SeedData } from './SeedData';
import {
  FocusCategory,
  FocusSlice,
  Literature,
  LiteratureLanguage,
  Milestone,
  Note,
  NoteCategory,
  PersistedState,
  ScheduleItem,
  Task,
  Topic,
  TopicStatus,
  UserProfile,
  WeeklyFocus,
  WeeklyGoal
} from '../model/Models';

const DOMAIN: number = 0x0001;
const TAG: string = 'CidiRepository';
const STORE_NAME: string = 'cidi_preferences';
const SNAPSHOT_KEY: string = 'snapshot_v1';

export class StoreKeys {
  static readonly TOPICS: string = 'cidi_topics';
  static readonly TASKS: string = 'cidi_tasks';
  static readonly LITERATURE: string = 'cidi_literature';
  static readonly NOTES: string = 'cidi_notes';
  static readonly GOALS: string = 'cidi_goals';
  static readonly SCHEDULES: string = 'cidi_schedules';
  static readonly MILESTONES: string = 'cidi_milestones';
  static readonly FOCUS: string = 'cidi_focus';
  static readonly PROFILE: string = 'cidi_profile';
  static readonly READY: string = 'cidi_ready';
}

export class AppRepository {
  private static context: common.UIAbilityContext | null = null;

  static bootstrap(context: common.UIAbilityContext): void {
    AppRepository.context = context;
    AppRepository.seedIfEmpty();
    AppRepository.restore();
  }

  private static seedIfEmpty(): void {
    if (AppStorage.get<Topic[]>(StoreKeys.TOPICS) === undefined) {
      AppRepository.applySeed();
    }
    AppStorage.setOrCreate<boolean>(StoreKeys.READY, true);
  }

  private static applySeed(): void {
    AppRepository.write<Topic[]>(StoreKeys.TOPICS, SeedData.topics());
    AppRepository.write<Task[]>(StoreKeys.TASKS, SeedData.tasks());
    AppRepository.write<Literature[]>(StoreKeys.LITERATURE, SeedData.literature());
    AppRepository.write<Note[]>(StoreKeys.NOTES, SeedData.notes());
    AppRepository.write<WeeklyGoal[]>(StoreKeys.GOALS, SeedData.goals());
    AppRepository.write<ScheduleItem[]>(StoreKeys.SCHEDULES, SeedData.schedules());
    AppStorage.setOrCreate<Milestone[]>(StoreKeys.MILESTONES, SeedData.milestones());
    AppRepository.write<WeeklyFocus[]>(StoreKeys.FOCUS, SeedData.focus());
    AppStorage.setOrCreate<UserProfile>(StoreKeys.PROFILE, SeedData.profile());
  }

  private static async restore(): Promise<void> {
    if (AppRepository.context === null) {
      return;
    }
    try {
      const store = await preferences.getPreferences(AppRepository.context, STORE_NAME);
      const raw = await store.get(SNAPSHOT_KEY, '') as string;
      if (raw.length === 0) {
        return;
      }
      const state = JSON.parse(raw) as PersistedState;
      AppRepository.applySnapshot(state);
      hilog.info(DOMAIN, TAG, 'Snapshot restored.');
    } catch (error) {
      hilog.error(DOMAIN, TAG, 'Restore failed: %{public}s', JSON.stringify(error));
    }
  }

  private static applySnapshot(state: PersistedState): void {
    if (state.topics !== undefined) {
      AppRepository.write<Topic[]>(StoreKeys.TOPICS, state.topics);
    }
    if (state.tasks !== undefined) {
      AppRepository.write<Task[]>(StoreKeys.TASKS, state.tasks);
    }
    if (state.literature !== undefined) {
      AppRepository.write<Literature[]>(StoreKeys.LITERATURE, state.literature);
    }
    if (state.notes !== undefined) {
      AppRepository.write<Note[]>(StoreKeys.NOTES, state.notes);
    }
    if (state.goals !== undefined) {
      AppRepository.write<WeeklyGoal[]>(StoreKeys.GOALS, state.goals);
    }
    if (state.schedules !== undefined) {
      AppRepository.write<ScheduleItem[]>(StoreKeys.SCHEDULES, state.schedules);
    }
    if (state.milestones !== undefined) {
      AppStorage.setOrCreate<Milestone[]>(StoreKeys.MILESTONES, state.milestones);
    }
    if (state.focus !== undefined) {
      AppRepository.write<WeeklyFocus[]>(StoreKeys.FOCUS, state.focus);
    }
    if (state.profile !== undefined) {
      AppStorage.setOrCreate<UserProfile>(StoreKeys.PROFILE, state.profile);
    }
  }

  private static snapshot(): PersistedState {
    return {
      version: 1,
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
        // TODO: Implement error handling.
      }
    };
    save().catch((error: Error) => {
      hilog.error(DOMAIN, TAG, 'Persist failed: %{public}s', error.message);
    });
  }

  private static write<T>(key: string, value: T): void {
    AppStorage.setOrCreate<T>(key, value);
  }

  static topics(): Topic[] {
    return AppStorage.get<Topic[]>(StoreKeys.TOPICS) ?? [];
  }

  static tasks(): Task[] {
    return AppStorage.get<Task[]>(StoreKeys.TASKS) ?? [];
  }

  static literature(): Literature[] {
    return AppStorage.get<Literature[]>(StoreKeys.LITERATURE) ?? [];
  }

  static notes(): Note[] {
    return AppStorage.get<Note[]>(StoreKeys.NOTES) ?? [];
  }

  static goals(): WeeklyGoal[] {
    return AppStorage.get<WeeklyGoal[]>(StoreKeys.GOALS) ?? [];
  }

  static schedules(): ScheduleItem[] {
    return AppStorage.get<ScheduleItem[]>(StoreKeys.SCHEDULES) ?? [];
  }

  static milestones(): Milestone[] {
    return AppStorage.get<Milestone[]>(StoreKeys.MILESTONES) ?? [];
  }

  static focus(): WeeklyFocus[] {
    return AppStorage.get<WeeklyFocus[]>(StoreKeys.FOCUS) ?? [];
  }

  static profile(): UserProfile {
    return AppStorage.get<UserProfile>(StoreKeys.PROFILE) ?? SeedData.profile();
  }

  static updateProfile(profile: UserProfile): void {
    AppRepository.write<UserProfile>(StoreKeys.PROFILE, profile);
    AppRepository.persist();
  }

  static clearAllData(): void {
    AppRepository.write<Topic[]>(StoreKeys.TOPICS, []);
    AppRepository.write<Task[]>(StoreKeys.TASKS, []);
    AppRepository.write<Literature[]>(StoreKeys.LITERATURE, []);
    AppRepository.write<Note[]>(StoreKeys.NOTES, []);
    AppRepository.write<WeeklyGoal[]>(StoreKeys.GOALS, []);
    AppRepository.write<ScheduleItem[]>(StoreKeys.SCHEDULES, []);
    AppRepository.write<Milestone[]>(StoreKeys.MILESTONES, []);
    AppRepository.write<WeeklyFocus[]>(StoreKeys.FOCUS, []);
    const emptyProfile: UserProfile = {
      name: '',
      school: '',
      major: '',
      degree: '',
      research: ''
    };
    AppRepository.write<UserProfile>(StoreKeys.PROFILE, emptyProfile);
    AppRepository.persist();
  }

  static importFromJson(raw: string): boolean {
    try {
      const state = JSON.parse(raw) as PersistedState;
      if (state.version !== 1 || state.topics === undefined || state.tasks === undefined ||
        state.literature === undefined || state.notes === undefined || state.goals === undefined ||
        state.schedules === undefined || state.milestones === undefined || state.focus === undefined ||
        state.profile === undefined) {
        return false;
      }
      AppRepository.applySnapshot(state);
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
    AppRepository.write<Task[]>(StoreKeys.TASKS, next);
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
    AppRepository.write<Task[]>(StoreKeys.TASKS, next);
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
    AppRepository.write<Topic[]>(StoreKeys.TOPICS, next);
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
    AppRepository.write<Topic[]>(StoreKeys.TOPICS, next);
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
      addedAt: new Date().toISOString()
    };
    const next = AppRepository.literature().slice();
    next.unshift(item);
    AppRepository.write<Literature[]>(StoreKeys.LITERATURE, next);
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
          addedAt: item.addedAt
        });
      } else {
        next.push(item);
      }
    }
    AppRepository.write<Literature[]>(StoreKeys.LITERATURE, next);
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
          addedAt: item.addedAt
        });
      } else {
        next.push(item);
      }
    }
    AppRepository.write<Literature[]>(StoreKeys.LITERATURE, next);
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
    AppRepository.write<Note[]>(StoreKeys.NOTES, next);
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
    AppRepository.write<Note[]>(StoreKeys.NOTES, next);
    AppRepository.persist();
  }

  static deleteNote(id: string): void {
    const next = AppRepository.notes().filter((item: Note) => item.id !== id);
    AppRepository.write<Note[]>(StoreKeys.NOTES, next);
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
    AppRepository.write<WeeklyGoal[]>(StoreKeys.GOALS, next);
    AppRepository.persist();
  }

  static toggleGoal(id: string): void {
    const next: WeeklyGoal[] = [];
    const current = AppRepository.goals();
    for (let i = 0; i < current.length; i++) {
      const item = current[i];
      if (item.id === id) {
        next.push({ id: item.id, title: item.title, done: !item.done, weekKey: item.weekKey });
      } else {
        next.push(item);
      }
    }
    AppRepository.write<WeeklyGoal[]>(StoreKeys.GOALS, next);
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
    AppRepository.write<ScheduleItem[]>(StoreKeys.SCHEDULES, next);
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
    AppRepository.write<ScheduleItem[]>(StoreKeys.SCHEDULES, next);
    AppRepository.persist();
  }

  static async resetToSeed(): Promise<void> {
    AppRepository.applySeed();
    if (AppRepository.context === null) {
      return;
    }
    try {
      const store = await preferences.getPreferences(AppRepository.context, STORE_NAME);
      await store.delete(SNAPSHOT_KEY);
      await store.flush();
    } catch (error) {
      hilog.error(DOMAIN, TAG, 'Reset failed: %{public}s', JSON.stringify(error));
    }
  }

  private static newId(prefix: string): string {
    return `${prefix}_${Date.now().toString(36)}_${Math.floor(Math.random() * 10000).toString(36)}`;
  }
}
