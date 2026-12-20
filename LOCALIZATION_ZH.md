# Freefall 简体中文界面（中文优先）翻译规范

目标：把 Freefall macOS 端的**用户可见界面文字**直接改写为简体中文（不保留英文切换）。
做法：在 Swift 源码里把用户可见的英文字面量**原地替换**为中文，不改代码结构。
仓库根目录：`/Users/mac/Documents/deepseek-harness/default-workspace/freefall-src`

## 铁律（违反会破坏功能）

1. **只翻译给用户看的文字**：`Text`/`Button`/`Label`/`Toggle`/`Picker`/`Section`/`TextField`/
   `SecureField`/`Stepper` 的标题与占位符、`Section` 标题、`.help(...)`、`.accessibilityLabel(...)`、
   `.navigationTitle`、窗口/菜单/提醒框标题与按钮、错误提示、状态文字、步骤描述、通知文案。
2. **绝不修改**：枚举 `rawValue`、`Codable` 键、JSON/协议字段、`UserDefaults`/`@AppStorage` 键、
   文件名/路径/URL、命令语法词（如 `click`、`scroll down`、`type ...`、`press cmd+t`、`open`）、
   SF Symbol 名、选择器名、通知名、环境变量名、Keychain 键、provider/vendor/model id、API key 名、
   bundle id、快捷键字面量（`cmd+t`、`control+space` 等作为快捷键数据的字符串）、正则表达式、日志 `print`/`onLog` 内部日志。
3. **先查引用再改**：如果一个字符串既用于显示又参与逻辑比较（`==`、`switch`、`rawValue`、被另一文件按英文值匹配，
   例如 `BuddyState.init(label:)` 里匹配的 `"Waiting for you"`、`Theme.swift` 里 `case "Waiting for you"`），
   则**保留匹配用的英文不动**，只改显示输出（例如 `.word` 的返回值、`Text(...)` 显示处）。不确定就保守不改并在报告中列出。
4. 插值 `\(...)` 必须原样保留、顺序不变；`%@`、`%d`、`%.1f` 等格式说明符原样保留。
5. 不重排/格式化代码，不加注释，不改标识符，不新增文件，不改测试文件，不运行 git 写操作。
6. 不要运行 `swift build`/`swift test`（共享 `.build` 目录，由协调者统一构建）。
   可选：用 `xcrun swiftc -parse <file>` 做语法检查（不做类型检查）。
7. 中文文案用全角标点（，。：！？、），引号用中文引号“”；按键/产品/品牌名保持原文。
   不要出现漏翻的英文句子；品牌名、模式名按术语表。

## 术语表（所有文件必须一致）

| English | 中文 |
| --- | --- |
| Freefall | Freefall（不译） |
| brain (Python program) | 大脑 |
| planner | 规划模型 |
| decider | 判定模型 |
| checker | 检查模型 |
| model | 模型 |
| provider | 提供商 |
| Demo / Demo model | 演示 / 演示模型 |
| Local (model) | 本地 |
| Live | 实时 |
| Dry-run | 演练 |
| Background | 后台 |
| Drive | 操控 |
| Guide | 引导 |
| Settings | 设置 |
| General / Voice / Models / Safety / Shortcuts / Privacy / About | 通用 / 语音 / 模型 / 安全 / 快捷键 / 隐私 / 关于 |
| History | 历史记录 |
| onboarding | 初次设置（避免与 Guide 的“引导”冲突） |
| Permissions | 权限 |
| Microphone / Screen Recording / Accessibility / Input Monitoring | 麦克风 / 屏幕录制 / 辅助功能 / 输入监控 |
| System Settings | 系统设置 |
| Private mode | 隐私模式 |
| App to share | 共享的应用 |
| Memory | 记忆 |
| Notes (per-app) | 备注（应用备注） |
| Keychain | 钥匙串 |
| API key | API 密钥 |
| talk keys | 说话快捷键 |
| Connected / Connecting / Disconnected / Reconnecting | 已连接 / 连接中 / 未连接 / 正在重连 |
| Listening / Thinking / Working / Waiting for you / Paused / Idle / Error / Done | 正在聆听 / 正在思考 / 正在执行 / 等待你确认 / 已暂停 / 空闲 / 错误 / 已完成 |
| Stop | 停止 |
| Check for Updates… | 检查更新… |
| Settings… | 设置… |
| Quit Freefall | 退出 Freefall |
| Skip / Continue / Back / Next / Done / Cancel / Save / Remove / Copy / Retry | 跳过 / 继续 / 返回 / 下一步 / 完成 / 取消 / 保存 / 移除 / 复制 / 重试 |
| Try again | 重试 |
| Test | 测试 |
| Recording | 录制中 |
| Hold … to talk | 按住 … 说话 |
| press Esc twice | 连按两次 Esc |

步骤动作词（`Step.words` / `DrawWords` 等显示用）：

| English | 中文 |
| --- | --- |
| Clicked / Double-clicked | 已点击 / 已双击 |
| Scrolled / Dragged / Moved | 已滚动 / 已拖动 / 已移动 |
| Typed "x" | 输入了“x” |
| Pressed … / Focused / Pointed / Pointed at "x" | 已按下 … / 已聚焦 / 已指向 / 指向“x” |
| Said "x" | 说“x” |
| Looked closer | 仔细查看 |
| Opened x | 已打开 x |
| Waited 1200 ms | 已等待 1200 毫秒 |
| Cleared the drawings | 已清除标注 |
| Done | 已完成 |

按键名保持英文：Control、Space、Esc、Return、Tab、Shift、Option、Command、cmd、⌃、⌥、⌘ 等。
产品名保持原文：OpenAI、Anthropic、Google、Gemini、ChatGPT、Claude、DeepSeek、Ollama、Qwen、Whisper、Parakeet、Canary、GitHub、macOS、Xcode 等。

## 语气

简洁、自然、口语化的简体中文，贴近 macOS 系统用语。例如：
- "Shows what it would do. Nothing is clicked." → "只展示它会做什么，不会点击任何东西。"
- "Acts in your apps while you keep working. Your pointer stays put." → "在你的应用中替你操作，你可以继续工作，鼠标指针保持不动。"
- "Uses your real mouse and keyboard. Move to take over." → "使用真实的鼠标和键盘。移动鼠标即可接管。"
- "Explains, points and draws. You do the clicking; it never acts." → "解释、指向并标注。由你来点击，它绝不操作。"
