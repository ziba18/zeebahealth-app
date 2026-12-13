// The home-screen widget: her next medicine and appointment reminders.
//
// It reads what the app handed over through the flow_widget package (lib/utils/platform/home_widget.dart): the
// App Group's UserDefaults, keys "flow_widget.data.<name>", each JSON data {"t": type, "v": value}. Only
// reminder times and a word for each ("Medicine", "Appointment", or her own label when she switched names on)
// are there. Nothing from her record ever is.
//
// Light and dark: follows the phone unless the app is set to Light or Dark, then it follows the app.
// Colours mirror lib/styles/tokens.dart.
//
// NOT part of the Xcode project yet: see ios/ZeebaWidget/README.md.
import SwiftUI
import WidgetKit

private let appGroup = "group.com.zeebahealth.app"

struct Upcoming: Hashable {
    let at: Date
    let title: String
}

struct WidgetWords {
    var heading = "Coming up"
    var empty = "No reminders set."
    var today = "Today"
    var tomorrow = "Tomorrow"
    // The three buttons that start an entry (medium size).
    var pain = "Pain"
    var note = "Note"
    var bleeding = "Bleeding"
}

struct Handover {
    var upcoming: [Upcoming] = []
    var theme = "system"
    var words = WidgetWords()

    static func read() -> Handover {
        let defaults = UserDefaults(suiteName: appGroup)
        func value(_ key: String) -> String? {
            guard let data = defaults?.data(forKey: "flow_widget.data." + key),
                  let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any]
            else { return nil }
            return object["v"] as? String
        }
        var out = Handover()
        out.theme = value("theme") ?? "system"
        out.words.heading = value("w_heading") ?? out.words.heading
        out.words.empty = value("w_empty") ?? out.words.empty
        out.words.today = value("w_today") ?? out.words.today
        out.words.tomorrow = value("w_tomorrow") ?? out.words.tomorrow
        out.words.pain = value("w_pain") ?? out.words.pain
        out.words.note = value("w_note") ?? out.words.note
        out.words.bleeding = value("w_bleeding") ?? out.words.bleeding
        if let raw = value("entries"), let data = raw.data(using: .utf8),
           let list = try? JSONSerialization.jsonObject(with: data) as? [[String: Any]] {
            out.upcoming = list.compactMap { item in
                guard let ms = (item["at"] as? NSNumber)?.doubleValue else { return nil }
                return Upcoming(at: Date(timeIntervalSince1970: ms / 1000), title: item["title"] as? String ?? "")
            }.sorted { $0.at < $1.at }
        }
        return out
    }
}

struct ReminderEntry: TimelineEntry {
    let date: Date
    let upcoming: [Upcoming]
    let theme: String
    let words: WidgetWords
}

struct ReminderProvider: TimelineProvider {
    func placeholder(in context: Context) -> ReminderEntry {
        ReminderEntry(date: Date(), upcoming: [], theme: "system", words: WidgetWords())
    }

    func getSnapshot(in context: Context, completion: @escaping (ReminderEntry) -> Void) {
        completion(entry(at: Date(), from: Handover.read()))
    }

    /// One entry now, and one just after each reminder's time, so a reminder leaves the widget when it has
    /// happened without the app having to run.
    func getTimeline(in context: Context, completion: @escaping (Timeline<ReminderEntry>) -> Void) {
        let handover = Handover.read()
        let now = Date()
        var moments = [now]
        moments += handover.upcoming.map { $0.at.addingTimeInterval(1) }.filter { $0 > now }
        let entries = moments.map { entry(at: $0, from: handover) }
        completion(Timeline(entries: entries, policy: .after(now.addingTimeInterval(6 * 3600))))
    }

    private func entry(at date: Date, from handover: Handover) -> ReminderEntry {
        ReminderEntry(
            date: date,
            upcoming: handover.upcoming.filter { $0.at > date },
            theme: handover.theme,
            words: handover.words
        )
    }
}

struct Palette {
    let top, bottom, ink, ink2, accent: Color

    static let light = Palette(
        top: .white,
        bottom: Color(red: 0xF7 / 255, green: 0xE3 / 255, blue: 0xE2 / 255),
        ink: Color(red: 0x2E / 255, green: 0x12 / 255, blue: 0x18 / 255),
        ink2: Color(red: 0x6A / 255, green: 0x54 / 255, blue: 0x4D / 255),
        accent: Color(red: 0x7A / 255, green: 0x1B / 255, blue: 0x38 / 255)
    )
    static let dark = Palette(
        top: Color(red: 0x2E / 255, green: 0x1C / 255, blue: 0x23 / 255),
        bottom: Color(red: 0x18 / 255, green: 0x0E / 255, blue: 0x12 / 255),
        ink: Color(red: 0xFB / 255, green: 0xF0 / 255, blue: 0xF3 / 255),
        ink2: Color(red: 0xCB / 255, green: 0xB0 / 255, blue: 0xB8 / 255),
        accent: Color(red: 0xFF / 255, green: 0x9D / 255, blue: 0xB6 / 255)
    )
}

struct ReminderWidgetView: View {
    let entry: ReminderEntry
    @Environment(\.colorScheme) private var phoneScheme
    @Environment(\.widgetFamily) private var family

    private var palette: Palette {
        switch entry.theme {
        case "light": return .light
        case "dark": return .dark
        default: return phoneScheme == .dark ? .dark : .light
        }
    }

    private func clock(_ date: Date) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_GB")
        f.dateFormat = "HH:mm"
        return f.string(from: date)
    }

    private func day(_ date: Date) -> String {
        let calendar = Calendar.current
        // Relative to the entry's own moment, so "Today" turns into the right word after midnight.
        if calendar.isDate(date, inSameDayAs: entry.date) { return entry.words.today }
        if let next = calendar.date(byAdding: .day, value: 1, to: entry.date),
           calendar.isDate(date, inSameDayAs: next) { return entry.words.tomorrow }
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_GB")
        f.dateFormat = "EEE d MMM"
        return f.string(from: date)
    }

    var body: some View {
        if #available(iOSApplicationExtension 16.0, *), family == .accessoryRectangular {
            lockScreen
        } else {
            card
        }
    }

    /// Lock screen (iOS 16+): one line of time, one of what. Drawn by the system in its own tint.
    private var lockScreen: some View {
        VStack(alignment: .leading, spacing: 1) {
            if let first = entry.upcoming.first {
                Text("\(day(first.at)) \(clock(first.at))").font(.headline)
                Text(first.title).font(.subheadline)
            } else {
                Text(entry.words.heading).font(.headline)
                Text(entry.words.empty).font(.caption)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .modifier(WidgetBackground(palette: nil))
    }

    /// One button of the medium widget: opens the app straight on that entry (zeebahealth://widget/<action>,
    /// taken by the app's SceneDelegate). The same three for everyone; they say nothing about her.
    private func action(_ name: String, _ label: String, _ symbol: String, _ p: Palette) -> some View {
        Link(destination: URL(string: "zeebahealth://widget/\(name)")!) {
            HStack(spacing: 5) {
                Image(systemName: symbol).font(.system(size: 12, weight: .semibold))
                Text(label).font(.caption.weight(.semibold)).lineLimit(1).minimumScaleFactor(0.8)
            }
            .foregroundColor(p.accent)
            .frame(maxWidth: .infinity, minHeight: 34)
            .background(p.accent.opacity(0.12))
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
        .accessibilityLabel(label)
    }

    private var card: some View {
        let p = palette
        // Medium: the reminders, then the three buttons. Small: iOS gives a small widget one tap target only,
        // so it stays the reminders and opens the app.
        return VStack(spacing: 8) {
            reminders(p)
            if family == .systemMedium {
                HStack(spacing: 6) {
                    action("pain", entry.words.pain, "bolt.fill", p)
                    action("note", entry.words.note, "pencil", p)
                    action("bleeding", entry.words.bleeding, "drop.fill", p)
                }
            }
        }
        .modifier(WidgetBackground(palette: p))
    }

    private func reminders(_ p: Palette) -> some View {
        let big: CGFloat = family == .systemMedium ? 24 : 32
        return HStack(alignment: .top, spacing: 14) {
            VStack(alignment: .leading, spacing: 0) {
                HStack(spacing: 8) {
                    Image(systemName: "bell.fill")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(width: 28, height: 28)
                        .background(
                            LinearGradient(
                                colors: [Palette.light.accent, Color(red: 0xA8 / 255, green: 0x28 / 255, blue: 0x4C / 255)],
                                startPoint: .topLeading, endPoint: .bottomTrailing
                            )
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                        .accessibilityHidden(true)
                    Text(entry.words.heading.uppercased())
                        .font(.caption2.weight(.bold))
                        .kerning(0.6)
                        .foregroundColor(p.ink2)
                        .lineLimit(1)
                }
                Spacer(minLength: 6)
                if let first = entry.upcoming.first {
                    Text(clock(first.at))
                        .font(.system(size: big, weight: .bold, design: .rounded))
                        .foregroundColor(p.ink)
                        .minimumScaleFactor(0.7)
                        .lineLimit(1)
                    Text("\(day(first.at)) · \(first.title)")
                        .font(.footnote.weight(.semibold))
                        .foregroundColor(p.accent)
                        .lineLimit(1)
                } else {
                    Text(entry.words.empty)
                        .font(.footnote)
                        .foregroundColor(p.ink2)
                        .lineLimit(3)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            if family == .systemMedium, entry.upcoming.count > 1 {
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(Array(entry.upcoming.dropFirst().prefix(2)), id: \.self) { item in
                        VStack(alignment: .leading, spacing: 1) {
                            Text("\(day(item.at)) \(clock(item.at))")
                                .font(.caption.weight(.semibold))
                                .foregroundColor(p.ink)
                            Text(item.title)
                                .font(.caption)
                                .foregroundColor(p.ink2)
                        }
                        .lineLimit(1)
                    }
                    Spacer(minLength: 0)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }
}

/// iOS 17 wants the background handed to the system; earlier versions draw it behind the padded content.
struct WidgetBackground: ViewModifier {
    let palette: Palette?

    @ViewBuilder private var fill: some View {
        if let p = palette {
            LinearGradient(colors: [p.top, p.bottom], startPoint: .top, endPoint: .bottom)
        } else {
            Color.clear
        }
    }

    func body(content: Content) -> some View {
        if #available(iOSApplicationExtension 17.0, *) {
            content.containerBackground(for: .widget) { fill }
        } else {
            content.padding(14).background(fill)
        }
    }
}

@main
struct ZeebaRemindersWidget: Widget {
    // Must match `_iosKind` in lib/utils/platform/home_widget.dart.
    let kind = "ZeebaRemindersWidget"

    private var families: [WidgetFamily] {
        if #available(iOSApplicationExtension 16.0, *) {
            return [.systemSmall, .systemMedium, .accessoryRectangular]
        }
        return [.systemSmall, .systemMedium]
    }

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: ReminderProvider()) { entry in
            ReminderWidgetView(entry: entry)
        }
        .configurationDisplayName("Zeeba Health")
        .description("Add pain, a note or bleeding in one tap, and see your next reminders.")
        .supportedFamilies(families)
    }
}
