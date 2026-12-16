/**
 * 周报数据聚合与 PPTX 导出。
 * 所有数据只在本机处理：读取 AppRepository → 填充本地 PPTX 模板 → 写入用户选择的文件。
 */
import { common } from '@kit.AbilityKit';
import { zlib } from '@kit.BasicServicesKit';
import { fileIo as fs, picker } from '@kit.CoreFileKit';
import { DateUtil } from '../common/DateUtil';
import { AppRepository } from './AppRepository';
import {
  Literature,
  ModelLabels,
  Note,
  ScheduleItem,
  Task,
  TopicStatus
} from '../model/Models';

export interface WeeklyReportData {
  weekRange: string;
  generatedDate: string;
  userName: string;
  issues: string;
  doneTaskCount: number;
  focusHours: string;
  activeTopicCount: number;
  readLiteratureCount: number;
  goals: string[];
  doneItems: string[];
  topics: string[];
  literature: string[];
  notes: string[];
  next: string[];
}

export class WeeklyReportService {
  private static fill(values: string[], count: number, fallback: string): string[] {
    const result: string[] = [];
    for (let i = 0; i < count; i++) {
      result.push(i < values.length ? values[i] : fallback);
    }
    return result;
  }

  static build(issues: string): WeeklyReportData {
    const start = DateUtil.startOfWeek(new Date());
    const end = DateUtil.addDays(start, 6);
    const weekRange = `${DateUtil.monthDayNumeric(start)} – ${DateUtil.monthDayNumeric(end)}`;
    const name = AppRepository.profile().name.trim().length > 0 ? AppRepository.profile().name.trim() : '研究者';

    const doneTasks = AppRepository.tasks().filter((task: Task) =>
      task.done && DateUtil.isInCurrentWeek(task.dueDate));
    const doneSchedules = AppRepository.schedules().filter((item: ScheduleItem) =>
      item.done && DateUtil.isInCurrentWeek(item.date));
    const doneItems: string[] = [];
    for (let i = 0; i < doneTasks.length; i++) {
      doneItems.push(`✓ 完成任务：${doneTasks[i].title}`);
    }
    for (let i = 0; i < doneSchedules.length; i++) {
      const item = doneSchedules[i];
      doneItems.push(`✓ 日程：${item.title}（${DateUtil.durationMinutes(item.startTime, item.endTime)} 分钟）`);
    }

    const goals: string[] = [];
    const currentWeek = DateUtil.weekStartKey();
    for (let i = 0; i < AppRepository.goals().length; i++) {
      const goal = AppRepository.goals()[i];
      if (goal.weekKey === currentWeek) {
        goals.push(`${goal.done ? '✓' : '○'} ${goal.title}`);
      }
    }

    const topics: string[] = [];
    for (let i = 0; i < AppRepository.topics().length; i++) {
      const topic = AppRepository.topics()[i];
      if (topic.status !== TopicStatus.COMPLETED) {
        topics.push(`${topic.title}｜${topic.progress}%｜下一步：${topic.nextStep}`);
      }
    }

    const literature: string[] = [];
    for (let i = 0; i < AppRepository.literature().length; i++) {
      const item: Literature = AppRepository.literature()[i];
      literature.push(`${item.title}｜${item.progress}%${item.progress >= 100 ? ' · 已读完' : ''}`);
    }

    const sortedNotes = AppRepository.notes().slice().sort((a: Note, b: Note) => {
      return b.updatedAt.localeCompare(a.updatedAt);
    });
    const notes: string[] = [];
    for (let i = 0; i < sortedNotes.length; i++) {
      const note = sortedNotes[i];
      notes.push(`${note.title}｜${ModelLabels.noteCategory(note.category)}`);
    }

    const next: string[] = [];
    for (let i = 0; i < AppRepository.tasks().length; i++) {
      const task = AppRepository.tasks()[i];
      if (!task.done) {
        next.push(`○ ${task.title}（${task.dueDate}）`);
      }
    }

    let doneTaskCount = 0;
    for (let i = 0; i < doneTasks.length; i++) {
      doneTaskCount++;
    }
    let activeTopicCount = 0;
    for (let i = 0; i < AppRepository.topics().length; i++) {
      if (AppRepository.topics()[i].status === TopicStatus.ACTIVE) {
        activeTopicCount++;
      }
    }
    let readLiteratureCount = 0;
    for (let i = 0; i < AppRepository.literature().length; i++) {
      if (AppRepository.literature()[i].progress >= 100) {
        readLiteratureCount++;
      }
    }

    return {
      weekRange: weekRange,
      generatedDate: DateUtil.fullDate(new Date()),
      userName: name,
      issues: issues.trim().length > 0 ? issues.trim() : '暂无需要导师支持的问题。',
      doneTaskCount: doneTaskCount,
      focusHours: `${Math.round(AppRepository.totalFocusMinutes() / 60 * 10) / 10}`,
      activeTopicCount: activeTopicCount,
      readLiteratureCount: readLiteratureCount,
      goals: WeeklyReportService.fill(goals, 3, '—'),
      doneItems: WeeklyReportService.fill(doneItems, 6, '—'),
      topics: WeeklyReportService.fill(topics, 4, '—'),
      literature: WeeklyReportService.fill(literature, 3, '—'),
      notes: WeeklyReportService.fill(notes, 3, '—'),
      next: WeeklyReportService.fill(next, 4, '—')
    };
  }

  private static esc(value: string): string {
    return value
      .replace(/&/g, '&amp;')
      .replace(/</g, '&lt;')
      .replace(/>/g, '&gt;')
      .replace(/"/g, '&quot;')
      .replace(/'/g, '&apos;')
      .replace(/\r?\n/g, '；');
  }

  private static replacements(data: WeeklyReportData): string[][] {
    const result: string[][] = [
      ['{{WEEK_RANGE}}', data.weekRange],
      ['{{GENERATED_DATE}}', data.generatedDate],
      ['{{USER_NAME}}', data.userName],
      ['{{ISSUES}}', data.issues],
      ['{{DONE_TASK_COUNT}}', `${data.doneTaskCount}`],
      ['{{FOCUS_HOURS}}', data.focusHours],
      ['{{ACTIVE_TOPIC_COUNT}}', `${data.activeTopicCount}`],
      ['{{READ_LITERATURE_COUNT}}', `${data.readLiteratureCount}`]
    ];
    for (let i = 0; i < 3; i++) {
      result.push([`{{GOAL_${i + 1}}}`, data.goals[i]]);
    }
    for (let i = 0; i < 6; i++) {
      result.push([`{{DONE_${i + 1}}}`, data.doneItems[i]]);
    }
    for (let i = 0; i < 4; i++) {
      result.push([`{{TOPIC_${i + 1}}}`, data.topics[i]]);
    }
    for (let i = 0; i < 3; i++) {
      result.push([`{{LIT_${i + 1}}}`, data.literature[i]]);
      result.push([`{{NOTE_${i + 1}}}`, data.notes[i]]);
    }
    for (let i = 0; i < 4; i++) {
      result.push([`{{NEXT_${i + 1}}}`, data.next[i]]);
    }
    return result;
  }

  private static writeText(path: string, text: string): void {
    const file = fs.openSync(path, fs.OpenMode.WRITE_ONLY | fs.OpenMode.CREATE | fs.OpenMode.TRUNC);
    fs.writeSync(file.fd, text);
    fs.closeSync(file);
  }

  private static writeBinary(path: string, data: Uint8Array): void {
    const file = fs.openSync(path, fs.OpenMode.WRITE_ONLY | fs.OpenMode.CREATE | fs.OpenMode.TRUNC);
    fs.writeSync(file.fd, data.buffer);
    fs.closeSync(file);
  }

  private static async writeToUri(sourcePath: string, uri: string): Promise<void> {
    const source = fs.openSync(sourcePath, fs.OpenMode.READ_ONLY);
    const stat = fs.statSync(source.fd);
    const buffer = new ArrayBuffer(stat.size);
    fs.readSync(source.fd, buffer);
    fs.closeSync(source);
    const target = fs.openSync(uri, fs.OpenMode.READ_WRITE | fs.OpenMode.CREATE | fs.OpenMode.TRUNC);
    fs.writeSync(target.fd, buffer);
    fs.closeSync(target);
  }

  /**
   * 生成临时 PPTX，返回其沙箱路径。
   */
  static async buildPptx(context: common.UIAbilityContext, data: WeeklyReportData): Promise<string> {
    const root = `${context.cacheDir}/report_${Date.now()}`;
    const unzipped = `${root}/unzipped`;
    fs.mkdirSync(unzipped, true);
    const templateZip = `${root}/template.zip`;
    const raw = await context.resourceManager.getRawFileContent('weekly_report_template.pptx');
    WeeklyReportService.writeBinary(templateZip, raw);
    await zlib.decompressFile(templateZip, unzipped, {});
    const replacements = WeeklyReportService.replacements(data);
    for (let i = 0; i < 6; i++) {
      const slidePath = `${unzipped}/ppt/slides/slide${i + 1}.xml`;
      let xml = fs.readTextSync(slidePath);
      for (let j = 0; j < replacements.length; j++) {
        xml = xml.split(replacements[j][0]).join(WeeklyReportService.esc(replacements[j][1]));
      }
      WeeklyReportService.writeText(slidePath, xml);
    }
    const outputZip = `${root}/report.zip`;
    await zlib.compressFile(unzipped, outputZip, {});
    return outputZip;
  }

  /**
   * 选择保存位置并导出 PPTX。
   */
  static async export(context: common.UIAbilityContext, data: WeeklyReportData): Promise<string> {
    const tempZip = await WeeklyReportService.buildPptx(context, data);
    const documentPicker = new picker.DocumentViewPicker(context);
    const options = new picker.DocumentSaveOptions();
    const fileName = `次第组会汇报-${DateUtil.todayKey()}.pptx`;
    options.newFileNames = [fileName];
    options.fileSuffixChoices = ['PPTX 演示文稿|.pptx'];
    const uris = await documentPicker.save(options);
    if (uris.length === 0) {
      return '';
    }
    await WeeklyReportService.writeToUri(tempZip, uris[0]);
    return fileName;
  }
}
