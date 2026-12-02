# QuadFit Fitness

根据 Pixso「QuadFit - Fitness App UI Kit」实现的 Flutter 健身 App。主页面中的 30 个画板覆盖启动、注册、训练、资料和通知流程。「Components」中的导航、卡片、图标、组件和品牌图形用于实现共享界面。

## 主要界面

截图取自 Android 模拟器中运行的 Flutter App。纵向长页面可在 App 内滚动，首页等主界面的标签栏固定在底部。

| 首页 | 发现 | 训练详情 |
| :---: | :---: | :---: |
| <img src="docs/screenshots/13-home.png" alt="QuadFit 首页，含每日活动与课程卡片" width="220"> | <img src="docs/screenshots/27-discover.png" alt="发现页，含搜索与推荐训练" width="220"> | <img src="docs/screenshots/14-workout.png" alt="训练详情，含课程介绍和日程" width="220"> |
| **训练** | **个人中心** | **训练播放** |
| <img src="docs/screenshots/16-training.png" alt="训练页，含进度与计划" width="220"> | <img src="docs/screenshots/18-profile.png" alt="个人中心，含身体指标与训练统计" width="220"> | <img src="docs/screenshots/30-play.png" alt="训练播放页，含计时控制与动作列表" width="220"> |

[查看全部 30 张截图与 Pixso 画板对应表](docs/SCREENS.md)

## 功能范围

| 模块 | 可操作内容 |
| --- | --- |
| 启动与账户 | 滑动引导、登录与注册表单、密码显隐、个人资料选择、健身目标、演示验证码、重置密码页面流转 |
| 首页与发现 | 活动概览、训练卡片、分类筛选、课程与教练搜索、最近搜索 |
| 训练 | 查看详情、展开说明、切换周次、选择排程日期或区间、添加到训练列表、动作切换、计时暂停和进度拖动 |
| 个人中心与设置 | 资料编辑、体重与 BMI 展示、统计周期切换、通知设置、退出登录 |
| 会员与通知 | 会员方案选择与本地试用确认、通知已读状态、通知详情和页面跳转 |

这是离线 UI 演示。登录仅校验表单格式，注册验证码为 `1234`。Google 登录、邮件发送、支付、系统推送与在线视频服务需要后端或平台接入。训练播放使用设计照片配合本地计时器，统计页使用样例数据和当前会话内的训练进度。资料、排程、搜索与设置保存在当前进程内，App 重启后重置。

## 项目结构与架构

```text
QuadFitFitness/
├─ lib/
│  ├─ main.dart                  # Flutter 启动与 Android 系统栏设置
│  ├─ app.dart                   # 主题、路由装配与共享状态生命周期
│  ├─ core/
│  │  ├─ data.dart               # 样例课程、通知和 QuadData 会话状态
│  │  ├─ routes.dart             # 画板路由与 Navigator 跳转
│  │  └─ ui.dart                 # 主题色、工具栏、表单、卡片和弹层
│  └─ features/
│     ├─ entry.dart             # 引导、账户、资料选择和验证码
│     ├─ dashboard.dart         # 首页、发现、训练标签和个人中心
│     ├─ workouts.dart          # 训练卡片、详情、日期区间和计时播放
│     └─ more.dart              # 会员、结果页、通知和设置
├─ assets/
│  ├─ images/                   # 从 Pixso 导出的图层，转换为 WebP
│  └─ fonts/                    # Open Sans 字体与 OFL 许可证
├─ android/                     # Android 工程与启动资源
├─ docs/
│  ├─ SCREENS.md                # 画板名称、节点 ID 与截图索引
│  └─ screenshots/             # 模拟器实际截图
├─ test/widget_test.dart        # 渲染、窄屏与主要流程回归
└─ tool/capture.py              # 复用现有 Android 设备的截图脚本
```

`QuadFitApp` 负责组装主题和页面路由。`DashboardPage` 保留四个标签的页面状态，`QuadData` 通过 `ChangeNotifier` 为训练、资料和通知等模块共享会话数据。表单、搜索和计时等临时状态由各页面负责。重复的版式由 Flutter 组件实现，照片、插画和标识使用 Pixso 的独立图层。运行时使用 Flutter SDK。

## 运行与验证

使用 Flutter 3.41.6 与现有 Android 11 x64 模拟器 `127.0.0.1:5555` 验证。`.fvmrc` 固定了 SDK 版本。若在终端中直接使用 Flutter 3.41.6，可省略以下命令中的 `fvm`。

```powershell
fvm flutter pub get
fvm flutter devices
fvm flutter run -d 127.0.0.1:5555
fvm flutter analyze
fvm flutter test --concurrency=1
```

在登录页填写格式有效的邮箱和至少 8 位的密码即可进入演示。注册需要填写有效格式的邮箱和手机号，勾选条款后继续。

静态分析通过。35 项 Flutter 测试覆盖 30 个界面的渲染，以及登录校验、训练排程、资料弹层、计时控件和窄屏布局。另在模拟器上实测了启动、引导和登录进入首页的流程。

## 重新生成截图

```powershell
fvm flutter build apk --debug --target-platform android-x64 --dart-define=QUADFIT_CAPTURE=true
python tool/capture.py --device 127.0.0.1:5555
```

脚本使用已连接设备，临时把其画面设置为 411 × 731 逻辑像素，保存 2 倍 PNG，并恢复原来的分辨率和密度。直接进入画板的入口由截图用 Debug 构建开关启用。资源使用权限以 Pixso 源设计的许可为准。
