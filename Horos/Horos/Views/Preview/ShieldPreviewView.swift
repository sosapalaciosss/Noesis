import SwiftUI

/// A faithful copy of the real block screen for Simulator preview mode.
///
/// On an iPhone, iOS draws the shield itself (ShieldConfiguration extension)
/// and the ShieldAction extension counts each tap. In the Simulator neither
/// exists, so this view shows the same words and records the attempt the same
/// way, which keeps the counters and charts honest while testing.
@MainActor
struct ShieldPreviewView: View {
    let app: SampleApp
    let storage: SharedStorageManager
    var onAttempt: () -> Void = {}

    @Environment(\.dismiss) private var dismiss
    @State private var appeared = false

    var body: some View {
        let tracker = storage.attemptTracker
        let now = Date()
        VStack(spacing: 22) {
            Spacer(minLength: 24)

            MascotImage(name: "JesterShield", fallbackSymbol: "shield.lefthalf.filled")
                .frame(width: 150, height: 150)
                .scaleEffect(appeared ? 1 : 0.92)
                .opacity(appeared ? 1 : 0)

            Text(ShieldCopy.title)
                .font(.system(size: 28, weight: .bold, design: .rounded))
                .tracking(5)
                .foregroundStyle(HorosPalette.gold)

            Text(ShieldCopy.subtitle(
                targetName: app.name,
                kind: .application,
                attemptsToday: tracker.attempts(on: now),
                attemptsForTarget: tracker.attempts(forTarget: app.attemptHash, on: now),
                streak: tracker.currentStreak(asOf: now),
                session: storage.quickSession,
                now: now
            ))
            .font(.subheadline)
            .foregroundStyle(HorosPalette.textSecondary)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 28)

            Spacer()

            VStack(spacing: 10) {
                Button(ShieldCopy.primaryButton) { record(.primary) }
                    .buttonStyle(GoldButtonStyle())
                Button(ShieldCopy.secondaryButton) { record(.secondary) }
                    .buttonStyle(GhostButtonStyle())
            }
            .padding(.horizontal, 24)

            Label("Simulated shield · preview mode", systemImage: "eye")
                .font(.caption2)
                .foregroundStyle(HorosPalette.textTertiary)
                .padding(.bottom, 8)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(HorosPalette.background.ignoresSafeArea())
        .onAppear {
            withAnimation(.easeOut(duration: 0.35)) { appeared = true }
        }
    }

    private func record(_ button: ShieldButtonKind) {
        storage.recordAttempt(BlockAttemptEvent(
            tokenHash: app.attemptHash,
            kind: .application,
            button: button
        ))
        onAttempt()
        dismiss()
    }
}

/// Shows a mascot illustration from the asset catalog, falling back to an SF
/// Symbol if the image is missing (so a renamed asset never leaves a hole).
@MainActor
struct MascotImage: View {
    let name: String
    var fallbackSymbol: String = "shield.lefthalf.filled"

    var body: some View {
        if UIImage(named: name) != nil {
            Image(name)
                .resizable()
                .interpolation(.none)
                .scaledToFit()
                .accessibilityHidden(true)
        } else {
            Image(systemName: fallbackSymbol)
                .resizable()
                .scaledToFit()
                .fontWeight(.thin)
                .foregroundStyle(HorosPalette.gold)
                .padding(24)
                .accessibilityHidden(true)
        }
    }
}
