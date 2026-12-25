// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import Foundation

/// "On a schedule" as a Keep Awake condition (#4677).
enum KeepAwakeScheduleTests {
    private static let berlin: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Berlin")!
        return calendar
    }()

    private static func at(_ year: Int, _ month: Int, _ day: Int, _ hour: Int, _ minute: Int) -> Date {
        berlin.date(from: DateComponents(year: year, month: month, day: day, hour: hour, minute: minute))!
    }

    static func run(_ suite: TestSuite) {
        let weekdays = KeepAwakeSchedule.defaultWeekdays
        let registered = Defaults.registeredDefaults

        // MARK: Defaults and backup

        suite.expect(registered[DefaultsKey.keepAwakeSchedule] as? Bool == false,
                     "the schedule condition is opt-in")
        suite.expect(registered[DefaultsKey.keepAwakeScheduleWeekdays] as? Int == KeepAwakeSchedule.mask(for: [2, 3, 4, 5, 6]),
                     "the schedule starts on Monday to Friday")
        suite.expect(registered[DefaultsKey.keepAwakeScheduleStartMinute] as? Int == 9 * 60
                        && registered[DefaultsKey.keepAwakeScheduleEndMinute] as? Int == 18 * 60,
                     "the schedule starts at 9:00 to 18:00")
        let exported = SettingsBackupSupport.exportKeys()
        suite.expect([DefaultsKey.keepAwakeSchedule, DefaultsKey.keepAwakeScheduleWeekdays,
                      DefaultsKey.keepAwakeScheduleStartMinute, DefaultsKey.keepAwakeScheduleEndMinute]
                        .allSatisfy(exported.contains),
                     "every schedule setting follows settings backups")

        // MARK: Stored values

        suite.expect(KeepAwakeSchedule.weekdays(mask: KeepAwakeSchedule.mask(for: [1, 4, 7])) == [1, 4, 7],
                     "weekdays survive the stored bit mask")
        suite.expect(KeepAwakeSchedule.mask(for: [0, 8, 2]) == KeepAwakeSchedule.mask(for: [2]),
                     "weekdays outside Sunday to Saturday are dropped")
        suite.expect(KeepAwakeSchedule.weekdays(mask: 0).isEmpty, "no bits means no days")
        suite.expect(KeepAwakeSchedule.sanitizedMinute(-5) == 0 && KeepAwakeSchedule.sanitizedMinute(5000) == 1439,
                     "stored minutes stay inside one day")
        suite.expect(KeepAwakeSchedule.orderedWeekdays(firstWeekday: 2) == [2, 3, 4, 5, 6, 7, 1]
                        && KeepAwakeSchedule.orderedWeekdays(firstWeekday: 1) == [1, 2, 3, 4, 5, 6, 7]
                        && KeepAwakeSchedule.orderedWeekdays(firstWeekday: 9) == [1, 2, 3, 4, 5, 6, 7],
                     "day chips follow the calendar's first weekday")
        let nine = KeepAwakeSchedule.date(forMinute: 9 * 60 + 30, calendar: berlin)
        suite.expect(KeepAwakeSchedule.minute(of: nine, calendar: berlin) == 9 * 60 + 30,
                     "a picked time maps to minutes and back")

        // MARK: Inside the hours

        func inside(_ date: Date, _ days: Set<Int> = weekdays, _ start: Int = 540, _ end: Int = 1080) -> Bool {
            KeepAwakeSchedule.contains(date, weekdays: days, startMinute: start, endMinute: end, calendar: berlin)
        }
        // 2026-12-28 is a Monday, 2027-01-01 a Friday, 2027-01-02 a Saturday.
        suite.expect(inside(at(2026, 12, 28, 9, 0)), "the start minute is inside")
        suite.expect(!inside(at(2026, 12, 28, 8, 59)), "a minute before the start is outside")
        suite.expect(inside(at(2026, 12, 28, 17, 59)) && !inside(at(2026, 12, 28, 18, 0)),
                     "the end minute is outside")
        suite.expect(!inside(at(2027, 1, 2, 12, 0)), "an unchosen day is outside")

        let friday: Set<Int> = [6]
        suite.expect(inside(at(2027, 1, 1, 23, 0), friday, 22 * 60, 6 * 60),
                     "an overnight range covers its evening")
        suite.expect(inside(at(2027, 1, 2, 5, 59), friday, 22 * 60, 6 * 60),
                     "an overnight range runs into the next morning")
        suite.expect(!inside(at(2027, 1, 2, 6, 0), friday, 22 * 60, 6 * 60),
                     "an overnight range ends at its end time")
        suite.expect(!inside(at(2027, 1, 1, 5, 0), friday, 22 * 60, 6 * 60),
                     "an overnight range belongs to the day it starts on")

        suite.expect(!KeepAwakeSchedule.isConfigured(weekdays: [], startMinute: 540, endMinute: 1080)
                        && !inside(at(2026, 12, 28, 12, 0), []),
                     "a schedule with no day never holds")
        suite.expect(!KeepAwakeSchedule.isConfigured(weekdays: weekdays, startMinute: 600, endMinute: 600)
                        && !inside(at(2026, 12, 28, 10, 0), weekdays, 600, 600),
                     "a schedule with the same start and end never holds")

        // MARK: Next start or end

        func next(_ date: Date, _ days: Set<Int> = weekdays, _ start: Int = 540, _ end: Int = 1080) -> Date? {
            KeepAwakeSchedule.nextChange(after: date, weekdays: days, startMinute: start, endMinute: end,
                                         calendar: berlin)
        }
        suite.expect(next(at(2026, 12, 28, 8, 0)) == at(2026, 12, 28, 9, 0), "before the hours, next is the start")
        suite.expect(next(at(2026, 12, 28, 10, 0)) == at(2026, 12, 28, 18, 0), "inside the hours, next is the end")
        suite.expect(next(at(2027, 1, 1, 19, 0)) == at(2027, 1, 4, 9, 0),
                     "after Friday's hours, next is Monday's start")
        suite.expect(next(at(2027, 1, 1, 23, 0), friday, 22 * 60, 6 * 60) == at(2027, 1, 2, 6, 0),
                     "an overnight range ends the next morning")
        suite.expect(next(at(2026, 12, 28, 10, 0), []) == nil
                        && next(at(2026, 12, 28, 10, 0), weekdays, 600, 600) == nil,
                     "a schedule that never holds sets no timer")

        // Europe/Berlin skips 02:00–03:00 on Sunday 28 March 2027.
        let sunday: Set<Int> = [1]
        if let skipped = next(at(2027, 3, 28, 1, 0), sunday, 2 * 60 + 30, 5 * 60) {
            suite.expect(skipped <= at(2027, 3, 28, 3, 30)
                            && inside(skipped, sunday, 2 * 60 + 30, 5 * 60),
                         "a start skipped by daylight saving still happens that morning")
        } else {
            suite.expect(false, "a start skipped by daylight saving still happens that morning")
        }

        // MARK: Automation rules

        let matched = KeepAwakeAutomationSupport.matchingConditions(
            externalDisplayEnabled: false, externalDisplayConnected: false,
            powerEnabled: true, connectedToPower: true,
            runningAppsEnabled: false, selectedAppsRunning: false,
            scheduleEnabled: true, withinSchedule: true)
        suite.expect(matched == [.power, .schedule], "the schedule matches inside its hours")
        let outside = KeepAwakeAutomationSupport.matchingConditions(
            externalDisplayEnabled: false, externalDisplayConnected: false,
            powerEnabled: true, connectedToPower: true,
            runningAppsEnabled: false, selectedAppsRunning: false,
            scheduleEnabled: true, withinSchedule: false)
        let enabled = KeepAwakeAutomationSupport.enabledConditions(
            externalDisplayEnabled: false, powerEnabled: true, runningAppsEnabled: false,
            scheduleEnabled: true)
        suite.expect(enabled == [.power, .schedule], "a switched-on schedule counts as enabled")
        suite.expect(KeepAwakeAutomationSupport.conditionsSatisfied(matching: matched, enabled: enabled, requireAll: true)
                        && !KeepAwakeAutomationSupport.conditionsSatisfied(matching: outside, enabled: enabled, requireAll: true),
                     "with All, the schedule narrows Power to the scheduled hours")
        suite.expect(KeepAwakeAutomationSupport.conditionsSatisfied(matching: outside, enabled: enabled, requireAll: false),
                     "with Any, Power still holds outside the hours")
        suite.expect(KeepAwakeAutomationSupport.enabledConditions(
            externalDisplayEnabled: false, powerEnabled: true, runningAppsEnabled: false,
            scheduleEnabled: true, scheduleConfigured: false) == [.power],
                     "a schedule that can never hold does not block All")
        suite.expect(KeepAwakeAutomationSupport.action(
            featureAvailable: true, matchingConditions: [], enabledConditions: [.schedule],
            sessionActive: true, automaticSessionActive: true) == .deactivate
                        && KeepAwakeAutomationSupport.action(
            featureAvailable: true, matchingConditions: [], enabledConditions: [.schedule],
            sessionActive: true, automaticSessionActive: false) == .none,
                     "the end of the hours stops only a session the automation started")

        // MARK: Strings

        for language in AppLanguage.allCases {
            let s = KeepAwakeScheduleStrings.strings(language)
            suite.expect([s.toggle, s.days, s.from, s.to, s.overnightCaption, s.noDaysCaption, s.sameTimeCaption]
                            .allSatisfy { !$0.trimmingCharacters(in: .whitespaces).isEmpty },
                         "schedule strings are filled in for \(language.rawValue)")
        }
    }
}
