// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import Foundation

/// The "On a schedule" Keep Awake condition (#4677): one range of hours on a
/// set of weekdays. Plain functions over a calendar and a date, so every rule
/// (overnight ranges, the next start or end, daylight saving days) is tested
/// without waiting for a clock.
enum KeepAwakeSchedule {
    static let minutesPerDay = 24 * 60
    /// Monday to Friday, as Calendar weekdays (1 = Sunday … 7 = Saturday).
    static let defaultWeekdays: Set<Int> = [2, 3, 4, 5, 6]
    static let defaultStartMinute = 9 * 60
    static let defaultEndMinute = 18 * 60
    static let defaultWeekdayMask = mask(for: defaultWeekdays)

    // MARK: Stored values

    /// Weekdays are stored as one bit each, bit 0 for Sunday, so the whole
    /// choice is a single number in settings backup.
    static func mask(for weekdays: Set<Int>) -> Int {
        weekdays.filter { (1...7).contains($0) }.reduce(0) { $0 | (1 << ($1 - 1)) }
    }

    static func weekdays(mask: Int) -> Set<Int> {
        Set((1...7).filter { mask & (1 << ($0 - 1)) != 0 })
    }

    static func sanitizedMinute(_ value: Int) -> Int {
        min(max(value, 0), minutesPerDay - 1)
    }

    /// A schedule with no day, or the same start and end, can never hold. It
    /// does not count as switched on, the way an empty app list does not, so
    /// All is not left waiting for a condition that cannot be met.
    static func isConfigured(weekdays: Set<Int>, startMinute: Int, endMinute: Int) -> Bool {
        !weekdays.isEmpty && sanitizedMinute(startMinute) != sanitizedMinute(endMinute)
    }

    /// The weekdays in the order the person's calendar shows a week.
    static func orderedWeekdays(firstWeekday: Int) -> [Int] {
        let first = (1...7).contains(firstWeekday) ? firstWeekday : 1
        return (0..<7).map { (first - 1 + $0) % 7 + 1 }
    }

    // MARK: Evaluation

    /// Whether `date` falls inside the scheduled hours. An end earlier than
    /// the start runs past midnight and belongs to the day it starts on, so
    /// Friday 22:00–06:00 covers early Saturday but not early Friday.
    static func contains(_ date: Date, weekdays: Set<Int>, startMinute: Int, endMinute: Int,
                         calendar: Calendar = .current) -> Bool {
        guard isConfigured(weekdays: weekdays, startMinute: startMinute, endMinute: endMinute) else {
            return false
        }
        let start = sanitizedMinute(startMinute)
        let end = sanitizedMinute(endMinute)
        let parts = calendar.dateComponents([.weekday, .hour, .minute], from: date)
        guard let weekday = parts.weekday else { return false }
        let minute = (parts.hour ?? 0) * 60 + (parts.minute ?? 0)
        if start < end {
            return weekdays.contains(weekday) && minute >= start && minute < end
        }
        let previous = (weekday + 5) % 7 + 1
        return (weekdays.contains(weekday) && minute >= start)
            || (weekdays.contains(previous) && minute < end)
    }

    /// The next moment after `date` at which `contains` changes, or nil when
    /// it never does. The manager sets one timer for it instead of polling.
    static func nextChange(after date: Date, weekdays: Set<Int>, startMinute: Int, endMinute: Int,
                           calendar: Calendar = .current) -> Date? {
        guard isConfigured(weekdays: weekdays, startMinute: startMinute, endMinute: endMinute) else {
            return nil
        }
        let inside = contains(date, weekdays: weekdays, startMinute: startMinute,
                              endMinute: endMinute, calendar: calendar)
        let startOfDay = calendar.startOfDay(for: date)
        var boundaries: [Date] = []
        for offset in -1...8 {
            guard let day = calendar.date(byAdding: .day, value: offset, to: startOfDay) else { continue }
            for minute in [sanitizedMinute(startMinute), sanitizedMinute(endMinute)] {
                // A wall time skipped by a daylight saving change moves to the
                // next valid time, so the boundary still happens that day.
                if let boundary = calendar.date(bySettingHour: minute / 60, minute: minute % 60,
                                                second: 0, of: day, matchingPolicy: .nextTime,
                                                repeatedTimePolicy: .first, direction: .forward),
                   boundary > date {
                    boundaries.append(boundary)
                }
            }
        }
        return boundaries.sorted().first { boundary in
            contains(boundary, weekdays: weekdays, startMinute: startMinute,
                     endMinute: endMinute, calendar: calendar) != inside
        }
    }

    /// Minutes after midnight for a picked wall time, and back, for the
    /// hour and minute fields in settings.
    static func minute(of date: Date, calendar: Calendar = .current) -> Int {
        let parts = calendar.dateComponents([.hour, .minute], from: date)
        return sanitizedMinute((parts.hour ?? 0) * 60 + (parts.minute ?? 0))
    }

    static func date(forMinute minute: Int, on day: Date = Date(), calendar: Calendar = .current) -> Date {
        let minute = sanitizedMinute(minute)
        return calendar.date(bySettingHour: minute / 60, minute: minute % 60, second: 0, of: day) ?? day
    }
}
