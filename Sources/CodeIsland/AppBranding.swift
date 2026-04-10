import Foundation

/// 用户可见的产品名称（与 Info.plist `CFBundleDisplayName` 一致）。
enum AppBranding {
    static var displayName: String {
        if let s = Bundle.main.object(forInfoDictionaryKey: "CFBundleDisplayName") as? String, !s.isEmpty { return s }
        if let s = Bundle.main.object(forInfoDictionaryKey: "CFBundleName") as? String, !s.isEmpty { return s }
        return "AI灵动岛"
    }
}
