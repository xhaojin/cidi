# 次第 · 硕博科研管理

面向硕士、博士研究生的**科研规划与知识管理** HarmonyOS 应用。名字取“次第”之意：把长期研究拆成阶段，把阶段落进今天，按顺序推进。

> 本项目是基于 5 张参考界面重新设计的**原创实现**，不是参考图的逐像素复刻。代码中的配色、图标、组件、文案与信息架构均为项目自有，参考图仅用于理解使用场景。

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
- **原创资产**：应用图标、启动图、20+ 个 SVG 图标。

## 技术栈

| 项目 | 说明 |
| --- | --- |
| 系统 | HarmonyOS 6.1 / API 26（项目当前配置） |
| 语言 | ArkTS |
| UI | ArkUI 声明式开发 |
| 路由 | `Navigation` + `NavDestination`，一级页面用 `Tabs` |
| 状态 | `@StorageLink` + `AppStorage` |
| 持久化 | `@kit.ArkData` Preferences（本地 JSON 快照） |
| 系统能力 | 系统文件选择器、JSON 数据导出/导入、Toast、AlertDialog |
| 测试依赖 | Hypium / Hamock（模板自带，尚未编写业务测试） |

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
├─ dist/                             # 正式上架 .app（已被 .gitignore 忽略）
├─ store/                            # 应用市场图标、手机/平板截图
├─ docs/
│  ├─ 正式上架包说明.md
│  ├─ 隐私政策.md
│  ├─ 用户协议.md
│  ├─ 应用介绍.md
│  ├─ 功能测试报告.md
│  ├─ 上架与软著清单.md
│  ├─ 次第用户使用手册.docx
│  └─ 次第用户使用手册.pdf
├─ build-profile.json5
└─ hvigorfile.ts
```

## 运行

### DevEco Studio

1. 使用 DevEco Studio 26.0 或更高版本打开项目根目录。
2. 等待 Sync 完成，连接真机或启动模拟器。
3. 点击 Run。首次启动会自动写入演示数据，后续读写本地 Preferences。

### 命令行构建（Windows，按本机路径调整）

```powershell
$env:DEVECO_SDK_HOME = "D:\software\DevEco Studio\sdk"
$env:JAVA_HOME = "D:\software\DevEco Studio\jbr"
$env:PATH = "$env:JAVA_HOME\bin;$env:PATH"

& "D:\software\DevEco Studio\tools\node\node.exe" `
  "D:\software\DevEco Studio\tools\hvigor\hvigor\bin\hvigor.js" `
  --mode module -p product=default assembleHap --no-daemon
```

当前正式包（2026-12-05）：

```text
BUILD SUCCESSFUL
dist/cidi-1.0.0-release.app
SHA256: FBF68466409D63F130F8EA218DE144B0821D4A6E758C4A9342A5617F58DB01E2
Profile type: release
```

> 使用正式发布证书与 Release Profile 签名，可直接上传华为应用市场。详细说明见 [正式上架包说明](docs/正式上架包说明.md)。
>
> 仓库中的 `build-profile.json5` 只保留无签名的模板；发布证书、Profile 与口令仅保存在本地（默认 `D:\上架应用密钥`），不入库。重新构建 release 包前需在本地恢复签名配置。

## 文档与测试

- [正式上架包说明](docs/正式上架包说明.md)
- [用户手册（DOCX）](docs/次第用户使用手册.docx)
- [用户手册（PDF）](docs/次第用户使用手册.pdf)
- [隐私政策](docs/隐私政策.md)
- [用户协议](docs/用户协议.md)
- [应用介绍](docs/应用介绍.md)
- [真机功能测试报告](docs/功能测试报告.md)
- [上架与软著清单](docs/上架与软著清单.md)

## 数据与状态设计

```text
UI (@StorageLink)
      │ 读
      ▼
AppStorage  ──────►  AppRepository  ──────►  Preferences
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

## 上线前必须替换 / 确认

1. **包名**：当前为 `com.jinxianhao.cidi`，已与发布证书、Release Profile 绑定。如修改包名，必须同步更新 AGC 应用与签名 Profile。
2. **签名**：已配置正式发布证书与 Release Profile；私钥和密码不要提交到公开仓库。
3. **名称与商标**：确认“次第”在应用市场与第 9 / 42 类商标中可用。
4. **隐私政策 / 用户协议**：AGC 已选择“隐私托管”；用 [隐私政策](docs/隐私政策.md) 与 [用户协议](docs/用户协议.md) 的内容在协议服务中填写，应用内不预置隐私页或弹窗。
5. **演示研究数据**：首次启动仍保留演示课题、文献与笔记，个人资料为空；上线前可按需清空，或改为首次启动引导。
6. **备案**：按应用分发地区要求完成 APP 备案、软著登记等合规事项。
7. **发布构建**：开启 release 混淆前先完整回归；当前 `obfuscation.enable` 为 `false`。

详细清单见 [上架与软著清单](docs/上架与软著清单.md)，真机验证结果见 [功能测试报告](docs/功能测试报告.md)。

## 后续迭代建议

- 将课题进度改为由“里程碑 + 任务”自动汇总，避免手填百分比与任务脱节。
- 增加月历视图、日程冲突检测、提醒通知、重复任务。
- 文献接入 DOI / arXiv 元数据解析与 BibTeX 导入。
- 笔记与课题、文献建立双向关联；增加全局搜索。
- 增加真实的数据导出 / 导入（文件选择器）与可选云同步。
- 增加单元测试、UI 测试、无障碍测试与深色模式截图回归。
