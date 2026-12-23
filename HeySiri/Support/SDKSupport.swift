import Foundation

/// Compile-time and runtime notes about which Siri AI APIs this binary actually contains.
///
/// The Siri AI Developer Preview APIs (`@AppIntent(.tool)`, `@AppEntity(.generable)`,
/// `SnippetRepresentableEntity` / `CardSnippet`, property-level `authenticationPolicy`,
/// and `Skills.skillsbundle` compilation) require **Xcode 27.3+ / iOS 27.3 SDK**.
///
/// This repository is written so that:
/// - On Xcode 27.3+, `Scripts/generate-project.sh` defines `HEYSIRI_SIRI_AI_SDK` and the
///   real 27.3 macros compile.
/// - On Xcode 27.2 (the SDK installed on some CI / sample machines), the same source
///   compiles with documented fallbacks: regular `AppIntent`, `TransientAppEntity`,
///   intent-level `IntentAuthenticationPolicy`, and a UIKit mock of the Siri card.
enum SDKSupport {
    static var compiledSDKVersion: String {
        Bundle.main.object(forInfoDictionaryKey: "DTSDKName") as? String ?? "unknown"
    }

    static var isSiriAIDeveloperPreviewCompiled: Bool {
        #if HEYSIRI_SIRI_AI_SDK
        true
        #else
        false
        #endif
    }

    static var compilationSummary: String {
        if isSiriAIDeveloperPreviewCompiled {
            return "此建置已啟用 iOS 27.3 Siri AI Developer Preview API（HEYSIRI_SIRI_AI_SDK）。"
        }
        return "此建置使用 iOS 27.2 SDK。27.3 專屬 API 以註解與 fallback 保留，請改用 Xcode 27.3+ 重新產生專案後才能讓 Siri AI 呼叫 Tool / Generable / CardSnippet。"
    }
}
