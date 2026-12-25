// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import SwiftUI

struct KeepAwakeAutomationEditor: View {
    @ObservedObject private var l10n = L10n.shared
    @ObservedObject private var awake = KeepAwakeManager.shared
    @AppStorage(DefaultsKey.keepAwakeExternalDisplay) private var externalDisplay = false
    @AppStorage(DefaultsKey.keepAwakeConnectedToPower) private var connectedToPower = false
    @AppStorage(DefaultsKey.keepAwakePowerDisconnectDelay) private var powerDisconnectDelay = 0
    @AppStorage(DefaultsKey.keepAwakeRunningApps) private var runningApps = false
    @AppStorage(DefaultsKey.keepAwakeAutomationRequireAll) private var requireAll = false
    @AppStorage(DefaultsKey.keepAwakeSchedule) private var schedule = false
    @AppStorage(DefaultsKey.keepAwakeScheduleWeekdays) private var scheduleWeekdayMask = KeepAwakeSchedule.defaultWeekdayMask
    @AppStorage(DefaultsKey.keepAwakeScheduleStartMinute) private var scheduleStart = KeepAwakeSchedule.defaultStartMinute
    @AppStorage(DefaultsKey.keepAwakeScheduleEndMinute) private var scheduleEnd = KeepAwakeSchedule.defaultEndMinute

    var compact = false

    var body: some View {
        VStack(alignment: .leading, spacing: compact ? 8 : 10) {
            HStack(alignment: .top, spacing: compact ? 6 : 8) {
                conditionTile(
                    title: strings.externalDisplayToggle,
                    icon: "display",
                    selected: externalDisplay
                ) {
                    externalDisplay.toggle()
                    awake.automationPreferencesDidChange()
                }
                conditionTile(
                    title: strings.powerToggle,
                    icon: "powerplug.fill",
                    selected: connectedToPower
                ) {
                    connectedToPower.toggle()
                    awake.automationPreferencesDidChange()
                }
                conditionTile(
                    title: strings.runningAppsToggle,
                    icon: "app.fill",
                    selected: runningApps
                ) {
                    runningApps.toggle()
                    awake.automationPreferencesDidChange()
                }
                conditionTile(
                    title: scheduleStrings.toggle,
                    icon: "calendar.badge.clock",
                    selected: schedule
                ) {
                    schedule.toggle()
                    awake.automationPreferencesDidChange()
                }
            }
            // One condition cannot be combined with anything, so the mode
            // would be a control with no effect (issue #1587).
            if selectedConditionCount > 1 {
                Picker(selection: $requireAll) {
                    Text(strings.matchAny).tag(false)
                    Text(strings.matchAll).tag(true)
                } label: { EmptyView() }
                .pickerStyle(.segmented)
                .labelsHidden()
                .controlSize(compact ? .small : .regular)
                .font(.system(size: compact ? 10 : 12, weight: .medium))
                .onChange(of: requireAll) { _, _ in
                    awake.automationPreferencesDidChange()
                }
            }
            if connectedToPower {
                HStack(alignment: .firstTextBaseline) {
                    Text(strings.powerDisconnectDelay)
                        .font(.system(size: compact ? 10 : 12, weight: .medium))
                    Spacer()
                    Picker(strings.powerDisconnectDelay, selection: powerDisconnectDelaySelection) {
                        ForEach(Defaults.allowedKeepAwakePowerDisconnectDelays, id: \.self) { seconds in
                            Text(Duration.seconds(seconds).formatted(.units(
                                allowed: [.seconds], width: .abbreviated
                            ).locale(Locale(identifier: l10n.language.rawValue))))
                                .tag(seconds)
                        }
                    }
                    .labelsHidden()
                    .pickerStyle(.menu)
                    .controlSize(compact ? .small : .regular)
                    .fixedSize()
                }
            }
            if runningApps {
                AppBundleList(title: strings.runningAppsListTitle,
                              caption: strings.runningAppsListCaption,
                              addTitle: strings.runningAppsAddButton,
                              removeLabel: strings.runningAppsRemoveButton,
                              bundleIDs: awake.runningAppBundleIDs,
                              reachesEveryApp: true,
                              onAdd: { saveRunningApps(awake.runningAppBundleIDs + [$0]) },
                              onRemove: { id in saveRunningApps(awake.runningAppBundleIDs.filter { $0 != id }) })
            }
            if schedule {
                scheduleEditor
            }
        }
    }

    // MARK: Schedule (#4677)

    private var scheduleEditor: some View {
        VStack(alignment: .leading, spacing: compact ? 6 : 8) {
            HStack(spacing: compact ? 3 : 4) {
                ForEach(weekdayOrder, id: \.self) { weekday in
                    let on = scheduleWeekdays.contains(weekday)
                    Button {
                        var days = scheduleWeekdays
                        if on { days.remove(weekday) } else { days.insert(weekday) }
                        scheduleWeekdayMask = KeepAwakeSchedule.mask(for: days)
                        awake.automationPreferencesDidChange()
                    } label: {
                        Text(weekdaySymbol(weekday))
                            .font(.system(size: compact ? 10 : 11, weight: .semibold))
                            .frame(maxWidth: .infinity, minHeight: compact ? 20 : 24)
                            .foregroundStyle(on ? Color.white : Color.primary)
                            .background(
                                RoundedRectangle(cornerRadius: 6, style: .continuous)
                                    .fill(on ? Color.accentColor : Color.primary.opacity(0.06))
                            )
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(weekdayName(weekday))
                    .accessibilityAddTraits(on ? .isSelected : [])
                }
            }
            .accessibilityElement(children: .contain)
            .accessibilityLabel(scheduleStrings.days)

            HStack(spacing: 8) {
                timeField(scheduleStrings.from, minute: $scheduleStart)
                Spacer(minLength: 4)
                timeField(scheduleStrings.to, minute: $scheduleEnd)
            }

            if let caption = scheduleCaption {
                Text(caption)
                    .font(.system(size: compact ? 10 : 11))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private func timeField(_ title: String, minute: Binding<Int>) -> some View {
        HStack(spacing: 6) {
            Text(title)
                .font(.system(size: compact ? 10 : 12, weight: .medium))
            DatePicker(title, selection: Binding(
                get: { KeepAwakeSchedule.date(forMinute: minute.wrappedValue) },
                set: {
                    minute.wrappedValue = KeepAwakeSchedule.minute(of: $0)
                    awake.automationPreferencesDidChange()
                }
            ), displayedComponents: .hourAndMinute)
                .datePickerStyle(.field)
                .controlSize(compact ? .small : .regular)
                .labelsHidden()
                .fixedSize()
        }
    }

    private var scheduleWeekdays: Set<Int> {
        KeepAwakeSchedule.weekdays(mask: scheduleWeekdayMask)
    }

    /// The week starts where the person's own calendar starts it.
    private var weekdayOrder: [Int] {
        KeepAwakeSchedule.orderedWeekdays(firstWeekday: Calendar.current.firstWeekday)
    }

    private var weekdayCalendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = Locale(identifier: l10n.language.rawValue)
        return calendar
    }

    private func weekdaySymbol(_ weekday: Int) -> String {
        let symbols = weekdayCalendar.veryShortStandaloneWeekdaySymbols
        return symbols.indices.contains(weekday - 1) ? symbols[weekday - 1] : ""
    }

    private func weekdayName(_ weekday: Int) -> String {
        let symbols = weekdayCalendar.standaloneWeekdaySymbols
        return symbols.indices.contains(weekday - 1) ? symbols[weekday - 1] : ""
    }

    private var scheduleCaption: String? {
        if scheduleWeekdays.isEmpty { return scheduleStrings.noDaysCaption }
        let start = KeepAwakeSchedule.sanitizedMinute(scheduleStart)
        let end = KeepAwakeSchedule.sanitizedMinute(scheduleEnd)
        if start == end { return scheduleStrings.sameTimeCaption }
        return end < start ? scheduleStrings.overnightCaption : nil
    }

    private var scheduleStrings: KeepAwakeScheduleStrings {
        KeepAwakeScheduleStrings.strings(l10n.language)
    }

    private var selectedConditionCount: Int {
        [externalDisplay, connectedToPower, runningApps, schedule].filter { $0 }.count
    }

    private var strings: KeepAwakeAutomationStrings {
        FeatureStrings.keepAwakeAutomation(l10n.language)
    }

    private var powerDisconnectDelaySelection: Binding<Int> {
        Binding(
            get: { Defaults.sanitizedKeepAwakePowerDisconnectDelay(powerDisconnectDelay) },
            set: { powerDisconnectDelay = $0 }
        )
    }

    private func saveRunningApps(_ bundleIDs: [String]) {
        let sanitized = Defaults.sanitizedBundleIdentifierList(bundleIDs)
        UserDefaults.standard.set(sanitized, forKey: DefaultsKey.keepAwakeRunningAppBundleIDs)
        awake.automationPreferencesDidChange()
    }

    private func conditionTile(title: String,
                               icon: String,
                               selected: Bool,
                               action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: compact ? 5 : 7) {
                HStack {
                    Image(systemName: icon)
                        .font(.system(size: compact ? 14 : 17, weight: .semibold))
                        .foregroundStyle(selected ? Color.accentColor : Color.secondary)
                    Spacer(minLength: 4)
                    if selected {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: compact ? 11 : 13, weight: .semibold))
                            .foregroundStyle(Color.accentColor)
                    }
                }
                Text(title)
                    .font(.system(size: compact ? 10 : 12, weight: .medium))
                    .foregroundStyle(.primary)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
            }
            .padding(compact ? 7 : 9)
            .frame(maxWidth: .infinity, minHeight: compact ? 65 : 78, alignment: .topLeading)
            .background(
                RoundedRectangle(cornerRadius: compact ? 9 : 11, style: .continuous)
                    .fill(selected ? Color.accentColor.opacity(0.11) : Color.primary.opacity(0.045))
            )
            .overlay(
                RoundedRectangle(cornerRadius: compact ? 9 : 11, style: .continuous)
                    .strokeBorder(selected ? Color.accentColor.opacity(0.32) : Color.primary.opacity(0.08))
            )
            .contentShape(RoundedRectangle(cornerRadius: compact ? 9 : 11, style: .continuous))
        }
        .buttonStyle(.plain)
    }

}
