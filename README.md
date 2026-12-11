# 天气应用（iOS · SwiftUI）

一款参考墨迹天气交互设计、功能完整的 iOS 天气应用。使用 **Open-Meteo** 免费公开气象 API（无需注册、无需密钥），采用 SwiftUI + iOS 16+ 原生开发。

> 本项目为学习交流用途，界面与交互参考墨迹天气，未使用其品牌标识、图标素材或专有设计资产。天气数据由 Open-Meteo 提供。

## 功能清单

| 模块 | 功能 |
|------|------|
| 实时天气 | 当前温度、天气状况、天气图标、最高/最低温、体感温度 |
| 气象提醒 | 基于实时数据的降雨、大风、高温、低温、空气质量、紫外线智能提醒（分蓝/黄/橙级别） |
| 空气质量 | AQI 等级、PM2.5、PM10、O₃、NO₂、SO₂、CO 浓度详情 |
| 逐小时预报 | 24 小时温度、天气图标、降水概率横向滚动 |
| 15 天预报 | 每日天气、温度范围条、降水概率，支持展开/收起 |
| 生活指数 | 穿衣、带伞、洗车、运动、出行、紫外线、舒适度、感冒共 8 项指数及详情 |
| 天气详情 | 湿度、风向风力、气压、能见度、紫外线、日出日落 |
| 城市管理 | 定位当前位置、按名称搜索城市、添加/删除/排序、多城市切换、数据持久化 |
| 天气地图 | MapKit 城市分布地图、天气雷达图网页视图 |
| 语音播报 | 一键播报当前天气概况（基于 AVFoundation 中文语音） |
| 桌面小组件 | WidgetKit 小/中尺寸天气小组件，30 分钟自动刷新 |
| 设置 | 温度单位、风速单位、显示选项、自动刷新、清除数据、关于 |
| 其他 | 下拉刷新、10 分钟自动刷新、实时渐变背景（昼夜/天气自适应） |

## 目录结构

```
MojiWeatherClone/
├── MojiWeatherClone.xcodeproj/      # Xcode 项目（含 App + Widget 两个 target）
└── MojiWeatherClone/
    ├── MojiWeatherCloneApp.swift     # App 入口
    ├── Models/                       # 数据模型（天气/城市/空气质量）
    ├── Services/                     # 网络服务、定位、语音播报
    ├── ViewModels/                   # 天气视图模型
    ├── Views/                        # 各功能页面视图
    ├── Widgets/                      # 桌面小组件
    ├── Extensions/                   # 工具扩展与业务计算
    └── Resources/                    # Info.plist、资源、权限配置
```

## 编译与运行

### 环境要求
- macOS + Xcode 15 或更高版本
- iOS 16.0+ 模拟器或真机

### 步骤
1. 双击 `MojiWeatherClone.xcodeproj` 用 Xcode 打开
2. 选中顶部菜单栏的 `MojiWeatherClone` scheme（非 Widget）
3. 选择目标模拟器（如 iPhone 15）或真机
4. 在 `Signing & Capabilities` 中为 App 和 Widget 两个 target 选择你的 **Team**（免费 Apple ID 即可用于模拟器/个人真机调试）
5. 按 `⌘ + R` 编译运行

### 关于 App Groups
App 与小组件通过 App Group（`group.com.weatherclone.shared`）共享选中城市数据。首次编译时若报签名/App Group 相关错误：
- 需要在 Apple Developer 后台创建该 App Group，或
- 将 `Signing & Capabilities` 中的 App Groups 改为你自己的 Group ID（需同时修改代码中三处 `group.com.weatherclone.shared` 字符串：ContentView.swift、WeatherWidget.swift、SettingsView.swift）

## CI 自动构建 IPA

仓库已配置 GitHub Actions 工作流 `.github/workflows/build-ipa.yml`，每次推送到 `main` 分支或手动触发时，会在 GitHub 的 macOS 云主机上编译并导出 IPA：

1. 进入仓库的 **Actions** 标签页
2. 选择 **Build iOS IPA** 工作流，点击 **Run workflow**
3. 构建完成后，在运行详情页底部 **Artifacts** 处下载 `MojiWeatherClone-IPA`

> **关于IPA签名**：CI 生成的 IPA 为**未签名版本**（构建时禁用代码签名，因为云主机没有 Apple 证书）。它可用于验证代码能否成功编译，但**无法直接安装到真机**。若要安装到设备，请：
> - 用本机 Xcode 编译（在 `Signing & Capabilities` 选择你的 Team），或
> - 用你的开发者证书对 IPA 重新签名（需相应的 App ID 与描述文件）

## 数据来源

全部数据来自 [Open-Meteo](https://open-meteo.com/) 免费 API：
- 天气预报：`https://api.open-meteo.com/v1/forecast`
- 空气质量：`https://air-quality-api.open-meteo.com/v1/air-quality`
- 城市搜索：`https://geocoding-api.open-meteo.com/v1/search`

无需 API Key，非商业用途免费。如需商用请参考其许可协议。

## 已知说明

- 天气预警为基于实时观测数据的本地智能提醒，非官方气象预警（Open-Meteo 免费接口不提供官方预警数据）
- 天气地图的雷达图为内嵌网页（Windy），需要联网
- 本项目无法在 Linux/Windows 环境编译，必须在 macOS + Xcode 下构建
