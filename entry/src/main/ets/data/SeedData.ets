/**
 * 首次启动的演示数据。正式版可替换为云端同步或导入。
 */
import { DateUtil } from '../common/DateUtil';
import {
  FocusCategory,
  Literature,
  LiteratureLanguage,
  Milestone,
  MilestoneStatus,
  Note,
  NoteCategory,
  ScheduleItem,
  Task,
  Topic,
  TopicStatus,
  UserProfile,
  WeeklyFocus,
  WeeklyGoal
} from '../model/Models';

export class SeedData {
  static topics(): Topic[] {
    return [
      {
        id: 'topic_phd',
        title: '博士论文：序列模型研究',
        description: '围绕长序列建模、注意力机制与小样本泛化能力，完成博士论文的主体实验与写作。',
        nextStep: '补充第四章误差分析，并整理对比实验图表',
        status: TopicStatus.ACTIVE,
        progress: 48,
        startDate: '2026-09-12',
        taskCount: 12,
        noteCount: 26
      },
      {
        id: 'topic_data',
        title: '实验数据采集与分析',
        description: '完成三组公开数据集的清洗、标注与统计检验，为论文实验章节提供可复现的数据基础。',
        nextStep: '完成第二组数据的异常值复核',
        status: TopicStatus.ACTIVE,
        progress: 72,
        startDate: '2026-10-08',
        taskCount: 8,
        noteCount: 14
      },
      {
        id: 'topic_survey',
        title: '综述文献整理',
        description: '系统梳理小样本学习与注意力机制相关文献，形成综述初稿与引用网络。',
        nextStep: '补充 2024 年后的代表性工作',
        status: TopicStatus.PAUSED,
        progress: 31,
        startDate: '2026-08-21',
        taskCount: 6,
        noteCount: 9
      },
      {
        id: 'topic_attention',
        title: '小样本注意力机制',
        description: '验证小样本条件下注意力模块的稳定增益，记录消融实验与失败案例。',
        nextStep: '复现基线模型，固定随机种子',
        status: TopicStatus.ACTIVE,
        progress: 18,
        startDate: '2026-11-15',
        taskCount: 5,
        noteCount: 7
      }
    ];
  }

  static tasks(): Task[] {
    const today = DateUtil.todayKey();
    const tomorrow = DateUtil.dateKey(DateUtil.addDays(new Date(), 1));
    return [
      {
        id: 'task_proposal',
        title: '完成开题报告初稿',
        done: false,
        dueDate: today,
        topicId: 'topic_phd',
        category: FocusCategory.WRITING,
        estimatedMinutes: 90
      },
      {
        id: 'task_data',
        title: '整理实验数据',
        done: false,
        dueDate: today,
        topicId: 'topic_data',
        category: FocusCategory.EXPERIMENT,
        estimatedMinutes: 60
      },
      {
        id: 'task_read',
        title: '阅读文献两篇',
        done: false,
        dueDate: today,
        topicId: 'topic_survey',
        category: FocusCategory.READING,
        estimatedMinutes: 60
      },
      {
        id: 'task_note',
        title: '记录研究笔记',
        done: false,
        dueDate: today,
        topicId: 'topic_phd',
        category: FocusCategory.THINKING,
        estimatedMinutes: 20
      },
      {
        id: 'task_reproduce',
        title: '复现基线实验',
        done: false,
        dueDate: tomorrow,
        topicId: 'topic_attention',
        category: FocusCategory.EXPERIMENT,
        estimatedMinutes: 120
      }
    ];
  }

  static literature(): Literature[] {
    const now = Date.now();
    return [
      {
        id: 'lit_attention',
        title: 'Attention Is All You Need',
        authors: 'Vaswani et al.',
        year: 2017,
        language: LiteratureLanguage.EN,
        progress: 60,
        tags: ['深度学习', '注意力机制'],
        abstract: '提出完全基于注意力机制的 Transformer 架构，摒弃循环与卷积结构，在机器翻译任务上取得更好的并行效率与效果。',
        starred: true,
        addedAt: new Date(now - 9 * 24 * 3600 * 1000).toISOString()
      },
      {
        id: 'lit_dl',
        title: 'Deep Learning',
        authors: 'Goodfellow et al.',
        year: 2016,
        language: LiteratureLanguage.EN,
        progress: 32,
        tags: ['机器学习', '基础理论'],
        abstract: '系统介绍深度学习的基础数学、核心模型与训练方法，是理解表示学习与神经网络的重要参考书。',
        starred: false,
        addedAt: new Date(now - 21 * 24 * 3600 * 1000).toISOString()
      },
      {
        id: 'lit_method',
        title: '科学方法论：从问题到结论',
        authors: '李明',
        year: 2024,
        language: LiteratureLanguage.ZH,
        progress: 100,
        tags: ['研究方法', '综述'],
        abstract: '从研究问题的提出、变量控制、实验设计到结论表达，梳理可复用的科研工作流程与常见误区。',
        starred: false,
        addedAt: new Date(now - 6 * 24 * 3600 * 1000).toISOString()
      },
      {
        id: 'lit_fewshot',
        title: '小样本学习中的注意力机制',
        authors: '周远等',
        year: 2023,
        language: LiteratureLanguage.ZH,
        progress: 0,
        tags: ['小样本', '注意力机制'],
        abstract: '综述小样本场景下注意力机制的典型结构与训练策略，并讨论其在跨域任务中的稳定性问题。',
        starred: true,
        addedAt: new Date(now - 2 * 24 * 3600 * 1000).toISOString()
      },
      {
        id: 'lit_survey',
        title: 'A Survey on Few-Shot Learning',
        authors: 'Wang et al.',
        year: 2020,
        language: LiteratureLanguage.EN,
        progress: 0,
        tags: ['小样本', '综述'],
        abstract: '从数据、模型与算法三个视角总结小样本学习的研究进展，并给出统一的实验比较框架。',
        starred: false,
        addedAt: new Date(now - 1 * 24 * 3600 * 1000).toISOString()
      }
    ];
  }

  static notes(): Note[] {
    const now = Date.now();
    return [
      {
        id: 'note_variable',
        title: '实验变量控制思路',
        content: '自变量为模型输入长度，控制变量包括学习率、batch size 和数据归一化方式。下一步需要固定随机种子，并对每组实验重复三次，记录均值与方差。',
        tags: ['方法', '实验'],
        category: NoteCategory.METHOD,
        updatedAt: new Date(now - 2 * 3600 * 1000).toISOString(),
        pinned: true
      },
      {
        id: 'note_structure',
        title: '论文结构调整建议',
        content: '第三章增加对比实验，第四章补充误差分析，第五章突出迁移价值。摘要最后再写，先把每条结论对应的证据链补齐。',
        tags: ['写作', '论文'],
        category: NoteCategory.IDEA,
        updatedAt: new Date(now - 26 * 3600 * 1000).toISOString(),
        pinned: false
      },
      {
        id: 'note_hypothesis',
        title: '待验证假设',
        content: '小样本条件下，注意力机制是否仍保持稳定增益？需要区分“数据量减少”和“类别分布偏移”两种情形，分别设计消融实验。',
        tags: ['待验证', '假设'],
        category: NoteCategory.VERIFY,
        updatedAt: new Date(now - 3 * 24 * 3600 * 1000).toISOString(),
        pinned: false
      },
      {
        id: 'note_lr',
        title: '实验记录：学习率消融',
        content: '学习率 1e-4 时验证集波动明显，3e-5 更稳定但收敛偏慢。暂定主实验使用 3e-5，并在附录报告两组曲线。',
        tags: ['结果', '实验'],
        category: NoteCategory.RESULT,
        updatedAt: new Date(now - 7 * 3600 * 1000).toISOString(),
        pinned: false
      }
    ];
  }

  static goals(): WeeklyGoal[] {
    const weekKey = DateUtil.dateKey(DateUtil.startOfWeek(new Date()));
    return [
      { id: 'goal_exp', title: '完成实验结果整理', done: true, weekKey: weekKey },
      { id: 'goal_writing', title: '提交论文第四章初稿', done: false, weekKey: weekKey },
      { id: 'goal_read', title: '阅读文献三篇', done: true, weekKey: weekKey }
    ];
  }

  static schedules(): ScheduleItem[] {
    const today = DateUtil.todayKey();
    return [
      {
        id: 'schedule_read',
        title: '文献阅读',
        date: today,
        startTime: '09:00',
        endTime: '10:30',
        category: FocusCategory.READING,
        done: true
      },
      {
        id: 'schedule_data',
        title: '数据整理',
        date: today,
        startTime: '11:00',
        endTime: '12:00',
        category: FocusCategory.EXPERIMENT,
        done: true
      },
      {
        id: 'schedule_write',
        title: '论文写作',
        date: today,
        startTime: '14:00',
        endTime: '16:00',
        category: FocusCategory.WRITING,
        done: false
      },
      {
        id: 'schedule_review',
        title: '研究复盘',
        date: today,
        startTime: '20:00',
        endTime: '21:00',
        category: FocusCategory.THINKING,
        done: false
      }
    ];
  }

  static milestones(): Milestone[] {
    return [
      { id: 'ms_proposal', title: '开题报告', date: '2026-03-20', status: MilestoneStatus.COMPLETED },
      { id: 'ms_design', title: '实验设计', date: '2026-11-30', status: MilestoneStatus.IN_PROGRESS },
      { id: 'ms_draft', title: '论文初稿', date: '2027-03-15', status: MilestoneStatus.NOT_STARTED }
    ];
  }

  static focus(): WeeklyFocus[] {
    return [
      { category: FocusCategory.READING, minutes: 210 },
      { category: FocusCategory.WRITING, minutes: 168 },
      { category: FocusCategory.EXPERIMENT, minutes: 132 },
      { category: FocusCategory.THINKING, minutes: 90 }
    ];
  }

  static profile(): UserProfile {
    return {
      name: '',
      school: '',
      major: '',
      degree: '',
      research: ''
    };
  }
}
