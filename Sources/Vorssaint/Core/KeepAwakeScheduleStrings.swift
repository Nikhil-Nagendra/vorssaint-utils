// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import Foundation

/// Words for the "On a schedule" Keep Awake condition (#4677). Weekday names
/// come from the system calendar, so only the labels around them live here.
struct KeepAwakeScheduleStrings {
    let toggle: String
    let days: String
    let from: String
    let to: String
    let overnightCaption: String
    let noDaysCaption: String
    let sameTimeCaption: String

    static func strings(_ language: AppLanguage) -> KeepAwakeScheduleStrings {
        switch language {
        case .enUS: return .enUS
        case .nl: return .nl
        case .ptBR: return .ptBR
        case .tr: return .tr
        case .ru: return .ru
        case .es: return .es
        case .ca: return .ca
        case .sk: return .sk
        case .cs: return .cs
        case .de: return .de
        case .fr: return .fr
        case .it: return .it
        case .ja: return .ja
        case .ko: return .ko
        case .zhHans: return .zhHans
        case .zhTW: return .zhTW
        case .zhHK: return .zhHK
        case .uk: return .uk
        }
    }

    static let enUS = KeepAwakeScheduleStrings(
        toggle: "Schedule",
        days: "Days",
        from: "From",
        to: "To",
        overnightCaption: "Ends the next morning: an end before the start runs past midnight.",
        noDaysCaption: "Choose at least one day.",
        sameTimeCaption: "Choose an end time different from the start."
    )

    static let nl = KeepAwakeScheduleStrings(
        toggle: "Schema",
        days: "Dagen",
        from: "Van",
        to: "Tot",
        overnightCaption: "Eindigt de volgende ochtend: een eindtijd vóór de begintijd loopt door na middernacht.",
        noDaysCaption: "Kies minstens één dag.",
        sameTimeCaption: "Kies een eindtijd die verschilt van de begintijd."
    )

    static let ptBR = KeepAwakeScheduleStrings(
        toggle: "Agenda",
        days: "Dias",
        from: "De",
        to: "Até",
        overnightCaption: "Termina na manhã seguinte: um fim antes do início passa da meia-noite.",
        noDaysCaption: "Escolha pelo menos um dia.",
        sameTimeCaption: "Escolha um horário de fim diferente do início."
    )

    static let tr = KeepAwakeScheduleStrings(
        toggle: "Zamanlama",
        days: "Günler",
        from: "Başlangıç",
        to: "Bitiş",
        overnightCaption: "Ertesi sabah biter: başlangıçtan önceki bir bitiş gece yarısını geçer.",
        noDaysCaption: "En az bir gün seçin.",
        sameTimeCaption: "Başlangıçtan farklı bir bitiş saati seçin."
    )

    static let ru = KeepAwakeScheduleStrings(
        toggle: "Расписание",
        days: "Дни",
        from: "С",
        to: "До",
        overnightCaption: "Заканчивается на следующее утро: конец раньше начала переходит через полночь.",
        noDaysCaption: "Выберите хотя бы один день.",
        sameTimeCaption: "Выберите время окончания, отличное от начала."
    )

    static let es = KeepAwakeScheduleStrings(
        toggle: "Horario",
        days: "Días",
        from: "Desde",
        to: "Hasta",
        overnightCaption: "Termina a la mañana siguiente: un final antes del inicio pasa de la medianoche.",
        noDaysCaption: "Elige al menos un día.",
        sameTimeCaption: "Elige una hora de fin distinta de la de inicio."
    )

    static let ca = KeepAwakeScheduleStrings(
        toggle: "Horari",
        days: "Dies",
        from: "Des de",
        to: "Fins a",
        overnightCaption: "Acaba l’endemà al matí: un final abans de l’inici passa de la mitjanit.",
        noDaysCaption: "Tria almenys un dia.",
        sameTimeCaption: "Tria una hora de final diferent de la d’inici."
    )

    static let sk = KeepAwakeScheduleStrings(
        toggle: "Rozvrh",
        days: "Dni",
        from: "Od",
        to: "Do",
        overnightCaption: "Skončí nasledujúce ráno: koniec pred začiatkom pokračuje cez polnoc.",
        noDaysCaption: "Vyberte aspoň jeden deň.",
        sameTimeCaption: "Vyberte čas konca odlišný od začiatku."
    )

    static let cs = KeepAwakeScheduleStrings(
        toggle: "Rozvrh",
        days: "Dny",
        from: "Od",
        to: "Do",
        overnightCaption: "Skončí následující ráno: konec před začátkem pokračuje přes půlnoc.",
        noDaysCaption: "Vyberte alespoň jeden den.",
        sameTimeCaption: "Vyberte čas konce odlišný od začátku."
    )

    static let de = KeepAwakeScheduleStrings(
        toggle: "Zeitplan",
        days: "Tage",
        from: "Von",
        to: "Bis",
        overnightCaption: "Endet am nächsten Morgen: Ein Ende vor dem Beginn läuft über Mitternacht.",
        noDaysCaption: "Wähle mindestens einen Tag.",
        sameTimeCaption: "Wähle eine Endzeit, die sich vom Beginn unterscheidet."
    )

    static let fr = KeepAwakeScheduleStrings(
        toggle: "Horaire",
        days: "Jours",
        from: "De",
        to: "À",
        overnightCaption: "Se termine le lendemain matin : une fin avant le début dépasse minuit.",
        noDaysCaption: "Choisissez au moins un jour.",
        sameTimeCaption: "Choisissez une heure de fin différente du début."
    )

    static let it = KeepAwakeScheduleStrings(
        toggle: "Orario",
        days: "Giorni",
        from: "Dalle",
        to: "Alle",
        overnightCaption: "Termina la mattina dopo: una fine prima dell’inizio supera la mezzanotte.",
        noDaysCaption: "Scegli almeno un giorno.",
        sameTimeCaption: "Scegli un’ora di fine diversa dall’inizio."
    )

    static let ja = KeepAwakeScheduleStrings(
        toggle: "スケジュール",
        days: "曜日",
        from: "開始",
        to: "終了",
        overnightCaption: "翌朝に終了します。開始より前の終了時刻は午前0時をまたぎます。",
        noDaysCaption: "曜日を1つ以上選択してください。",
        sameTimeCaption: "開始とは異なる終了時刻を選択してください。"
    )

    static let ko = KeepAwakeScheduleStrings(
        toggle: "일정",
        days: "요일",
        from: "시작",
        to: "종료",
        overnightCaption: "다음 날 아침에 끝납니다. 시작보다 이른 종료 시간은 자정을 넘깁니다.",
        noDaysCaption: "요일을 하나 이상 선택하세요.",
        sameTimeCaption: "시작과 다른 종료 시간을 선택하세요."
    )

    static let zhHans = KeepAwakeScheduleStrings(
        toggle: "定时",
        days: "日期",
        from: "开始",
        to: "结束",
        overnightCaption: "次日早上结束：早于开始时间的结束时间会跨过午夜。",
        noDaysCaption: "请至少选择一天。",
        sameTimeCaption: "请选择与开始时间不同的结束时间。"
    )

    static let zhTW = KeepAwakeScheduleStrings(
        toggle: "排程",
        days: "日期",
        from: "開始",
        to: "結束",
        overnightCaption: "隔天早上結束：早於開始時間的結束時間會跨過午夜。",
        noDaysCaption: "請至少選擇一天。",
        sameTimeCaption: "請選擇與開始時間不同的結束時間。"
    )

    static let zhHK = KeepAwakeScheduleStrings(
        toggle: "排程",
        days: "日子",
        from: "開始",
        to: "結束",
        overnightCaption: "翌日早上結束：早於開始時間的結束時間會跨過午夜。",
        noDaysCaption: "請至少選擇一日。",
        sameTimeCaption: "請選擇與開始時間不同的結束時間。"
    )

    static let uk = KeepAwakeScheduleStrings(
        toggle: "Розклад",
        days: "Дні",
        from: "З",
        to: "До",
        overnightCaption: "Завершується наступного ранку: кінець раніше початку переходить через північ.",
        noDaysCaption: "Виберіть принаймні один день.",
        sameTimeCaption: "Виберіть час завершення, відмінний від початку."
    )
}
