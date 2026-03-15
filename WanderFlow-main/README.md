# WanderFlow 🌊

**下一代潮汕智能旅游助手**

WanderFlow 是一款专为潮汕地区（汕头、潮州、揭阳、汕尾）打造的 iOS 旅游应用。它采用 **"iOS 26" Liquid UI**（液态/有机）设计语言，结合先进的 AI 大模型技术，为您提供超个性化的行程规划与智能导航体验。

---

## ✨ 核心功能

### 🧠 AI 智能行程规划
- **一键生成**: 基于您的预算、同伴人数和兴趣偏好，智能生成每日详细行程。
- **上下文感知**: AI 深度理解您的旅行场景（如“特种兵美食团”、“家庭亲子游”），提供精准推荐。
- **智能对话**: 内置 AI 助手，随时通过自然语言调整行程或咨询攻略。

### 🗺️ 沉浸式智能地图
- **高精导航**: 深度集成 **高德地图 (AMap) SDK**，提供符合国人习惯的精准定位与路线规划。
- **多模式路由**: 支持 **驾车**、**步行**、**骑行** 三种出行模式。
- **智能步行优化**: 独创“不走回头路”算法，自动优化步行游览顺序。
- **任务面板**: “今日行程”悬浮面板，支持打卡、撤销与实时进度追踪。

### 💧 Liquid UI 设计
- **有机交互**: 拒绝生硬的网格，采用流体动画、形变效果与毛玻璃质感。
- **自然体验**: 像水一样流动的界面交互，带来前所未有的视觉享受。

### 📸 视觉导入 (Vision Import)
- **OCR 识别**: 支持从截图、社交媒体帖子中自动提取 POI 地点名称。
- **无缝规划**: 识别结果可直接转化为地图途经点，快速加入行程。

---

## 🛠️ 技术栈

- **开发语言**: Swift 5.9+
- **UI 框架**: SwiftUI (Canvas, Shaders, Animations)
- **架构模式**: MVVM + Combine
- **网络层**: Alamofire
- **数据存储**: RealmSwift (本地优先架构)
- **地图服务**: AMap (高德) SDK (3D地图, 搜索, 导航, 定位)
- **AI 服务**: OpenAI / Gemini API

---

## 🚀 快速开始

### 环境要求
- Xcode 26.0+
- iOS 26.0+
- CocoaPods

### 安装步骤

1.  **克隆项目**
    ```bash
    git clone https://github.com/yourusername/WanderFlow.git
    cd WanderFlow
    ```

2.  **安装依赖**
    ```bash
    pod install
    ```

3.  **打开项目**
    ⚠️ **重要**: 请务必打开 `WanderFlow.xcworkspace` 文件，而不是 `.xcodeproj`。
    ```bash
    open WanderFlow.xcworkspace
    ```

### 配置说明

为了正常运行地图与 AI 功能，您需要配置以下 API Key：

1.  **高德地图 (AMap) Key**:
    - 请在 `Info.plist` 中配置 `AMAP_API_KEY`，或在 Scheme 环境变量中设置。
    - 确保 Bundle ID 与高德控制台注册的一致。

2.  **AI 服务 Key**:
    - 项目默认配置了 OpenAI/Gemini 接口调用，请在 `AIService.swift` 中检查配置。

---

## 📂 项目结构

```
WanderFlow/
├── App/                  # 应用入口与配置
├── Core/                 # 核心服务 (网络, 数据库, 设计系统)
├── Features/             # 功能模块
│   ├── Home/             # 首页与快捷规划
│   ├── Map/              # 地图与导航逻辑
│   ├── Chat/             # AI 对话助手
│   ├── Profile/          # 用户画像与设置
│   └── Onboarding/       # 首次引导流程
├── Models/               # 数据模型 (User, Itinerary, POI)
└── Services/             # 业务逻辑服务
```

---

## 📄 许可证

本项目采用 MIT 许可证 - 详见 LICENSE 文件。
