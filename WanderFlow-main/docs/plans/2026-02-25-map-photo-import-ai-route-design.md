# 地图页图片导入一体化（方案 A）设计

## 背景
当前地图页导入流程为：进入导入页 -> 选择图片 -> 点击“识别图片” -> 选择候选地点 -> 点击“应用到地图”。
该流程步骤较多，且“导入图片”没有直接接入 AI 行程生成。

## 目标
将流程重构为单路径自动化：
1. 用户点击地图页“导入”按钮。
2. 直接进入系统照片选择。
3. 选完照片后自动触发分析（OCR + AI）。
4. AI 生成一条推荐路径。
5. 自动显示在地图上（无需手动“应用到地图”）。

## 非目标
- 不保留手动候选点勾选流程。
- 不提供多条路线选择，本次固定生成一条。

## 方案
采用地图页直连系统照片选择器：
- 在 `MapView` 中使用 `photosPicker(isPresented:selection:maxSelectionCount:matching:)`。
- 导入按钮点击后直接弹出系统选图。
- 监听 `selectedPhotoItems` 变化，非空时自动开始导入任务。

分析管线：
1. 加载 `PhotosPickerItem` 为 `UIImage`。
2. 通过 `VisionImportService.importFromImages` 提取候选地点文本（保持顺序）。
3. 组装“图片识别地点”prompt，并调用 `AIService.generateItinerary`。
4. 成功后调用 `routeStore.updateFromItinerary(itinerary)`。

## 状态与反馈
- `isAnalyzingImport`: 控制分析中遮罩。
- `importAnalyzeMessage`: 显示“识别中 / AI 生成中”。
- `importErrorMessage`: 失败提示 alert。

## 错误处理
- 用户取消选图：直接返回，不触发任务。
- 图片读取失败：提示“未识别到图片内容”。
- OCR 无结果：提示“未识别到可用地点”。
- AI 失败：提示“AI 分析失败，请重试”。

## 风险与缓解
- OCR 误识别导致路线偏差：通过 prompt 强调“按识别顺序提炼真实地点名”。
- 地点无坐标：依赖 `RoutePlanStore` 现有地理编码兜底机制。
- 多次快速导入：新任务开始前取消旧任务。

## 验收标准
- 点击导入按钮后直接弹照片选择器。
- 选完照片无需额外点击，自动开始分析。
- 自动生成且仅生成一条路线。
- 路线自动显示在地图上。
