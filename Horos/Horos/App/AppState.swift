import SwiftUI
import Observation

/// Composition root for the main app. Owns the shared storage/engine handles,
/// the per-tab view models, and wires cross-process notifications so the UI
/// refreshes the moment an extension writes to the App Group.
@MainActor
@Observable
final class AppState {
    let storage: SharedStorageManager
    let engine: ShieldEngine

    let authorization: AuthorizationViewModel
    let quickSession: QuickSessionViewModel
    let schedules: SchedulesViewModel
    let analytics: AnalyticsViewModel

    var selectedTab: HorosTab = .threshold

    init(storage: SharedStorageManager = .shared, engine: ShieldEngine? = nil) {
        self.storage = storage
        // In the Simulator the Screen Time daemons are absent; a dry-run engine
        // keeps every flow working without ever calling into them.
        let resolvedEngine = engine ?? ShieldEngine(storage: storage, dryRun: AuthorizationViewModel.isSimulator)
        self.engine = resolvedEngine
        self.authorization = AuthorizationViewModel(storage: storage)
        self.quickSession = QuickSessionViewModel(storage: storage, engine: resolvedEngine)
        self.schedules = SchedulesViewModel(storage: storage, engine: resolvedEngine)
        self.analytics = AnalyticsViewModel(storage: storage)

        DarwinNotifier.observe(HorosConstants.DarwinNotification.attemptsDidChange)
        DarwinNotifier.observe(HorosConstants.DarwinNotification.sessionDidChange)

        #if targetEnvironment(simulator)
        DemoMode.applyIfRequested(to: self)
        #endif
    }

    /// Full reconciliation: authorization, live shields vs persisted state,
    /// schedule registration and analytics. Cheap enough to run on every
    /// foreground transition.
    func refreshAll() {
        authorization.refresh()
        guard authorization.isGranted else { return }

        engine.reconcileQuickSession()
        engine.syncSchedules()
        quickSession.refresh()
        schedules.load()
        analytics.refresh(previewMode: authorization.status == .simulatorPreview)
    }

    func handleScenePhase(_ phase: ScenePhase) {
        if phase == .active {
            refreshAll()
        }
    }
}

enum HorosTab: Hashable {
    case threshold
    case rituals
    case sovereignty
}
