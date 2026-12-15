import SwiftUI
@preconcurrency import FamilyControls

/// Shows what is currently selected for blocking: counts plus a strip of app
/// and category icons rendered through the privacy-preserving `Label(token)`.
/// In Simulator preview mode it shows the chosen sample apps instead.
@MainActor
struct SelectionSummaryView: View {
    let selection: FamilyActivitySelection
    var previewAppIDs: [String] = []
    var emptyMessage = "Nothing selected yet"

    private var sampleApps: [SampleApp] { SampleAppCatalog.apps(ids: previewAppIDs) }
    private var isEmpty: Bool { FamilyActivitySelectionCoder.isEmpty(selection) && sampleApps.isEmpty }

    private var summary: String {
        var parts: [String] = []
        if !FamilyActivitySelectionCoder.isEmpty(selection) {
            parts.append(FamilyActivitySelectionCoder.summary(selection))
        }
        if !sampleApps.isEmpty {
            parts.append(SampleAppCatalog.summary(previewAppIDs))
        }
        return parts.joined(separator: " · ")
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            if isEmpty {
                HStack(spacing: 10) {
                    Image(systemName: "app.dashed")
                        .foregroundStyle(HorosPalette.textTertiary)
                    Text(verbatim: loc(emptyMessage))
                        .font(.subheadline)
                        .foregroundStyle(HorosPalette.textSecondary)
                }
            } else {
                Text(verbatim: summary)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(HorosPalette.textPrimary)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        ForEach(sampleApps) { app in
                            SampleAppIcon(app: app)
                        }
                        ForEach(Array(selection.applicationTokens.prefix(12)), id: \.self) { token in
                            Label(token)
                                .labelStyle(.iconOnly)
                                .frame(width: 36, height: 36)
                        }
                        ForEach(Array(selection.categoryTokens.prefix(8)), id: \.self) { token in
                            Label(token)
                                .labelStyle(.iconOnly)
                                .frame(width: 36, height: 36)
                        }
                        if selection.webDomainTokens.count > 0 {
                            Image(systemName: "globe")
                                .font(.title3)
                                .foregroundStyle(HorosPalette.gold)
                                .frame(width: 36, height: 36)
                        }
                    }
                    .padding(.vertical, 2)
                }
            }
        }
    }
}
