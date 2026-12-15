import SwiftUI

/// Privacy policy, support contact and version: reachable from onboarding
/// and from the Sovereignty tab, so it can be read before granting access.
@MainActor
struct AboutView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL

    private var version: String {
        let info = Bundle.main.infoDictionary
        let short = info?["CFBundleShortVersionString"] as? String ?? "1.0"
        let build = info?["CFBundleVersion"] as? String ?? "1"
        return "\(short) (\(build))"
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    header
                    policyCard
                    contactCard
                }
                .padding(16)
            }
            .horosScreen()
            .navigationTitle("Privacy & about")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .foregroundStyle(HorosPalette.gold)
                }
            }
        }
        .presentationBackground(HorosPalette.background)
        .preferredColorScheme(.dark)
    }

    private var header: some View {
        VStack(spacing: 8) {
            MascotImage(name: "JesterHero")
                .frame(width: 110, height: 120)
            Text(verbatim: "HOROS")
                .font(.system(size: 26, weight: .bold, design: .rounded))
                .tracking(5)
                .foregroundStyle(HorosPalette.textPrimary)
            Text(verbatim: String(localized: "Version \(version)"))
                .font(.caption)
                .foregroundStyle(HorosPalette.textTertiary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
    }

    private var policyCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionHeader(title: "Privacy policy", subtitle: "Short version: nothing leaves your iPhone.")
            policyItem("What HOROS stores",
                       "The apps, categories and websites you choose (as anonymous Screen Time tokens), your rituals and timers, and a count of blocked attempts for the last 30 days. All of it stays on this iPhone, in storage shared only with HOROS's own extensions.")
            policyItem("What HOROS never does",
                       "It has no account, no servers, no analytics, no ads and no tracking. It makes no network requests. Apple's Screen Time API never tells HOROS which apps you picked or what you do in them.")
            policyItem("Screen Time data",
                       "The usage charts are drawn by Apple inside a private sandbox. HOROS cannot read, copy or send those numbers.")
            policyItem("Your control",
                       "Reset your attempt history from the Sovereignty tab, turn off Screen Time access in Settings › Screen Time, or delete the app to erase everything.")
            policyItem("Children",
                       "HOROS is a self-control tool for the person using the iPhone. It does not collect data from anyone.")
            if let url = URL(string: HorosConstants.privacyPolicyURL), !HorosConstants.privacyPolicyURL.isEmpty {
                Button {
                    openURL(url)
                } label: {
                    Label("Read the policy online", systemImage: "safari")
                }
                .buttonStyle(GhostButtonStyle())
            }
        }
        .horosCard()
    }

    private func policyItem(_ title: LocalizedStringKey, _ detail: LocalizedStringKey) -> some View {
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

    @ViewBuilder
    private var contactCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Help", subtitle: "If a shield will not lift, use \"Lift every shield now\" in the Sovereignty tab menu.")
            if !HorosConstants.supportEmail.isEmpty,
               let url = URL(string: "mailto:\(HorosConstants.supportEmail)") {
                Button {
                    openURL(url)
                } label: {
                    Label { Text(verbatim: HorosConstants.supportEmail) } icon: { Image(systemName: "envelope") }
                }
                .buttonStyle(GhostButtonStyle())
            }
        }
        .horosCard()
    }
}
