import SwiftUI
@preconcurrency import DeviceActivity

/// Tab 3 — blocked-attempt analytics and real Screen Time usage.
@MainActor
struct SovereigntyView: View {
    @Environment(AppState.self) private var appState
    @State private var showResetConfirmation = false
    @State private var showAbout = false

    var body: some View {
        let model = appState.analytics
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    ScreenHeader(title: "Sovereignty")
                    statGrid(model)
                    AttemptsChartView(series: model.series, peak: model.peakDay)
                    ScreenTimeReportCard(
                        filter: model.reportFilter,
                        selectionSummary: model.reportSelectionSummary,
                        isPreview: appState.authorization.status == .simulatorPreview
                    )
                    RecentAttemptsList(events: model.recentEvents)
                }
                .padding(16)
            }
            .refreshable { await MainActor.run { model.refresh() } }
            .horosScreen()
            .horosTabTitle("Sovereignty")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Button {
                            showAbout = true
                        } label: {
                            Label("Privacy & about", systemImage: "info.circle")
                        }
                        Button(role: .destructive) {
                            showResetConfirmation = true
                        } label: {
                            Label("Reset attempt history", systemImage: "trash")
                        }
                        Button(role: .destructive) {
                            appState.engine.clearAllShields()
                            appState.refreshAll()
                        } label: {
                            Label("Lift every shield now", systemImage: "shield.slash")
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                            .font(.headline)
                    }
                    .accessibilityLabel("More")
                }
            }
            .sheet(isPresented: $showAbout) { AboutView() }
            .confirmationDialog("Reset attempt history?", isPresented: $showResetConfirmation, titleVisibility: .visible) {
                Button("Reset", role: .destructive) { model.resetHistory() }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("Counters, the 7-day chart and your streak start again from zero.")
            }
            .onAppear { model.refresh(previewMode: appState.authorization.status == .simulatorPreview) }
        }
    }

    private func statGrid(_ model: AnalyticsViewModel) -> some View {
        VStack(spacing: 12) {
            StatTile(
                title: "Blocked attempts today",
                value: "\(model.attemptsToday)",
                caption: changeCaption(model.dayOverDayChange),
                systemImage: "hand.raised.fill"
            )
            HStack(spacing: 12) {
                StatTile(
                    title: "Streak",
                    value: String(localized: "\(model.streak)d"),
                    caption: model.streak == 0 ? String(localized: "Raise a shield to begin") : String(localized: "consecutive protected days"),
                    systemImage: "flame.fill"
                )
                StatTile(
                    title: "This week",
                    value: "\(model.attemptsThisWeek)",
                    caption: "attempts in 7 days",
                    systemImage: "calendar"
                )
            }
        }
    }

    private func changeCaption(_ change: Double?) -> String {
        guard let change else { return String(localized: "No attempts yesterday to compare with") }
        let percent = abs(Int((change * 100).rounded()))
        if change < 0 { return String(localized: "\(percent)% fewer than yesterday") }
        if change > 0 { return String(localized: "\(percent)% more than yesterday") }
        return String(localized: "Same as yesterday")
    }
}

// MARK: - Attempts chart

@MainActor
struct AttemptsChartView: View {
    let series: [DailyAttemptCount]
    let peak: DailyAttemptCount?

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(
                title: "Last 7 days",
                subtitle: peak.map { String(localized: "Peak \($0.count) on \($0.date.formatted(.dateTime.weekday(.wide)))") }
                    ?? String(localized: "Blocked attempts per day")
            )
            AttemptsBarChart(series: series)
                .frame(height: 170)
        }
        .horosCard()
    }
}

// MARK: - Recent attempts

@MainActor
struct RecentAttemptsList: View {
    let events: [BlockAttemptEvent]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(
                title: "Today's attempts",
                subtitle: events.isEmpty ? String(localized: "Nothing intercepted yet") : String(localized: "Most recent first")
            )
            if events.isEmpty {
                HStack(spacing: 10) {
                    Image(systemName: "checkmark.seal")
                        .foregroundStyle(HorosPalette.success)
                    Text("The threshold has held all day.")
                        .font(.subheadline)
                        .foregroundStyle(HorosPalette.textSecondary)
                }
            } else {
                ForEach(events) { event in
                    HStack(spacing: 12) {
                        Image(systemName: icon(for: event.kind))
                            .foregroundStyle(HorosPalette.gold)
                            .frame(width: 22)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(verbatim: "\(event.kind.label) · \(event.button == .primary ? String(localized: "held the line") : String(localized: "returned"))")
                                .font(.subheadline)
                                .foregroundStyle(HorosPalette.textPrimary)
                            Text(verbatim: SampleAppCatalog.name(forAttemptHash: event.tokenHash)
                                 ?? String(localized: "Target \(String(event.tokenHash.prefix(8)))"))
                                .font(.caption2)
                                .foregroundStyle(HorosPalette.textTertiary)
                                .monospaced()
                        }
                        Spacer()
                        Text(event.timestamp.formatted(date: .omitted, time: .shortened))
                            .font(.caption)
                            .foregroundStyle(HorosPalette.textSecondary)
                            .monospacedDigit()
                    }
                    .padding(.vertical, 2)
                    if event.id != events.last?.id {
                        Divider().overlay(HorosPalette.border)
                    }
                }
            }
        }
        .horosCard()
    }

    private func icon(for kind: BlockedTargetKind) -> String {
        switch kind {
        case .application: return "app.badge"
        case .category: return "square.grid.2x2"
        case .webDomain: return "globe"
        }
    }
}
