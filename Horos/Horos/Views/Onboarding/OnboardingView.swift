import SwiftUI

/// Permission gate shown until Family Controls is approved (or preview mode
/// is enabled in the Simulator).
@MainActor
struct OnboardingView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.openURL) private var openURL
    @State private var showAbout = false

    var body: some View {
        @Bindable var authorization = appState.authorization
        ScrollView {
            VStack(spacing: 28) {
                Spacer(minLength: 40)
                hero
                principles
                actions
                Spacer(minLength: 24)
            }
            .padding(.horizontal, 24)
            .frame(maxWidth: 560)
            .frame(maxWidth: .infinity)
        }
        .background(HorosPalette.background.ignoresSafeArea())
        .sheet(isPresented: $showAbout) { AboutView() }
        .alert(authorization.alert?.title ?? "HOROS", isPresented: $authorization.isAlertPresented) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(authorization.alert?.message ?? "")
        }
    }

    private var hero: some View {
        VStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [HorosPalette.jesterViolet.opacity(0.55), .clear],
                            center: .center, startRadius: 4, endRadius: 120
                        )
                    )
                    .frame(width: 240, height: 240)
                Circle()
                    .stroke(HorosPalette.gold.opacity(0.25), lineWidth: 1)
                    .frame(width: 196, height: 196)
                MascotImage(name: "JesterHero")
                    .frame(width: 200, height: 220)
            }
            .padding(.bottom, 2)

            Text("HOROS")
                .font(.system(size: 34, weight: .bold, design: .rounded))
                .tracking(6)
                .foregroundStyle(HorosPalette.textPrimary)

            Text("The jester always wants one more video. HOROS is the boundary that keeps him out.")
                .font(.title3)
                .foregroundStyle(HorosPalette.textSecondary)
                .multilineTextAlignment(.center)
        }
    }

    private var principles: some View {
        VStack(spacing: 12) {
            principle(
                icon: "lock.shield",
                title: "On-device, private by design",
                detail: "HOROS uses Apple's Screen Time API. It never sees which apps you choose, only anonymous tokens. Nothing leaves your iPhone."
            )
            principle(
                icon: "timer",
                title: "Quick sessions and rituals",
                detail: "Block instantly, or schedule recurring windows that raise themselves even when the app is closed."
            )
            principle(
                icon: "chart.bar.xaxis",
                title: "Count every attempt",
                detail: "Each tap on the block screen is recorded, so you can watch the urge fade day by day."
            )
        }
    }

    private func principle(icon: String, title: LocalizedStringKey, detail: LocalizedStringKey) -> some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(HorosPalette.gold)
                .frame(width: 28)
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(HorosPalette.textPrimary)
                Text(detail)
                    .font(.footnote)
                    .foregroundStyle(HorosPalette.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .horosCard(padding: 14)
    }

    @ViewBuilder
    private var actions: some View {
        let authorization = appState.authorization
        VStack(spacing: 12) {
            switch authorization.status {
            case .denied:
                Text("Screen Time access was declined. HOROS cannot raise a single shield without it.")
                    .font(.footnote)
                    .foregroundStyle(HorosPalette.danger)
                    .multilineTextAlignment(.center)
                Button {
                    if let url = URL(string: UIApplication.openSettingsURLString) {
                        openURL(url)
                    }
                } label: {
                    Label("Open Settings", systemImage: "gear")
                }
                .buttonStyle(GoldButtonStyle())
                Button("Try again") {
                    Task { await authorization.requestAccess() }
                }
                .buttonStyle(GhostButtonStyle())

            default:
                Button {
                    Task { await authorization.requestAccess() }
                } label: {
                    HStack(spacing: 10) {
                        if authorization.isRequesting {
                            ProgressView()
                                .tint(HorosPalette.background)
                        }
                        Text(authorization.isRequesting ? LocalizedStringKey("Waiting for Screen Time…") : LocalizedStringKey("Continue"))
                    }
                }
                .buttonStyle(GoldButtonStyle())
                .disabled(authorization.isRequesting)
            }

            if authorization.status != .denied {
                Text("Next, iOS will ask you to allow Screen Time access. HOROS needs it to block the apps you choose. You can turn it off any time in Settings.")
                    .font(.caption)
                    .foregroundStyle(HorosPalette.textTertiary)
                    .multilineTextAlignment(.center)
            }

            Button("Privacy & about") { showAbout = true }
                .font(.footnote.weight(.semibold))
                .foregroundStyle(HorosPalette.gold)
                .padding(.top, 4)

            if AuthorizationViewModel.isSimulator {
                Button {
                    authorization.enablePreviewMode()
                } label: {
                    Label("Try preview mode (Simulator)", systemImage: "eye")
                }
                .buttonStyle(GhostButtonStyle(tint: HorosPalette.textSecondary))

                Text("Screen Time does not exist in the Simulator. Preview mode lets you try everything with sample apps and a simulated shield; real blocking needs an iPhone.")
                    .font(.caption2)
                    .foregroundStyle(HorosPalette.textTertiary)
                    .multilineTextAlignment(.center)
            }
        }
    }
}
