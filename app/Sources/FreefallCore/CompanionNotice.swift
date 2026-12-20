import Foundation

/// What the companion says when something goes wrong, in two sizes: a plain
/// line that fits the 40-character overlay label, and the full reason for the
/// answer card. Pure, so every message is testable without a window.
public struct CompanionNotice: Equatable, Sendable {
    /// The overlay label's limit, in characters.
    public static let limit = 40

    /// At most `limit` characters, plain words, never cut mid-word.
    public let short: String
    /// Everything we know, for the answer card.
    public let full: String

    public init(short: String, full: String) {
        self.short = Self.fit(short)
        self.full = full
    }

    /// `text` on one line within `limit` characters: whole words, then "…".
    public static func fit(_ text: String, limit: Int = limit) -> String {
        let one = text.split(whereSeparator: \.isNewline).joined(separator: " ")
            .split(separator: " ", omittingEmptySubsequences: true).joined(separator: " ")
        guard one.count > limit else { return one }
        var out = ""
        for word in one.split(separator: " ") {
            let next = out.isEmpty ? String(word) : out + " " + word
            if next.count > limit - 1 { break }
            out = next
        }
        if out.isEmpty { out = String(one.prefix(limit - 1)) }  // one long word
        while let last = out.last, ",;:-".contains(last) { out.removeLast() }
        return out + "…"
    }

    // MARK: - Errors from the brain (`error` events)

    /// A plain line for an `error` event. Short messages pass as they are;
    /// long ones get a plain summary by code, and the card keeps the message.
    public static func error(code: String, message: String) -> CompanionNotice {
        let msg = message.trimmingCharacters(in: .whitespacesAndNewlines)
        if msg.count <= limit, !msg.isEmpty { return CompanionNotice(short: msg, full: withNextStep(msg, code: code)) }
        let lower = msg.lowercased()
        let short: String
        switch code {
        case "timeout":
            short = "耗时过长，我已停止"
        case "stuck":
            short = "卡在同一步，我已停止"
        case "max_turns":
            short = "还没完成就用完了步骤"
        case "unverified":
            short = "已完成，但无法确认"
        case "instant":
            short = "该命令没有运行"
        case "insert":
            short = "插入操作没有运行"
        case "agent_acting":
            short = "另一个智能体正在操作"
        case "acting_lock":
            short = "无法创建操作锁"
        case "audio", "audio_busy", "audio_empty":
            short = "我没听清"
        case "capture_start":
            short = "屏幕捕获已停止"
        default:
            short = modelProblem(lower)?.short ?? "操作没有成功"
        }
        return CompanionNotice(short: short, full: withNextStep(msg.isEmpty ? short : msg, code: code))
    }

    /// The next step for each model failure, in the words the brain uses
    /// (providers/base.py `next_step`).
    static let keyStep = "请在“设置 > 模型”中重新输入密钥。"
    static let quotaStep = "请稍等一分钟，或改选其他模型。"
    static let slowStep = "请重试，或改选更快的模型。"
    static let networkStep = "请检查你的网络连接或代理，然后重试。"

    static func modelProblem(_ lower: String) -> (short: String, step: String)? {
        if lower.contains("401") || lower.contains("403") || lower.contains("api key") || lower.contains("unauthorized") {
            return ("模型拒绝了该密钥", keyStep)
        } else if lower.contains("429") || lower.contains("quota") || lower.contains("rate limit") {
            return ("模型繁忙或额度不足", quotaStep)
        } else if lower.contains("timed out") || lower.contains("took longer") || lower.contains("timeout") {
            return ("模型耗时过长", slowStep)
        } else if lower.contains("connect") || lower.contains("network") || lower.contains("offline") {
            return ("无法连接到模型", networkStep)
        }
        return nil
    }

    /// The card says what to do next for a model failure, unless the brain
    /// already did (it leads its message with the step).
    static func withNextStep(_ full: String, code: String) -> String {
        let named = ["timeout", "stuck", "max_turns", "unverified", "instant", "insert", "agent_acting", "acting_lock",
                     "audio", "audio_busy", "audio_empty", "capture_start"]
        guard !named.contains(code), let step = modelProblem(full.lowercased())?.step else { return full }
        let known = [keyStep, quotaStep, slowStep, networkStep, "Re-enter the key", "Wait a minute",
                     "Try again in a minute", "Check your connection"]
        if known.contains(where: { full.contains($0) }) { return full }
        return full + (full.hasSuffix(".") ? " " : ". ") + step
    }

    // MARK: - The connection to the brain

    /// Lost the connection; Freefall is trying again by itself.
    public static func reconnecting(reason: String, attempt: Int, of total: Int) -> CompanionNotice {
        let why = reason.trimmingCharacters(in: .whitespacesAndNewlines)
        return CompanionNotice(
            short: "与大脑断开连接，正在重连",
            full: "Freefall 与大脑的连接已断开" + (why.isEmpty ? "" : "（\(why)）")
                + "。它正在自动重连（第 \(attempt) 次，共 \(total) 次）。在恢复连接之前，不会运行任何内容。")
    }

    /// Back after a lost connection.
    public static let reconnected = CompanionNotice(
        short: "已恢复连接",
        full: "Freefall 已重新连接到大脑。连接中断时正在运行的任务已被停止；请重新发起请求以运行它。")

    /// Every try failed: the user decides what next.
    public static func gaveUp(reason: String, tries: Int) -> CompanionNotice {
        let why = reason.trimmingCharacters(in: .whitespacesAndNewlines)
        return CompanionNotice(
            short: "无法连接到大脑",
            full: "Freefall 尝试了 \(tries) 次仍无法连接到大脑" + (why.isEmpty ? "" : "（\(why)）")
                + "。请检查设置 > 大脑，或重新发起请求再试一次。")
    }

    // MARK: - Live

    /// Live was refused because the voice stays on this Mac. Names what keeps
    /// Live off: the speech `model` picked, the "Voice stays on this Mac"
    /// switch (`whisperServer`), or, with neither set in the app, the
    /// connected brain's own choice. Both settings are named when both are
    /// on: changing only one would leave Live refused. What to do comes
    /// first, because the bubble cuts long text. For a setting it never says
    /// the voice stays here: a brain someone else started can ignore it.
    public static func liveRefused(model: LocalSpeechModel?, whisperServer: Bool) -> CompanionNotice {
        let why = "实时模式会把你的语音以流式发送给它的模型。"
        if let model {
            return CompanionNotice(
                short: "已选择 \(model.name)：实时已关闭",
                full: (whisperServer
                    ? "要使用实时模式，请在“设置 > 语音”中把语音识别选为云端，并关闭“语音留在这台 Mac 上”。"
                    : "要使用实时模式，请在“设置 > 语音 > 语音识别”中改选云端，而不是 \(model.name)。") + why)
        }
        if whisperServer {
            return CompanionNotice(
                short: "语音留在这台 Mac 上：实时已关闭",
                full: "要使用实时模式，请在“设置 > 语音”中关闭“语音留在这台 Mac 上”。" + why)
        }
        return CompanionNotice(
            short: "大脑把语音保留在本地：实时已关闭",
            full: "要使用实时模式，请用云端 --stt 启动大脑，或在 ~/.config/freefall/config.toml 中设置 stt。"
                + "如果你刚改过“设置 > 语音”，请稍等片刻再试。")
    }
}

/// When to try the brain again after the connection drops: a few quick tries
/// that back off, then stop and say so. Pure, so the schedule is testable.
public struct ReconnectPolicy: Equatable, Sendable {
    public let delays: [Double]

    public init(delays: [Double] = [0.5, 1, 2, 4, 8]) { self.delays = delays }

    public var tries: Int { delays.count }

    /// Seconds before try `attempt` (1-based), or nil when every try is used.
    public func delay(before attempt: Int) -> Double? {
        attempt >= 1 && attempt <= delays.count ? delays[attempt - 1] : nil
    }
}
