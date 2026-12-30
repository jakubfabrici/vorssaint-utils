// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import Foundation

/// Strings for the Apple Watch lock. Same contract as the other FeatureStrings
/// structs: memberwise init with labeled arguments in declaration order, one
/// static per language, all in this file.
struct WatchLockStrings {
    let pageTitle: String
    let hubDescription: String
    let enable: String
    let enableCaption: String
    let watchLabel: String
    let chooseWatch: String
    let searching: String
    let signalFormat: String
    let noSignal: String
    let pausedForPower: String
    let bluetoothOff: String
    let bluetoothDenied: String
    let delayLabel: String
    let distanceLabel: String
    let distanceNear: String
    let distanceMedium: String
    let distanceFar: String
    let powerLabel: String
    let powerAlways: String
    let powerBattery: String
    let powerExternal: String
}

extension FeatureStrings {
    static func watchLock(_ language: AppLanguage) -> WatchLockStrings {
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
}

extension WatchLockStrings {
    static let enUS = WatchLockStrings(
        pageTitle: "Apple Watch lock",
        hubDescription: "Locks your Mac when your Apple Watch moves away from it.",
        enable: "Lock when Apple Watch moves away",
        enableCaption: "Vorssaint only locks. Unlock with your password, Touch ID or macOS’s own Apple Watch option. Distance is estimated from the Bluetooth signal, so walls also count. A watch that is switched off or runs flat counts as away.",
        watchLabel: "Apple Watch",
        chooseWatch: "Choose a watch",
        searching: "Looking for your Apple Watch. Keep it on your wrist, near this Mac and signed in to the same Apple Account.",
        signalFormat: "Signal now: %d dBm. The closer to zero, the nearer the watch.",
        noSignal: "No signal from the watch right now.",
        pausedForPower: "Paused by the power choice below.",
        bluetoothOff: "Bluetooth is off, so the Mac will not lock by itself.",
        bluetoothDenied: "Allow Bluetooth for Vorssaint in System Settings so it can notice your watch.",
        delayLabel: "Lock after",
        distanceLabel: "Allowed distance",
        distanceNear: "Beside the Mac",
        distanceMedium: "Same room",
        distanceFar: "Farther away",
        powerLabel: "Active",
        powerAlways: "Always",
        powerBattery: "Only on battery",
        powerExternal: "Only when plugged in"
    )

    static let nl = WatchLockStrings(
        pageTitle: "Vergrendeling met Apple Watch",
        hubDescription: "Vergrendelt je Mac wanneer je Apple Watch zich ervan verwijdert.",
        enable: "Vergrendel wanneer Apple Watch weg is",
        enableCaption: "Vorssaint vergrendelt alleen. Ontgrendel met je wachtwoord, Touch ID of de Apple Watch-optie van macOS zelf. De afstand wordt geschat op basis van het bluetoothsignaal, dus ook muren tellen mee. Een watch die uit staat of leeg is, geldt als afwezig.",
        watchLabel: "Apple Watch",
        chooseWatch: "Kies een watch",
        searching: "Je Apple Watch wordt gezocht. Houd hem om je pols, dicht bij deze Mac en ingelogd met dezelfde Apple Account.",
        signalFormat: "Signaal nu: %d dBm. Hoe dichter bij nul, hoe dichterbij de watch.",
        noSignal: "Nu geen signaal van de watch.",
        pausedForPower: "Gepauzeerd door de stroomkeuze hieronder.",
        bluetoothOff: "Bluetooth staat uit, dus de Mac vergrendelt niet vanzelf.",
        bluetoothDenied: "Sta bluetooth toe voor Vorssaint in Systeeminstellingen, zodat je watch wordt opgemerkt.",
        delayLabel: "Vergrendel na",
        distanceLabel: "Toegestane afstand",
        distanceNear: "Naast de Mac",
        distanceMedium: "Zelfde kamer",
        distanceFar: "Verder weg",
        powerLabel: "Actief",
        powerAlways: "Altijd",
        powerBattery: "Alleen op batterij",
        powerExternal: "Alleen op netstroom"
    )

    static let ptBR = WatchLockStrings(
        pageTitle: "Bloqueio com Apple Watch",
        hubDescription: "Bloqueia o Mac quando seu Apple Watch se afasta dele.",
        enable: "Bloquear quando o Apple Watch se afastar",
        enableCaption: "O Vorssaint apenas bloqueia. Desbloqueie com a senha, o Touch ID ou a opção do Apple Watch no próprio macOS. A distância é estimada pelo sinal Bluetooth, então paredes também contam. Um relógio desligado ou sem bateria conta como afastado.",
        watchLabel: "Apple Watch",
        chooseWatch: "Escolha um relógio",
        searching: "Procurando seu Apple Watch. Mantenha-o no pulso, perto deste Mac e conectado à mesma Conta Apple.",
        signalFormat: "Sinal agora: %d dBm. Quanto mais perto de zero, mais próximo está o relógio.",
        noSignal: "Sem sinal do relógio no momento.",
        pausedForPower: "Em pausa pela opção de energia abaixo.",
        bluetoothOff: "O Bluetooth está desligado, então o Mac não será bloqueado sozinho.",
        bluetoothDenied: "Permita o Bluetooth para o Vorssaint nos Ajustes do Sistema para que ele perceba seu relógio.",
        delayLabel: "Bloquear após",
        distanceLabel: "Distância permitida",
        distanceNear: "Ao lado do Mac",
        distanceMedium: "No mesmo cômodo",
        distanceFar: "Mais longe",
        powerLabel: "Ativo",
        powerAlways: "Sempre",
        powerBattery: "Só na bateria",
        powerExternal: "Só na tomada"
    )

    static let tr = WatchLockStrings(
        pageTitle: "Apple Watch ile kilitleme",
        hubDescription: "Apple Watch’un Mac’ten uzaklaştığında Mac’i kilitler.",
        enable: "Apple Watch uzaklaşınca kilitle",
        enableCaption: "Vorssaint yalnızca kilitler. Kilidi parolanla, Touch ID ile veya macOS’in kendi Apple Watch seçeneğiyle aç. Uzaklık Bluetooth sinyalinden tahmin edilir, bu yüzden duvarlar da etkiler. Kapalı veya pili bitmiş bir saat uzakta sayılır.",
        watchLabel: "Apple Watch",
        chooseWatch: "Saat seç",
        searching: "Apple Watch’un aranıyor. Bileğinde, bu Mac’in yakınında ve aynı Apple Hesabı ile giriş yapılmış olsun.",
        signalFormat: "Şu anki sinyal: %d dBm. Sıfıra ne kadar yakınsa saat o kadar yakındır.",
        noSignal: "Şu anda saatten sinyal yok.",
        pausedForPower: "Aşağıdaki güç seçimi nedeniyle duraklatıldı.",
        bluetoothOff: "Bluetooth kapalı, bu yüzden Mac kendiliğinden kilitlenmez.",
        bluetoothDenied: "Saatini fark edebilmesi için Sistem Ayarları’nda Vorssaint’e Bluetooth izni ver.",
        delayLabel: "Şu süreden sonra kilitle",
        distanceLabel: "İzin verilen uzaklık",
        distanceNear: "Mac’in yanında",
        distanceMedium: "Aynı odada",
        distanceFar: "Daha uzakta",
        powerLabel: "Etkin",
        powerAlways: "Her zaman",
        powerBattery: "Yalnızca pildeyken",
        powerExternal: "Yalnızca güce bağlıyken"
    )

    static let ru = WatchLockStrings(
        pageTitle: "Блокировка по Apple Watch",
        hubDescription: "Блокирует Mac, когда Apple Watch удаляются от него.",
        enable: "Блокировать, когда Apple Watch далеко",
        enableCaption: "Vorssaint только блокирует. Разблокируйте Mac паролем, Touch ID или собственной функцией macOS для Apple Watch. Расстояние оценивается по сигналу Bluetooth, поэтому стены тоже влияют. Выключенные или разряженные часы считаются удалёнными.",
        watchLabel: "Apple Watch",
        chooseWatch: "Выберите часы",
        searching: "Поиск Apple Watch. Часы должны быть на запястье, рядом с этим Mac и с тем же Аккаунтом Apple.",
        signalFormat: "Сигнал сейчас: %d дБм. Чем ближе к нулю, тем ближе часы.",
        noSignal: "Сейчас нет сигнала от часов.",
        pausedForPower: "Приостановлено из-за выбора питания ниже.",
        bluetoothOff: "Bluetooth выключен, поэтому Mac не заблокируется сам.",
        bluetoothDenied: "Разрешите Vorssaint доступ к Bluetooth в Системных настройках, чтобы он замечал часы.",
        delayLabel: "Блокировать через",
        distanceLabel: "Допустимое расстояние",
        distanceNear: "Рядом с Mac",
        distanceMedium: "В той же комнате",
        distanceFar: "Дальше",
        powerLabel: "Работает",
        powerAlways: "Всегда",
        powerBattery: "Только от аккумулятора",
        powerExternal: "Только от сети"
    )

    static let es = WatchLockStrings(
        pageTitle: "Bloqueo con Apple Watch",
        hubDescription: "Bloquea el Mac cuando tu Apple Watch se aleja de él.",
        enable: "Bloquear cuando el Apple Watch se aleje",
        enableCaption: "Vorssaint solo bloquea. Desbloquea con tu contraseña, Touch ID o la opción de Apple Watch del propio macOS. La distancia se estima por la señal Bluetooth, así que las paredes también cuentan. Un reloj apagado o sin batería cuenta como alejado.",
        watchLabel: "Apple Watch",
        chooseWatch: "Elige un reloj",
        searching: "Buscando tu Apple Watch. Llévalo en la muñeca, cerca de este Mac y con la misma cuenta de Apple.",
        signalFormat: "Señal actual: %d dBm. Cuanto más cerca de cero, más cerca está el reloj.",
        noSignal: "Ahora no hay señal del reloj.",
        pausedForPower: "En pausa por la opción de alimentación de abajo.",
        bluetoothOff: "El Bluetooth está desactivado, así que el Mac no se bloqueará solo.",
        bluetoothDenied: "Permite el Bluetooth para Vorssaint en Ajustes del Sistema para que detecte tu reloj.",
        delayLabel: "Bloquear tras",
        distanceLabel: "Distancia permitida",
        distanceNear: "Junto al Mac",
        distanceMedium: "En la misma habitación",
        distanceFar: "Más lejos",
        powerLabel: "Activo",
        powerAlways: "Siempre",
        powerBattery: "Solo con batería",
        powerExternal: "Solo enchufado"
    )

    static let ca = WatchLockStrings(
        pageTitle: "Bloqueig amb l’Apple Watch",
        hubDescription: "Bloqueja el Mac quan l’Apple Watch se n’allunya.",
        enable: "Bloqueja quan l’Apple Watch s’allunyi",
        enableCaption: "El Vorssaint només bloqueja. Desbloqueja amb la contrasenya, el Touch ID o l’opció de l’Apple Watch del mateix macOS. La distància s’estima amb el senyal Bluetooth, de manera que les parets també compten. Un rellotge apagat o sense bateria compta com a allunyat.",
        watchLabel: "Apple Watch",
        chooseWatch: "Tria un rellotge",
        searching: "S’està cercant l’Apple Watch. Porta’l al canell, a prop d’aquest Mac i amb el mateix compte d’Apple.",
        signalFormat: "Senyal actual: %d dBm. Com més a prop de zero, més a prop és el rellotge.",
        noSignal: "Ara no hi ha senyal del rellotge.",
        pausedForPower: "En pausa per l’opció d’alimentació de sota.",
        bluetoothOff: "El Bluetooth està desactivat, de manera que el Mac no es bloquejarà sol.",
        bluetoothDenied: "Permet el Bluetooth per al Vorssaint a la configuració del sistema perquè detecti el rellotge.",
        delayLabel: "Bloqueja després de",
        distanceLabel: "Distància permesa",
        distanceNear: "Al costat del Mac",
        distanceMedium: "A la mateixa habitació",
        distanceFar: "Més lluny",
        powerLabel: "Actiu",
        powerAlways: "Sempre",
        powerBattery: "Només amb bateria",
        powerExternal: "Només endollat"
    )

    static let sk = WatchLockStrings(
        pageTitle: "Zamykanie podľa Apple Watch",
        hubDescription: "Zamkne Mac, keď sa od neho vzdialia vaše Apple Watch.",
        enable: "Zamknúť, keď sa Apple Watch vzdialia",
        enableCaption: "Vorssaint iba zamyká. Odomknete heslom, cez Touch ID alebo vlastnou funkciou macOS pre Apple Watch. Vzdialenosť sa odhaduje zo signálu Bluetooth, takže zavážia aj steny. Vypnuté alebo vybité hodinky sa počítajú ako vzdialené.",
        watchLabel: "Apple Watch",
        chooseWatch: "Vyberte hodinky",
        searching: "Hľadajú sa vaše Apple Watch. Majte ich na ruke, blízko tohto Macu a prihlásené do rovnakého účtu Apple.",
        signalFormat: "Signál teraz: %d dBm. Čím bližšie k nule, tým bližšie sú hodinky.",
        noSignal: "Z hodiniek teraz neprichádza signál.",
        pausedForPower: "Pozastavené podľa voľby napájania nižšie.",
        bluetoothOff: "Bluetooth je vypnutý, takže sa Mac sám nezamkne.",
        bluetoothDenied: "Povoľte Vorssaintu Bluetooth v Systémových nastaveniach, aby hodinky zachytil.",
        delayLabel: "Zamknúť po",
        distanceLabel: "Povolená vzdialenosť",
        distanceNear: "Vedľa Macu",
        distanceMedium: "V tej istej miestnosti",
        distanceFar: "Ďalej",
        powerLabel: "Aktívne",
        powerAlways: "Vždy",
        powerBattery: "Iba na batérii",
        powerExternal: "Iba pri napájaní zo siete"
    )

    static let cs = WatchLockStrings(
        pageTitle: "Zamykání podle Apple Watch",
        hubDescription: "Zamkne Mac, když se od něj vzdálí vaše Apple Watch.",
        enable: "Zamknout, když se Apple Watch vzdálí",
        enableCaption: "Vorssaint pouze zamyká. Odemknete heslem, přes Touch ID nebo vlastní funkcí macOS pro Apple Watch. Vzdálenost se odhaduje ze signálu Bluetooth, takže záleží i na stěnách. Vypnuté nebo vybité hodinky se počítají jako vzdálené.",
        watchLabel: "Apple Watch",
        chooseWatch: "Vyberte hodinky",
        searching: "Hledají se vaše Apple Watch. Mějte je na ruce, blízko tohoto Macu a přihlášené ke stejnému účtu Apple.",
        signalFormat: "Signál nyní: %d dBm. Čím blíž k nule, tím blíž jsou hodinky.",
        noSignal: "Z hodinek teď nepřichází signál.",
        pausedForPower: "Pozastaveno podle volby napájení níže.",
        bluetoothOff: "Bluetooth je vypnutý, takže se Mac sám nezamkne.",
        bluetoothDenied: "Povolte Vorssaintu Bluetooth v Nastavení systému, aby hodinky zachytil.",
        delayLabel: "Zamknout po",
        distanceLabel: "Povolená vzdálenost",
        distanceNear: "Vedle Macu",
        distanceMedium: "Ve stejné místnosti",
        distanceFar: "Dál",
        powerLabel: "Aktivní",
        powerAlways: "Vždy",
        powerBattery: "Jen na baterii",
        powerExternal: "Jen při napájení ze sítě"
    )

    static let de = WatchLockStrings(
        pageTitle: "Sperre per Apple Watch",
        hubDescription: "Sperrt deinen Mac, wenn sich deine Apple Watch von ihm entfernt.",
        enable: "Sperren, wenn sich die Apple Watch entfernt",
        enableCaption: "Vorssaint sperrt nur. Entsperre mit deinem Passwort, Touch ID oder der Apple-Watch-Option von macOS. Die Entfernung wird aus dem Bluetooth-Signal geschätzt, daher zählen auch Wände. Eine ausgeschaltete oder leere Watch gilt als entfernt.",
        watchLabel: "Apple Watch",
        chooseWatch: "Watch auswählen",
        searching: "Deine Apple Watch wird gesucht. Trage sie am Handgelenk, nah an diesem Mac und mit demselben Apple Account angemeldet.",
        signalFormat: "Signal jetzt: %d dBm. Je näher an null, desto näher ist die Watch.",
        noSignal: "Gerade kein Signal von der Watch.",
        pausedForPower: "Durch die Stromauswahl unten pausiert.",
        bluetoothOff: "Bluetooth ist aus, daher sperrt sich der Mac nicht von selbst.",
        bluetoothDenied: "Erlaube Vorssaint Bluetooth in den Systemeinstellungen, damit deine Watch erkannt wird.",
        delayLabel: "Sperren nach",
        distanceLabel: "Erlaubte Entfernung",
        distanceNear: "Neben dem Mac",
        distanceMedium: "Im selben Raum",
        distanceFar: "Weiter weg",
        powerLabel: "Aktiv",
        powerAlways: "Immer",
        powerBattery: "Nur im Batteriebetrieb",
        powerExternal: "Nur am Stromnetz"
    )

    static let fr = WatchLockStrings(
        pageTitle: "Verrouillage par Apple Watch",
        hubDescription: "Verrouille votre Mac quand votre Apple Watch s’en éloigne.",
        enable: "Verrouiller quand l’Apple Watch s’éloigne",
        enableCaption: "Vorssaint verrouille seulement. Déverrouillez avec votre mot de passe, Touch ID ou l’option Apple Watch de macOS. La distance est estimée d’après le signal Bluetooth, donc les murs comptent aussi. Une montre éteinte ou déchargée est considérée comme éloignée.",
        watchLabel: "Apple Watch",
        chooseWatch: "Choisir une montre",
        searching: "Recherche de votre Apple Watch. Gardez-la au poignet, près de ce Mac et connectée au même compte Apple.",
        signalFormat: "Signal actuel\u{00A0}: %d dBm. Plus il est proche de zéro, plus la montre est proche.",
        noSignal: "Aucun signal de la montre pour l’instant.",
        pausedForPower: "En pause à cause du choix d’alimentation ci-dessous.",
        bluetoothOff: "Le Bluetooth est désactivé, le Mac ne se verrouillera donc pas tout seul.",
        bluetoothDenied: "Autorisez le Bluetooth pour Vorssaint dans Réglages Système afin qu’il détecte votre montre.",
        delayLabel: "Verrouiller après",
        distanceLabel: "Distance autorisée",
        distanceNear: "À côté du Mac",
        distanceMedium: "Dans la même pièce",
        distanceFar: "Plus loin",
        powerLabel: "Actif",
        powerAlways: "Toujours",
        powerBattery: "Sur batterie uniquement",
        powerExternal: "Sur secteur uniquement"
    )

    static let it = WatchLockStrings(
        pageTitle: "Blocco con Apple Watch",
        hubDescription: "Blocca il Mac quando il tuo Apple Watch si allontana.",
        enable: "Blocca quando Apple Watch si allontana",
        enableCaption: "Vorssaint blocca soltanto. Sblocca con la password, Touch ID o l’opzione Apple Watch di macOS. La distanza è stimata dal segnale Bluetooth, quindi contano anche i muri. Un orologio spento o scarico conta come lontano.",
        watchLabel: "Apple Watch",
        chooseWatch: "Scegli un orologio",
        searching: "Ricerca del tuo Apple Watch. Tienilo al polso, vicino a questo Mac e collegato allo stesso account Apple.",
        signalFormat: "Segnale attuale: %d dBm. Più è vicino a zero, più l’orologio è vicino.",
        noSignal: "Nessun segnale dall’orologio al momento.",
        pausedForPower: "In pausa per la scelta di alimentazione qui sotto.",
        bluetoothOff: "Il Bluetooth è disattivato, quindi il Mac non si bloccherà da solo.",
        bluetoothDenied: "Consenti il Bluetooth a Vorssaint in Impostazioni di Sistema, così può rilevare il tuo orologio.",
        delayLabel: "Blocca dopo",
        distanceLabel: "Distanza consentita",
        distanceNear: "Accanto al Mac",
        distanceMedium: "Nella stessa stanza",
        distanceFar: "Più lontano",
        powerLabel: "Attivo",
        powerAlways: "Sempre",
        powerBattery: "Solo a batteria",
        powerExternal: "Solo con alimentatore"
    )

    static let ja = WatchLockStrings(
        pageTitle: "Apple Watchでロック",
        hubDescription: "Apple WatchがMacから離れると、Macをロックします。",
        enable: "Apple Watchが離れたらロック",
        enableCaption: "Vorssaintが行うのはロックだけです。解除にはパスワード、Touch ID、またはmacOS標準のApple Watch機能を使います。距離はBluetoothの信号から推定するため、壁の影響も受けます。電源が切れたウォッチは離れたものとして扱われます。",
        watchLabel: "Apple Watch",
        chooseWatch: "ウォッチを選択",
        searching: "Apple Watchを探しています。同じApple Accountでサインインしたウォッチを手首に着け、このMacの近くにいてください。",
        signalFormat: "現在の信号：%d dBm。0に近いほどウォッチが近くにあります。",
        noSignal: "現在、ウォッチからの信号がありません。",
        pausedForPower: "下の電源の設定により一時停止中です。",
        bluetoothOff: "Bluetoothがオフのため、Macは自動でロックされません。",
        bluetoothDenied: "ウォッチを検出できるように、システム設定でVorssaintのBluetoothを許可してください。",
        delayLabel: "ロックするまでの時間",
        distanceLabel: "許容する距離",
        distanceNear: "Macのそば",
        distanceMedium: "同じ部屋",
        distanceFar: "さらに遠く",
        powerLabel: "有効にする条件",
        powerAlways: "常に",
        powerBattery: "バッテリー使用時のみ",
        powerExternal: "電源接続時のみ"
    )

    static let ko = WatchLockStrings(
        pageTitle: "Apple Watch 잠금",
        hubDescription: "Apple Watch가 Mac에서 멀어지면 Mac을 잠급니다.",
        enable: "Apple Watch가 멀어지면 잠그기",
        enableCaption: "Vorssaint는 잠그기만 합니다. 잠금 해제는 암호, Touch ID 또는 macOS의 Apple Watch 기능을 사용하세요. 거리는 Bluetooth 신호로 추정하므로 벽의 영향도 받습니다. 꺼졌거나 방전된 시계는 멀어진 것으로 간주합니다.",
        watchLabel: "Apple Watch",
        chooseWatch: "시계 선택",
        searching: "Apple Watch를 찾는 중입니다. 같은 Apple 계정으로 로그인된 시계를 손목에 차고 이 Mac 가까이에 계세요.",
        signalFormat: "현재 신호: %d dBm. 0에 가까울수록 시계가 가까이 있습니다.",
        noSignal: "지금은 시계 신호가 없습니다.",
        pausedForPower: "아래 전원 선택에 따라 일시 정지되었습니다.",
        bluetoothOff: "Bluetooth가 꺼져 있어 Mac이 자동으로 잠기지 않습니다.",
        bluetoothDenied: "시계를 감지할 수 있도록 시스템 설정에서 Vorssaint의 Bluetooth를 허용하세요.",
        delayLabel: "잠그기까지의 시간",
        distanceLabel: "허용 거리",
        distanceNear: "Mac 바로 옆",
        distanceMedium: "같은 방",
        distanceFar: "더 멀리",
        powerLabel: "작동 조건",
        powerAlways: "항상",
        powerBattery: "배터리 사용 시에만",
        powerExternal: "전원 연결 시에만"
    )

    static let zhHans = WatchLockStrings(
        pageTitle: "Apple Watch 锁定",
        hubDescription: "Apple Watch 远离 Mac 时锁定 Mac。",
        enable: "Apple Watch 远离时锁定",
        enableCaption: "Vorssaint 只负责锁定。请使用密码、触控 ID 或 macOS 自带的 Apple Watch 选项解锁。距离根据蓝牙信号估算，因此墙壁也有影响。手表关机或没电会被视为已远离。",
        watchLabel: "Apple Watch",
        chooseWatch: "选择手表",
        searching: "正在查找你的 Apple Watch。请将它戴在手腕上，靠近这台 Mac，并登录同一 Apple 账户。",
        signalFormat: "当前信号：%d dBm。越接近零，手表越近。",
        noSignal: "目前没有手表信号。",
        pausedForPower: "已因下方的电源选项暂停。",
        bluetoothOff: "蓝牙已关闭，因此 Mac 不会自动锁定。",
        bluetoothDenied: "请在系统设置中允许 Vorssaint 使用蓝牙，以便检测你的手表。",
        delayLabel: "锁定前等待",
        distanceLabel: "允许的距离",
        distanceNear: "Mac 旁边",
        distanceMedium: "同一房间",
        distanceFar: "更远",
        powerLabel: "启用条件",
        powerAlways: "始终",
        powerBattery: "仅使用电池时",
        powerExternal: "仅接通电源时"
    )

    static let zhTW = WatchLockStrings(
        pageTitle: "Apple Watch 鎖定",
        hubDescription: "Apple Watch 遠離 Mac 時鎖定 Mac。",
        enable: "Apple Watch 遠離時鎖定",
        enableCaption: "Vorssaint 只負責鎖定。請使用密碼、Touch ID 或 macOS 內建的 Apple Watch 選項解鎖。距離是根據藍牙訊號估算，因此牆壁也有影響。手錶關機或沒電會視為已遠離。",
        watchLabel: "Apple Watch",
        chooseWatch: "選擇手錶",
        searching: "正在尋找你的 Apple Watch。請將它戴在手腕上，靠近這台 Mac，並登入同一個 Apple 帳號。",
        signalFormat: "目前訊號：%d dBm。越接近零，手錶越近。",
        noSignal: "目前沒有手錶訊號。",
        pausedForPower: "已因下方的電源選項暫停。",
        bluetoothOff: "藍牙已關閉，因此 Mac 不會自動鎖定。",
        bluetoothDenied: "請在系統設定中允許 Vorssaint 使用藍牙，以便偵測你的手錶。",
        delayLabel: "鎖定前等待",
        distanceLabel: "允許的距離",
        distanceNear: "Mac 旁邊",
        distanceMedium: "同一個房間",
        distanceFar: "更遠",
        powerLabel: "啟用條件",
        powerAlways: "永遠",
        powerBattery: "僅使用電池時",
        powerExternal: "僅接上電源時"
    )

    static let zhHK = WatchLockStrings(
        pageTitle: "Apple Watch 鎖定",
        hubDescription: "Apple Watch 遠離 Mac 時鎖定 Mac。",
        enable: "Apple Watch 遠離時鎖定",
        enableCaption: "Vorssaint 只負責鎖定。請使用密碼、Touch ID 或 macOS 內置的 Apple Watch 選項解鎖。距離是根據藍牙訊號估算，因此牆壁亦有影響。手錶關機或沒電會視為已遠離。",
        watchLabel: "Apple Watch",
        chooseWatch: "選擇手錶",
        searching: "正在尋找你的 Apple Watch。請將它戴在手腕上，靠近這部 Mac，並登入同一個 Apple 帳戶。",
        signalFormat: "目前訊號：%d dBm。越接近零，手錶越近。",
        noSignal: "目前沒有手錶訊號。",
        pausedForPower: "已因下方的電源選項暫停。",
        bluetoothOff: "藍牙已關閉，因此 Mac 不會自動鎖定。",
        bluetoothDenied: "請在系統設定中允許 Vorssaint 使用藍牙，以便偵測你的手錶。",
        delayLabel: "鎖定前等待",
        distanceLabel: "允許的距離",
        distanceNear: "Mac 旁邊",
        distanceMedium: "同一房間",
        distanceFar: "更遠",
        powerLabel: "啟用條件",
        powerAlways: "永遠",
        powerBattery: "只在使用電池時",
        powerExternal: "只在接上電源時"
    )

    static let uk = WatchLockStrings(
        pageTitle: "Блокування за Apple Watch",
        hubDescription: "Блокує Mac, коли ваш Apple Watch віддаляється від нього.",
        enable: "Блокувати, коли Apple Watch віддаляється",
        enableCaption: "Vorssaint лише блокує. Розблоковуйте Mac паролем, Touch ID або власною функцією macOS для Apple Watch. Відстань оцінюється за сигналом Bluetooth, тож стіни теж впливають. Вимкнений або розряджений годинник вважається віддаленим.",
        watchLabel: "Apple Watch",
        chooseWatch: "Виберіть годинник",
        searching: "Пошук вашого Apple Watch. Тримайте його на зап’ясті, поруч із цим Mac і з тим самим обліковим записом Apple.",
        signalFormat: "Сигнал зараз: %d дБм. Що ближче до нуля, то ближче годинник.",
        noSignal: "Зараз немає сигналу від годинника.",
        pausedForPower: "Призупинено через вибір живлення нижче.",
        bluetoothOff: "Bluetooth вимкнено, тому Mac не заблокується сам.",
        bluetoothDenied: "Дозвольте Vorssaint доступ до Bluetooth у Системних параметрах, щоб він помічав годинник.",
        delayLabel: "Блокувати через",
        distanceLabel: "Дозволена відстань",
        distanceNear: "Поруч із Mac",
        distanceMedium: "У тій самій кімнаті",
        distanceFar: "Далі",
        powerLabel: "Працює",
        powerAlways: "Завжди",
        powerBattery: "Лише від акумулятора",
        powerExternal: "Лише від мережі"
    )
}
