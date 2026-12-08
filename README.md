# 康伴 HealthMate — 鸿蒙智慧运动健康助手

基于 **HarmonyOS NEXT + ArkTS/ArkUI** 原生开发的运动健康助手 App，集运动记录、饮食管理、健康数据看板、FormKit 服务卡片与 AI 健康建议于一体。

> 个人项目 · compatibleSdkVersion 5.0.5(API 17) · 状态管理 V2 · 全部数据来自真实来源（传感器采集 + 用户手动录入），无 Mock 数据

## 功能特性

- **首页看板**：Canvas 自绘环形进度（渐变+圆头+缓动动画）、本周运动趋势柱状图、饮水一键 +150ml、睡眠手动录入、目标完成度
- **运动模块**：跑步/步行/骑行计时计步（MET 热量估算）、运动历史列表
- **饮食模块**：27 种内置食物库、三餐记录与删除、每日摄入汇总
- **我的**：BMI/BMR（Mifflin-St Jeor）、每日目标设置、全局联动
- **服务卡片（FormKit）**：2x2 步数卡 + 2x4 看板卡（步数/饮水/饮食/运动/睡眠/距离六项指标），定时刷新 + 应用侧主动 `formProvider.updateForm` 推送，卡片点击 `postCardAction` 路由拉起对应功能页
- **AI 健康助手**：对话式 UI；接入 OpenAI 兼容协议 LLM（Key/地址/模型可配置），系统提示词注入当日真实数据；**无 Key 或请求失败自动降级**端侧规则引擎（关键词分类 + 阈值建议），离线可用
- **深浅色适配**：base/dark 双套资源色，Canvas 通过 resourceManager 运行时解析色值
- **合规**：隐私政策页 + 关于页，仅申请身体活动权限，数据全部本地存储、无云端上传

## 技术架构（MVVM）

```
entry/src/main/ets/
├── entryability/          EntryAbility（卡片路由参数解析）
├── entryformability/      EntryFormAbility（卡片生命周期）
├── common/
│   ├── constants/         AppConstants / AppColors（资源色）
│   ├── utils/             StepCounterService（计步双通道）/ CardUpdater / ColorResolver / DateUtils / PermissionUtil
│   └── RouteBridge.ets    Ability↔页面路由桥接
├── model/                 数据实体
├── net/                   AiService（LLM 封装+降级）/ RuleEngine
├── store/                 DbStore（RelationalStore 三表）/ SettingsStore（Preferences）
├── viewmodel/             Dashboard/Sport/Diet/Mine/Ai 单例 @ObservedV2 ViewModel
├── components/            RingProgress / WeekBarChart（Canvas 自绘）/ HealthMetricCard
├── pages/                 Index(Navigation+4Tabs) + NavDestination 路由页
└── widget/pages/          StepCard(2x2) / DashboardCard(2x4) ArkTS 卡片
```

**核心技术点**

| 类别 | 方案 |
|------|------|
| 架构 | MVVM 分层 + 状态管理 V2（@ObservedV2/@Trace/@Local/@Param/@Provider-@Consumer） |
| 路由 | Navigation + NavPathStack（替代 router），@Builder 路由表 |
| 图表 | Canvas 自绘环形进度（createLinearGradient + 缓动动画）与圆角柱状图 |
| 持久化 | RelationalStore（daily_stats/sport_records/diet_records）+ Preferences（档案/目标/AI 配置） |
| 传感器 | @kit.SensorServiceKit PEDOMETER，权限补授重试订阅，开机累计值→当日增量换算 |
| 服务卡片 | FormExtensionAbility + form_config 定时刷新（updateDuration）+ 主动 updateForm + formId 登记 |
| AI | OpenAI 兼容 chat/completions（@kit.NetworkKit http），提示词工程 + 规则引擎降级策略 |
| 权限 | ACTIVITY_MOTION 运行时申请，拒绝后引导手动通道 |

## 运行

1. DevEco Studio 打开工程，选择签名配置（或使用模拟器）
2. `hvigorw --mode module -p module=entry@default assembleHap` 构建
3. 模拟器：设置 → 虚拟传感器面板可模拟计步数据
4. 桌面长按空白处 → 服务卡片 → 添加"康伴"卡片（步数卡片 / 健康看板卡片）

## 里程碑

- `v0.1.0` M1：MVVM 骨架 + Navigation/Tabs + 首页看板（环形图/柱状图）
- `v0.2.0` M2：运动/饮食/我的完整模块 + RelationalStore/Preferences 持久化 + 真实传感器计步
- `v1.0.0` M3：服务卡片 + AI 健康助手（降级策略）+ 深浅色适配 + 隐私政策/关于页

## 页面图片

### 首页

![1](./fronted-UI/1.png)

### 运动页

![1](./fronted-UI/2.png)

![1](./fronted-UI/3.png)

### 饮食页

![1](./fronted-UI/4.png)

![1](./fronted-UI/5.png)

### 我的页

![1](./fronted-UI/6.png)

### AI助手页

![1](./fronted-UI/7.png)

## Git 提交规范

分支模型 `main ← dev ← feature/*`，Commit 采用 `feat/fix/docs` 前缀，里程碑打 tag。
