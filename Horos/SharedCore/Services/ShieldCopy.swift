import Foundation

/// The words on the block screen. Shared by the real shield (the
/// ShieldConfiguration extension) and the simulated one in preview mode, so
/// both always say exactly the same thing.
enum ShieldCopy {
    static var title: String { "HOROS" }
    static var primaryButton: String { String(localized: "Hold the line") }
    static var secondaryButton: String { String(localized: "Return to stillness") }

    static func subtitle(
        targetName: String?,
        kind: BlockedTargetKind,
        attemptsToday: Int,
        attemptsForTarget: Int,
        streak: Int,
        session: QuickSessionState,
        now: Date = Date()
    ) -> String {
        let name: String
        if let targetName, !targetName.isEmpty {
            name = targetName
        } else {
            name = kind == .webDomain ? String(localized: "This site") : String(localized: "This app")
        }

        var lines: [String] = []
        lines.append(String(localized: "\(name) lies beyond the threshold."))

        switch attemptsToday {
        case 0:
            lines.append(String(localized: "This is your first attempt to cross this boundary today."))
        case 1:
            lines.append(String(localized: "You have tried to cross this boundary once today."))
        default:
            lines.append(String(localized: "You have tried to cross this boundary \(attemptsToday) times today."))
        }

        if attemptsForTarget > 0, attemptsForTarget != attemptsToday {
            lines.append(String(localized: "\(attemptsForTarget) of them were for \(name)."))
        }

        if session.isActive, let remaining = session.remaining(at: now) {
            lines.append(String(localized: "Quick session ends in \(DurationFormatter.compact(remaining))."))
        } else if session.isActive, session.isIndefinite {
            lines.append(String(localized: "A quick session is running until you end it."))
        }

        if streak > 1 {
            lines.append(String(localized: "Streak: \(streak) days of sovereignty."))
        }

        return lines.joined(separator: "\n")
    }
}
