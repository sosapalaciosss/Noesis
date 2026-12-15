import SwiftUI

/// A stand-in for an installed app, used only in Simulator preview mode.
///
/// The Simulator has no Screen Time service, so Apple's app picker is empty
/// there and no real app can be shielded. These samples let the whole flow
/// (choose apps → raise the shield → try to open one → watch the counters)
/// be exercised without a device. They never reach `ManagedSettings`.
struct SampleApp: Identifiable, Hashable, Sendable {
    let id: String
    let name: String
    let symbol: String
    let tint: UInt32
    let category: SampleAppCategory

    /// Hash under which preview attempts are logged, so the analytics screen
    /// can show the sample's name next to each attempt.
    var attemptHash: String { "preview-\(id)" }

    var color: Color { Color(hex: tint) }
}

enum SampleAppCategory: String, CaseIterable, Identifiable, Sendable {
    case social, entertainment, games, utilities

    var id: Self { self }

    var title: String {
        switch self {
        case .social: return String(localized: "Social")
        case .entertainment: return String(localized: "Entertainment")
        case .games: return String(localized: "Games")
        case .utilities: return String(localized: "Utilities")
        }
    }
}

enum SampleAppCatalog {
    static let apps: [SampleApp] = [
        SampleApp(id: "instagram", name: "Instagram", symbol: "camera.fill", tint: 0xD62976, category: .social),
        SampleApp(id: "tiktok", name: "TikTok", symbol: "music.note", tint: 0x25F4EE, category: .social),
        SampleApp(id: "x", name: "X", symbol: "xmark", tint: 0xE7E7E7, category: .social),
        SampleApp(id: "facebook", name: "Facebook", symbol: "f.cursive", tint: 0x1877F2, category: .social),
        SampleApp(id: "whatsapp", name: "WhatsApp", symbol: "phone.bubble.fill", tint: 0x25D366, category: .social),
        SampleApp(id: "reddit", name: "Reddit", symbol: "bubble.left.and.bubble.right.fill", tint: 0xFF4500, category: .social),
        SampleApp(id: "youtube", name: "YouTube", symbol: "play.rectangle.fill", tint: 0xFF0000, category: .entertainment),
        SampleApp(id: "netflix", name: "Netflix", symbol: "film.fill", tint: 0xE50914, category: .entertainment),
        SampleApp(id: "twitch", name: "Twitch", symbol: "tv.fill", tint: 0x9146FF, category: .entertainment),
        SampleApp(id: "spotify", name: "Spotify", symbol: "headphones", tint: 0x1DB954, category: .entertainment),
        SampleApp(id: "candy", name: "Candy Crush", symbol: "gamecontroller.fill", tint: 0xF0932B, category: .games),
        SampleApp(id: "clash", name: "Clash Royale", symbol: "crown.fill", tint: 0x3B82F6, category: .games),
        SampleApp(id: "safari", name: "Safari", symbol: "safari.fill", tint: 0x0A84FF, category: .utilities),
        SampleApp(id: "calculator", name: String(localized: "Calculator"), symbol: "plus.forwardslash.minus", tint: 0xFF9F0A, category: .utilities),
        SampleApp(id: "mail", name: String(localized: "Mail"), symbol: "envelope.fill", tint: 0x0A84FF, category: .utilities),
    ]

    static func app(id: String) -> SampleApp? {
        apps.first { $0.id == id }
    }

    static func apps(ids: [String]) -> [SampleApp] {
        ids.compactMap(app(id:))
    }

    /// Name of the sample behind an attempt hash, if it is one.
    static func name(forAttemptHash hash: String) -> String? {
        guard hash.hasPrefix("preview-") else { return nil }
        return app(id: String(hash.dropFirst("preview-".count)))?.name
    }

    static func summary(_ ids: [String]) -> String {
        let count = ids.count
        return count == 1 ? String(localized: "1 sample app") : String(localized: "\(count) sample apps")
    }
}

// MARK: - Icon

/// A rounded app-icon look-alike for a sample app.
@MainActor
struct SampleAppIcon: View {
    let app: SampleApp
    var size: CGFloat = 36

    var body: some View {
        RoundedRectangle(cornerRadius: size * 0.24, style: .continuous)
            .fill(
                LinearGradient(
                    colors: [app.color.opacity(0.95), app.color.opacity(0.6)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .overlay(
                Image(systemName: app.symbol)
                    .font(.system(size: size * 0.46, weight: .semibold))
                    .foregroundStyle(.white)
            )
            .frame(width: size, height: size)
            .accessibilityLabel(app.name)
    }
}

// MARK: - Picker

/// Stand-in for Apple's `FamilyActivityPicker` in preview mode.
@MainActor
struct SampleAppPicker: View {
    @Binding var selection: [String]
    @Environment(\.dismiss) private var dismiss
    @State private var draft: Set<String> = []

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Text("Preview mode: Apple's real app list only exists on an iPhone. Pick sample apps to try the full flow.")
                        .font(.footnote)
                        .foregroundStyle(HorosPalette.textSecondary)
                        .listRowBackground(HorosPalette.card)
                }
                ForEach(SampleAppCategory.allCases) { category in
                    Section(category.title) {
                        ForEach(SampleAppCatalog.apps.filter { $0.category == category }) { app in
                            row(app)
                        }
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(HorosPalette.background.ignoresSafeArea())
            .navigationTitle("Choose apps")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(HorosPalette.textSecondary)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        selection = SampleAppCatalog.apps.map(\.id).filter { draft.contains($0) }
                        dismiss()
                    }
                    .font(.headline)
                    .foregroundStyle(HorosPalette.gold)
                }
            }
            .onAppear { draft = Set(selection) }
        }
        .presentationBackground(HorosPalette.background)
        .preferredColorScheme(.dark)
    }

    private func row(_ app: SampleApp) -> some View {
        let isOn = draft.contains(app.id)
        return Button {
            if isOn { draft.remove(app.id) } else { draft.insert(app.id) }
        } label: {
            HStack(spacing: 12) {
                SampleAppIcon(app: app, size: 32)
                Text(app.name)
                    .foregroundStyle(HorosPalette.textPrimary)
                Spacer()
                Image(systemName: isOn ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(isOn ? HorosPalette.gold : HorosPalette.textTertiary)
            }
        }
        .buttonStyle(.plain)
        .listRowBackground(HorosPalette.card)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }
}
