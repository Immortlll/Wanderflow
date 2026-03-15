# Home Scenario Planner Design

## Goal
在首页“现在开始旅程”后新增子页面，用于填写可变方案（目的地、人数、预算、老人/小孩、备注），由 AI 结合用户画像与输入生成 3 条候选路线，用户选择一条后直接跳转地图展示。

## User Flow
1. 首页点击“现在开始旅程”进入 `TripPlanScenarioView`。
2. 用户填写参数并点击“生成推荐”。
3. 页面展示 3 条推荐卡片。
4. 用户点击任一卡片“应用到地图”。
5. 调用 `RoutePlanStore.applyItineraryAndJump`，自动切换到地图页。

## Input Rules
- 目的地必填；为空时禁止生成并给出提示。
- 出行人数：1-5 人。
- 预算：0-10000/天，支持滑杆与输入框双向同步。
- 其他情况：老人/小孩两个独立开关。
- 备注：多行选填文本。

## Architecture
- 新增页面：`WanderFlow/Features/Home/TripPlanScenarioView.swift`
- 首页入口：`WanderFlow/Features/Home/HomeView.swift` 使用 `NavigationLink`。
- 数据上下文：扩展 `TripPreferenceContext` 增加
  - `travelersCount`
  - `budgetPerDay`
  - `hasElderly`
  - `hasChildren`
  - `notes`
- Prompt 注入：在 `TravelPromptBuilder.buildTripContextSection` 与 `AIService.generateHomeRecommendations` 注入扩展字段。
- 地图跳转：复用 `mapTabJumpToken` 监听逻辑，不改 Tab 架构。

## Error Handling
- 生成中禁用按钮，防重复提交。
- 请求失败显示错误，保留输入以便重试。
- 无有效结果时提示“暂无可用推荐，请稍后重试”。

## Testing Scope
- 目的地为空校验。
- 预算滑杆与输入框同步、边界裁剪。
- 成功生成 3 条并可单条应用到地图。
- 回归验证 Chat/Map 既有“应用 itinerary 到地图”流程不受影响。
