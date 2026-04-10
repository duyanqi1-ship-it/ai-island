/// 面板当前展示的 "面"——同一时刻只能有一个
enum IslandSurface: Equatable {
    /// 收起状态，只显示 compact bar
    case collapsed
    /// 用户主动展开，显示 session 列表
    case sessionList
    /// 显示权限审批卡片
    case approvalCard(sessionId: String)
    /// 显示问答卡片
    case questionCard(sessionId: String)
    /// 自动展开显示完成通知
    case completionCard(sessionId: String)
    /// 显示 Plan Review 卡片（Markdown 预览 + 审批）
    case planReview(sessionId: String)

    var isExpanded: Bool { self != .collapsed }

    /// 需要用户在面板内操作（审批 / 问答 / 计划），全屏隐藏等策略应放行显示
    var requiresUserAttention: Bool {
        switch self {
        case .approvalCard, .questionCard, .planReview: return true
        case .collapsed, .sessionList, .completionCard: return false
        }
    }

    /// 当前 surface 关联的 session ID（如有）
    var sessionId: String? {
        switch self {
        case .collapsed, .sessionList: return nil
        case .approvalCard(let id), .questionCard(let id), .completionCard(let id), .planReview(let id): return id
        }
    }
}
