@preconcurrency import ManagedSettingsUI
import UIKit

/// Composes the pitch-black HOROS shield from live counters.
enum ShieldScreenBuilder {
    private static let storage = SharedStorageManager.shared

    static func build(targetName: String?, tokenHash: String?, kind: BlockedTargetKind) -> ShieldConfiguration {
        let tracker = storage.attemptTracker
        let now = Date()
        let attemptsToday = tracker.attempts(on: now)
        let attemptsForTarget = tokenHash.map { tracker.attempts(forTarget: $0, on: now) } ?? 0
        let streak = tracker.currentStreak(asOf: now)
        let session = storage.quickSession

        let gold = UIColor(hex: HorosPalette.Hex.gold)
        let white = UIColor(hex: HorosPalette.Hex.textPrimary)
        let secondary = UIColor(hex: HorosPalette.Hex.textSecondary)
        let black = UIColor(hex: HorosPalette.Hex.background)

        // The jester (Phase 2 art) watches over the block screen; the SF Symbol
        // is a fallback should the image ever be missing from the bundle.
        let symbolConfiguration = UIImage.SymbolConfiguration(pointSize: 72, weight: .thin)
        let icon = UIImage(named: "JesterShield")
            ?? UIImage(systemName: "shield.lefthalf.filled", withConfiguration: symbolConfiguration)?
                .withTintColor(gold, renderingMode: .alwaysOriginal)

        let title = ShieldConfiguration.Label(text: ShieldCopy.title, color: gold)
        let subtitle = ShieldConfiguration.Label(
            text: ShieldCopy.subtitle(
                targetName: targetName,
                kind: kind,
                attemptsToday: attemptsToday,
                attemptsForTarget: attemptsForTarget,
                streak: streak,
                session: session,
                now: now
            ),
            color: secondary
        )

        return ShieldConfiguration(
            backgroundBlurStyle: .systemThickMaterialDark,
            backgroundColor: black.withAlphaComponent(0.96),
            icon: icon,
            title: title,
            subtitle: subtitle,
            primaryButtonLabel: ShieldConfiguration.Label(text: ShieldCopy.primaryButton, color: black),
            primaryButtonBackgroundColor: gold,
            secondaryButtonLabel: ShieldConfiguration.Label(text: ShieldCopy.secondaryButton, color: white)
        )
    }
}
