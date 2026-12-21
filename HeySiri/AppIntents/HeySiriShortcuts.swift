import AppIntents

/// App Shortcuts remain useful for Spotlight, the Action button, and the Shortcuts app.
/// Apple's Siri AI docs note that once an app exposes any tool intent, App Shortcuts
/// are no longer the path Siri uses — keep them anyway for the other system experiences.
struct HeySiriShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: SearchNotesToolIntent(),
            phrases: [
                "在\(.applicationName)搜尋備忘錄",
                "用\(.applicationName)找備忘錄"
            ],
            shortTitle: "搜尋備忘錄",
            systemImageName: "magnifyingglass"
        )
        AppShortcut(
            intent: CreateQuickNoteToolIntent(),
            phrases: [
                "在\(.applicationName)新增備忘錄",
                "用\(.applicationName)記下來"
            ],
            shortTitle: "新增備忘錄",
            systemImageName: "square.and.pencil"
        )
    }
}
