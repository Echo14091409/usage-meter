import Foundation

/// What the menu bar item shows: which limits, and whether they sit side by side or take turns.
/// Pure functions, so the tests can check them without AppKit.
enum Bar {
    static let five = "five", week = "week"
    static func modelKey(_ name: String) -> String { "model:" + name }

    /// Seconds per limit when cycling; 0 = all selected limits side by side.
    static let cycleChoices = [0, 3, 5, 10]

    struct Entry: Equatable {
        var key: String
        var label: String       // "5h", "wk", "Fable"
        var used: Double
    }

    /// The limits that can be picked for this reading, in panel order (model limits only when the plan has them).
    static func choices(_ snap: LimitSnapshot?) -> [(key: String, name: String)] {
        var out = [(key: five, name: "5-hour"), (key: week, name: "Weekly")]
        for m in snap?.models ?? [] { out.append((modelKey(m.name), m.name)) }
        return out
    }

    /// The selected limits that have a fresh figure, in panel order. A window that has reset counts as 0 %.
    /// Nothing for a reading older than `staleAfter` (a model figure is dated on its own).
    static func entries(_ snap: LimitSnapshot?, selected: [String], now: Date = Date(),
                        staleAfter: TimeInterval = 20 * 60) -> [Entry] {
        guard let snap = snap, now.timeIntervalSince(snap.asOf) <= staleAfter else { return [] }
        func used(_ w: Window) -> Double { w.resetDate < now ? 0 : w.used_percentage }
        var out: [Entry] = []
        if selected.contains(five), let w = snap.five_hour { out.append(Entry(key: five, label: "5h", used: used(w))) }
        if selected.contains(week), let w = snap.seven_day { out.append(Entry(key: week, label: "wk", used: used(w))) }
        for m in snap.models ?? [] where selected.contains(modelKey(m.name)) && now.timeIntervalSince(m.asOf) <= staleAfter {
            out.append(Entry(key: modelKey(m.name), label: m.name, used: used(m.window)))
        }
        return out
    }

    /// One entry as menu bar text. The label is left out when only the 5-hour limit is picked,
    /// which keeps the bar as it always was (" 12%").
    static func text(_ e: Entry, selected: [String]) -> String {
        let pct = "\(Int(e.used.rounded()))%"
        return selected == [five] ? " " + pct : " \(e.label) \(pct)"
    }

    /// What to draw now: the text beside the gauge and the needle's limit.
    /// `cycle` > 0 shows one limit at a time, moving on every `cycle` seconds (`tick` counts those steps).
    static func show(_ entries: [Entry], selected: [String], cycle: Int, tick: Int) -> (text: String, needle: Double?) {
        guard !entries.isEmpty else { return ("", nil) }
        if cycle > 0 && entries.count > 1 {
            let e = entries[((tick % entries.count) + entries.count) % entries.count]
            return (text(e, selected: selected), e.used / 100)
        }
        let all = entries.map { text($0, selected: selected).dropFirst() }.joined(separator: " · ")
        return (" " + all, entries[0].used / 100)
    }

    /// Every text a cycle can show, so the item can be as wide as the widest and not jump.
    static func allTexts(_ entries: [Entry], selected: [String], cycle: Int) -> [String] {
        guard cycle > 0 && entries.count > 1 else { return [show(entries, selected: selected, cycle: 0, tick: 0).text] }
        return entries.map { text($0, selected: selected) }
    }

    /// The saved choice; an empty or missing list falls back to the 5-hour limit.
    static func load(_ saved: [String]?) -> [String] {
        let s = saved ?? []
        return s.isEmpty ? [five] : s
    }
}
