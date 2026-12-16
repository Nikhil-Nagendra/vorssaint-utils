// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

struct ClipboardDirectPasteStrings {
    let title: String
    let caption: String
    let keys: String
    /// First the combination, then the feature that already uses it.
    let conflictFormat: String
    let change: String

    static func localized(_ language: AppLanguage) -> ClipboardDirectPasteStrings {
        switch language {
        case .enUS: return .init(
            title: "Paste recent items directly",
            caption: "Hold these keys and press 1 to 9 to paste that item from the history into the app in front, without opening the window. The numbers match ⌘1 to ⌘9 in the history window, pinned items first.",
            keys: "Keys",
            conflictFormat: "%@ is already used by %@.",
            change: "Change…")
        case .nl: return .init(
            title: "Recente onderdelen direct plakken",
            caption: "Houd deze toetsen ingedrukt en druk op 1 tot en met 9 om dat onderdeel uit de geschiedenis in de app vooraan te plakken, zonder het venster te openen. De nummers komen overeen met ⌘1 tot en met ⌘9 in het geschiedenisvenster, vastgemaakte onderdelen eerst.",
            keys: "Toetsen",
            conflictFormat: "%@ wordt al gebruikt door %@.",
            change: "Wijzig…")
        case .ptBR: return .init(
            title: "Colar itens recentes diretamente",
            caption: "Mantenha estas teclas pressionadas e pressione 1 a 9 para colar esse item do histórico no app em primeiro plano, sem abrir a janela. Os números correspondem a ⌘1 a ⌘9 na janela do histórico, com os itens fixados primeiro.",
            keys: "Teclas",
            conflictFormat: "%@ já é usado por %@.",
            change: "Alterar…")
        case .tr: return .init(
            title: "Son öğeleri doğrudan yapıştır",
            caption: "Bu tuşları basılı tutup 1 ile 9 arasında bir rakama basarak geçmişteki o öğeyi, pencereyi açmadan öndeki uygulamaya yapıştırın. Numaralar geçmiş penceresindeki ⌘1–⌘9 ile aynıdır; sabitlenen öğeler önce gelir.",
            keys: "Tuşlar",
            conflictFormat: "%@ zaten %@ tarafından kullanılıyor.",
            change: "Değiştir…")
        case .ru: return .init(
            title: "Вставлять недавние элементы напрямую",
            caption: "Удерживайте эти клавиши и нажмите цифру от 1 до 9, чтобы вставить элемент из истории в активное приложение, не открывая окно. Номера совпадают с ⌘1–⌘9 в окне истории, закреплённые элементы идут первыми.",
            keys: "Клавиши",
            conflictFormat: "%@ уже используется: %@.",
            change: "Изменить…")
        case .es: return .init(
            title: "Pegar elementos recientes directamente",
            caption: "Mantén pulsadas estas teclas y pulsa del 1 al 9 para pegar ese elemento del historial en la app en primer plano, sin abrir la ventana. Los números coinciden con ⌘1 a ⌘9 en la ventana del historial, con los elementos fijados primero.",
            keys: "Teclas",
            conflictFormat: "%@ ya lo usa %@.",
            change: "Cambiar…")
        case .ca: return .init(
            title: "Enganxa directament els elements recents",
            caption: "Mantén premudes aquestes tecles i prem de l’1 al 9 per enganxar aquest element de l’historial a l’app en primer pla, sense obrir la finestra. Els números coincideixen amb ⌘1 a ⌘9 de la finestra de l’historial, amb els elements fixats primer.",
            keys: "Tecles",
            conflictFormat: "%@ ja l’utilitza %@.",
            change: "Canvia…")
        case .sk: return .init(
            title: "Vkladať nedávne položky priamo",
            caption: "Podržte tieto klávesy a stlačte 1 až 9, čím vložíte danú položku z histórie do aplikácie v popredí bez otvorenia okna. Čísla zodpovedajú ⌘1 až ⌘9 v okne histórie, pripnuté položky sú prvé.",
            keys: "Klávesy",
            conflictFormat: "%@ už používa %@.",
            change: "Zmeniť…")
        case .cs: return .init(
            title: "Vkládat nedávné položky přímo",
            caption: "Podržte tyto klávesy a stiskněte 1 až 9, čímž vložíte danou položku z historie do aplikace v popředí bez otevření okna. Čísla odpovídají ⌘1 až ⌘9 v okně historie, připnuté položky jsou první.",
            keys: "Klávesy",
            conflictFormat: "%@ už používá %@.",
            change: "Změnit…")
        case .de: return .init(
            title: "Letzte Einträge direkt einsetzen",
            caption: "Halte diese Tasten gedrückt und drücke 1 bis 9, um diesen Eintrag aus dem Verlauf in die vordere App einzusetzen, ohne das Fenster zu öffnen. Die Nummern entsprechen ⌘1 bis ⌘9 im Verlaufsfenster, angeheftete Einträge zuerst.",
            keys: "Tasten",
            conflictFormat: "%@ wird bereits von %@ verwendet.",
            change: "Ändern …")
        case .fr: return .init(
            title: "Coller directement les éléments récents",
            caption: "Maintenez ces touches et appuyez sur 1 à 9 pour coller cet élément de l’historique dans l’app au premier plan, sans ouvrir la fenêtre. Les numéros correspondent à ⌘1 à ⌘9 dans la fenêtre de l’historique, éléments épinglés en premier.",
            keys: "Touches",
            conflictFormat: "%@ est déjà utilisé par %@.",
            change: "Modifier…")
        case .it: return .init(
            title: "Incolla direttamente gli elementi recenti",
            caption: "Tieni premuti questi tasti e premi da 1 a 9 per incollare quell’elemento della cronologia nell’app in primo piano, senza aprire la finestra. I numeri corrispondono a ⌘1–⌘9 nella finestra della cronologia, con gli elementi fissati per primi.",
            keys: "Tasti",
            conflictFormat: "%@ è già usato da %@.",
            change: "Modifica…")
        case .ja: return .init(
            title: "最近の項目を直接ペースト",
            caption: "これらのキーを押したまま 1〜9 を押すと、ウインドウを開かずに履歴のその項目を最前面のアプリにペーストします。番号は履歴ウインドウの ⌘1〜⌘9 と同じで、固定した項目が先になります。",
            keys: "キー",
            conflictFormat: "%@ は %@ で使用されています。",
            change: "変更…")
        case .ko: return .init(
            title: "최근 항목 바로 붙여넣기",
            caption: "이 키를 누른 채 1~9를 누르면 윈도우를 열지 않고 기록의 해당 항목을 앞에 있는 앱에 붙여넣습니다. 번호는 기록 윈도우의 ⌘1~⌘9와 같으며 고정 항목이 먼저 옵니다.",
            keys: "키",
            conflictFormat: "%@ 키는 이미 %@에서 사용 중입니다.",
            change: "변경…")
        case .uk: return .init(
            title: "Вставляти недавні елементи напряму",
            caption: "Утримуйте ці клавіші й натисніть цифру від 1 до 9, щоб вставити елемент з історії в активну програму, не відкриваючи вікно. Номери збігаються з ⌘1–⌘9 у вікні історії, закріплені елементи йдуть першими.",
            keys: "Клавіші",
            conflictFormat: "%@ уже використовується: %@.",
            change: "Змінити…")
        case .zhHans: return .init(
            title: "直接粘贴最近的项目",
            caption: "按住这些键再按 1 到 9，即可将历史记录中的该项目粘贴到最前面的 App，无需打开窗口。编号与历史记录窗口中的 ⌘1 到 ⌘9 相同，已固定的项目排在前面。",
            keys: "按键",
            conflictFormat: "%@ 已被“%@”使用。",
            change: "更改…")
        case .zhTW: return .init(
            title: "直接貼上最近的項目",
            caption: "按住這些按鍵再按 1 到 9，即可將剪貼簿紀錄中的該項目貼到最前方的 App，不必打開視窗。編號與紀錄視窗中的 ⌘1 到 ⌘9 相同，已釘選的項目排在前面。",
            keys: "按鍵",
            conflictFormat: "%@ 已由「%@」使用。",
            change: "更改…")
        case .zhHK: return .init(
            title: "直接貼上最近的項目",
            caption: "按住這些按鍵再按 1 至 9，即可將剪貼簿記錄中的該項目貼到最前方的 App，毋須打開視窗。編號與記錄視窗中的 ⌘1 至 ⌘9 相同，已釘選的項目排在前面。",
            keys: "按鍵",
            conflictFormat: "%@ 已由「%@」使用。",
            change: "更改…")
        }
    }
}
