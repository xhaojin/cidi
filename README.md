# 次第 · 硕博科研管理

面向硕士、博士研究生的**科研规划与知识管理** HarmonyOS 应用。名字取“次第”之意：把长期研究拆成阶段，把阶段落进今天，按顺序推进。

![次第应用图标](entry/src/main/resources/base/media/startIcon.png)

## 已实现

- **首页**：问候与今日日期、本周目标进度、四项科研指标、今日任务勾选、本周时间分布环图、下一里程碑。
- **课题**：全部 / 进行中 / 已完成 / 已暂停筛选，课题卡片、进度、下一步、任务与笔记计数，新建课题，课题详情与进度滑杆。
- **文献库**：标题 / 作者 / 标签搜索，英文 / 中文 / 重点 / 已读 / 未读筛选，阅读进度、收藏、添加文献、文献详情。
- **研究笔记**：关键词搜索，按想法 / 方法 / 结果 / 待验证筛选，置顶、删除、编辑，新建笔记。
- **规划**：7 日日期条、本周目标、某日时间安排、阶段里程碑，添加目标与安排。
- **我的**：个人资料编辑（姓名、学校、专业、身份阶段、研究方向）、研究统计、导出/导入 JSON 数据备份、清空全部数据；隐私声明使用华为应用市场隐私托管，应用内不再预置隐私/协议页。
- **数据层**：本地优先，Preferences 持久化；所有写操作统一走 `AppRepository`，页面只订阅 `AppStorage`。
- **设计系统**：统一 8pt 间距、色板、字号、圆角；提供浅色与深色资源；页面最大宽度 760vp，兼容平板。
- **资源文件**：应用图标、启动图、20+ 个 SVG 图标。

## 技术栈

| 项目 | 说明                                           |
| --- |----------------------------------------------|
| 系统 | HarmonyOS 5.0.0 / API 12（项目当前配置）             |
| 语言 | ArkTS                                        |
| UI | ArkUI 声明式开发                                  |
| 路由 | `Navigation` + `NavDestination`，一级页面用 `Tabs` |
| 状态 | `@ObservedV2 @Trace @Local` + `AppStorageV2` |
| 持久化 | `@kit.ArkData` Preferences（本地 JSON 快照）       |
| 系统能力 | 系统文件选择器、JSON 数据导出/导入、Toast、AlertDialog       |

## 目录结构

```text
cidi/
├─ AppScope/                         # 应用级配置、名称、图标
├─ entry/
│  ├─ src/main/
│  │  ├─ ets/
│  │  │  ├─ entryability/            # UIAbility，启动时注入数据仓库
│  │  │  ├─ common/                  # 设计令牌、日期工具
│  │  │  ├─ model/                   # 领域模型、枚举、路由常量
│  │  │  ├─ data/                    # SeedData + AppRepository
│  │  │  ├─ components/              # 通用 UI、Canvas 环图
│  │  │  ├─ view/                    # 5 个一级 Tab 页面
│  │  │  └─ pages/                   # 根容器与 4 个二级页面
│  │  ├─ resources/
│  │  │  ├─ base/element/            # 颜色、字符串、字号
│  │  │  ├─ dark/element/            # 深色色板
│  │  │  └─ base/media/              # 图标、应用图标、启动图
│  │  └─ module.json5
│  └─ build/default/outputs/default/ # HAP 构建产物
├─ store/                            # 应用市场图标、手机/平板截图
├─ build-profile.json5
└─ hvigorfile.ts
```

## 运行

### DevEco Studio

1. 使用 DevEco Studio 6.1.0 或更高版本打开项目根目录。
2. 等待 Sync 完成，连接真机或启动模拟器。
3. 点击 Run。首次启动会自动写入演示数据，后续读写本地 Preferences。

## 数据与状态设计

```text
UI (@Local)
      │ 读
      ▼
AppStorageV2  ──────►  AppRepository  ──────►  Preferences
      ▲                    │
      └──── 写后替换数组 ───┘
```

- 启动时 `EntryAbility.onCreate` 先同步注入种子数据，再异步恢复本地快照，保证首帧不空白。
- 页面不直接操作数组，所有修改通过 `AppRepository` 的语义方法完成。
- 数据快照以 JSON 存储，便于后续迁移到关系型数据库、云同步或文件导入导出。
- 目前演示数据固定为 `SeedData`，正式版应增加首次启动引导与真实用户资料编辑。

## 设计说明

- 主色：`#2454D6`（次第蓝）；成功、警告、危险只用于语义状态。
- 页面背景 `#F5F6FA`，卡片纯白、1px 边框、22–28vp 圆角，弱阴影。
- 中文正文 13–15fp，标题 18–30fp；行高优先于字重堆叠。
- 日程、里程碑使用时间轴而非拥挤的迷你月历；7 日日期条保证 44vp 触控区域。
- 图表、标签、状态均同时使用文字与颜色，不依赖单一颜色传达信息。