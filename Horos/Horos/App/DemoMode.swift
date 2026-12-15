import Foundation

#if targetEnvironment(simulator)
/// Simulator-only launch arguments that put HOROS in a known state, used to
/// take App Store screenshots automatically (see the CI workflow). This file
/// compiles to nothing in device builds, so it can never ship.
///
///   -HorosDemo            preview mode with seeded analytics and two rituals
///   -HorosDemoSession     a strict 30-minute session over three sample apps
///   -HorosDemoShield      opens the simulated block screen
///   -HorosTab <name>      threshold | rituals | sovereignty
@MainActor
enum DemoMode {
    static func applyIfRequested(to app: AppState) {
        let args = ProcessInfo.processInfo.arguments
        guard args.contains("-HorosDemo") else { return }

        let storage = app.storage
        storage.isPreviewModeEnabled = true
        storage.resetAttemptTracker()
        storage.isPreviewDataSeeded = false
        app.engine.clearAllShields()
        app.authorization.refresh()

        if storage.profiles.isEmpty {
            storage.upsertProfile(BlockingProfile(
                name: String(localized: "Evening stillness"),
                daysOfWeek: Weekday.everyDay,
                startTime: DateComponents(hour: 21, minute: 0),
                endTime: DateComponents(hour: 7, minute: 0),
                isStrict: true,
                previewAppIDs: ["instagram", "tiktok", "youtube", "x"]
            ))
            storage.upsertProfile(BlockingProfile(
                name: String(localized: "Deep work"),
                daysOfWeek: Weekday.workdays,
                startTime: DateComponents(hour: 9, minute: 0),
                endTime: DateComponents(hour: 13, minute: 0),
                dailyAllowanceMinutes: 15,
                createdAt: Date().addingTimeInterval(1),
                previewAppIDs: ["reddit", "netflix", "candy"]
            ))
        }

        if args.contains("-HorosDemoSession") || args.contains("-HorosDemoShield") {
            let session = app.quickSession
            session.previewAppIDs = ["instagram", "tiktok", "youtube"]
            session.duration = .thirtyMinutes
            session.isStrict = true
            session.start()
        }

        if let index = args.firstIndex(of: "-HorosTab"), args.indices.contains(index + 1) {
            switch args[index + 1] {
            case "rituals": app.selectedTab = .rituals
            case "sovereignty": app.selectedTab = .sovereignty
            default: app.selectedTab = .threshold
            }
        }

        app.schedules.load()
        app.analytics.refresh(previewMode: true)
        // A few attempts from the last hour, so "today" is never empty.
        let now = Date()
        for (minutesAgo, id) in [(48, "tiktok"), (31, "instagram"), (12, "youtube"), (4, "instagram")] {
            storage.recordAttempt(BlockAttemptEvent(
                timestamp: now.addingTimeInterval(TimeInterval(-minutesAgo * 60)),
                tokenHash: "preview-\(id)",
                kind: .application,
                button: minutesAgo.isMultiple(of: 2) ? .primary : .secondary
            ))
        }
        app.analytics.refresh(previewMode: true)

        if args.contains("-HorosDemoShield") {
            app.quickSession.shieldPreviewApp = SampleAppCatalog.app(id: "instagram")
        }
    }
}
#endif
