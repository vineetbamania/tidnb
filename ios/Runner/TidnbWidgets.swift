import WidgetKit
import SwiftUI

// MARK: - Timeline Entry
struct TidnbWidgetEntry: TimelineEntry {
    let date: Date
    let freedomDays: String
    let savedAmount: String
    let streakLabel: String
    let vaultTitle: String
    let vaultVerdict: String
    let vaultPrice: String
    let vaultCountdown: String
    let vaultResisted: String
    let lockScreenSummary: String
}

// MARK: - Timeline Provider
struct TidnbWidgetProvider: TimelineProvider {
    let appGroupId = "group.com.tidnb.tidnb"

    func placeholder(in context: Context) -> TidnbWidgetEntry {
        TidnbWidgetEntry(
            date: Date(),
            freedomDays: "+7.8D",
            savedAmount: "INR 42,500 SAVED",
            streakLabel: "🔥 14-DAY STREAK",
            vaultTitle: "Sony A7 IV Camera",
            vaultVerdict: "[/// EMI TRAP ///]",
            vaultPrice: "INR 2,49,990",
            vaultCountdown: "28D 14H LEFT",
            vaultResisted: "⚡ 4 cravings resisted",
            lockScreenSummary: "+7.8 Freedom Days Won • Next unlock in 14D"
        )
    }

    func getSnapshot(in context: Context, completion: @escaping (TidnbWidgetEntry) -> Void) {
        completion(readEntry())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<TidnbWidgetEntry>) -> Void) {
        let entry = readEntry()
        let nextUpdate = Calendar.current.date(byAdding: .minute, value: 30, to: Date())!
        let timeline = Timeline(entries: [entry], policy: .after(nextUpdate))
        completion(timeline)
    }

    private func readEntry() -> TidnbWidgetEntry {
        let prefs = UserDefaults(suiteName: appGroupId)
        return TidnbWidgetEntry(
            date: Date(),
            freedomDays: prefs?.string(forKey: "headline_freedom_days") ?? "+0.0D",
            savedAmount: prefs?.string(forKey: "headline_saved_amount") ?? "INR 0 SAVED",
            streakLabel: prefs?.string(forKey: "restraint_streak_label") ?? "🔥 0-DAY STREAK",
            vaultTitle: prefs?.string(forKey: "vault_title") ?? "VAULT CLEAR",
            vaultVerdict: prefs?.string(forKey: "vault_verdict") ?? "[/// ZERO LOCKS ///]",
            vaultPrice: prefs?.string(forKey: "vault_price") ?? "INR 0",
            vaultCountdown: prefs?.string(forKey: "vault_countdown") ?? "ALL CLEAR",
            vaultResisted: prefs?.string(forKey: "vault_resisted_count") ?? "⚡ 0 cravings resisted",
            lockScreenSummary: prefs?.string(forKey: "lock_screen_summary") ?? "+0.0 Freedom Days Won • Vault clear"
        )
    }
}

// MARK: - Small Widget (2x2) View
struct TidnbSmallWidgetView: View {
    let entry: TidnbWidgetEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text("TIDNB")
                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                    .foregroundColor(.white)
                Text("● LIVE")
                    .font(.system(size: 8, weight: .bold, design: .monospaced))
                    .foregroundColor(Color(red: 0.8, green: 1.0, blue: 0.0))
            }
            Spacer()
            Text(entry.freedomDays)
                .font(.system(size: 24, weight: .black, design: .monospaced))
                .foregroundColor(Color(red: 0.8, green: 1.0, blue: 0.0))
            Text(entry.savedAmount)
                .font(.system(size: 9, weight: .bold, design: .monospaced))
                .foregroundColor(.white)
            Spacer()
            Text(entry.streakLabel)
                .font(.system(size: 9, weight: .medium, design: .monospaced))
                .foregroundColor(.gray)
        }
        .padding(12)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .background(Color(red: 0.04, green: 0.04, blue: 0.04))
    }
}

// MARK: - Medium Widget (4x2) View
struct TidnbMediumWidgetView: View {
    let entry: TidnbWidgetEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text("ACTIVE COOLING VAULT")
                    .font(.system(size: 9, weight: .bold, design: .monospaced))
                    .foregroundColor(.gray)
                Spacer()
                Text(entry.vaultCountdown)
                    .font(.system(size: 9, weight: .bold, design: .monospaced))
                    .foregroundColor(Color(red: 0.8, green: 1.0, blue: 0.0))
            }
            Divider().background(Color(white: 0.2))
            HStack {
                Text(entry.vaultTitle)
                    .font(.system(size: 12, weight: .bold, design: .monospaced))
                    .foregroundColor(.white)
                    .lineLimit(1)
                Spacer()
                Text(entry.vaultVerdict)
                    .font(.system(size: 8, weight: .bold, design: .monospaced))
                    .foregroundColor(Color(red: 1.0, green: 0.33, blue: 0.33))
            }
            Text(entry.vaultPrice)
                .font(.system(size: 11, weight: .bold, design: .monospaced))
                .foregroundColor(Color(red: 0.8, green: 1.0, blue: 0.0))
            Spacer()
            Divider().background(Color(white: 0.2))
            HStack {
                Text(entry.vaultResisted)
                    .font(.system(size: 8, weight: .medium, design: .monospaced))
                    .foregroundColor(.gray)
                Spacer()
                Link(destination: URL(string: "tidnb://log_urge")!) {
                    Text("[+ LOG URGE]")
                        .font(.system(size: 8, weight: .bold, design: .monospaced))
                        .foregroundColor(Color(red: 0.8, green: 1.0, blue: 0.0))
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color(white: 0.12))
                }
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .background(Color(red: 0.04, green: 0.04, blue: 0.04))
    }
}

// MARK: - Lock Screen Accessory View
struct TidnbAccessoryView: View {
    let entry: TidnbWidgetEntry
    @Environment(\.widgetFamily) var family

    var body: some View {
        switch family {
        case .accessoryCircular:
            VStack {
                Text("TIDNB")
                    .font(.system(size: 8, weight: .bold, design: .monospaced))
                Text(entry.freedomDays)
                    .font(.system(size: 14, weight: .black, design: .monospaced))
            }
        case .accessoryInline:
            Text(entry.lockScreenSummary)
                .font(.system(size: 10, design: .monospaced))
        default:
            Text(entry.freedomDays)
        }
    }
}
