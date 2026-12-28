// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import Foundation

/// Strings for the charge limit. Same contract as the other FeatureStrings
/// structs: memberwise init with labeled arguments in declaration order, one
/// static per language, all in this file.
struct ChargeLimitStrings {
    let pageTitle: String
    let hubDescription: String
    let enable: String
    let enableCaption: String
    let limitLabel: String
    let activeFormat: String
    let chargingToFull: String
    let approvalCaption: String
    let failed: String
    let unsupported: String
}

extension FeatureStrings {
    static func chargeLimit(_ language: AppLanguage) -> ChargeLimitStrings {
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

extension ChargeLimitStrings {
    static let enUS = ChargeLimitStrings(
        pageTitle: "Charge limit",
        hubDescription: "Stops charging the battery at the percentage you pick, below the 80% macOS allows.",
        enable: "Limit battery charging",
        enableCaption: "macOS holds the limit, also while the Mac sleeps or Vorssaint is closed. Above the limit, the Mac may run on battery until it reaches it. macOS still charges to 100% now and then to keep the battery reading accurate.",
        limitLabel: "Charge up to",
        activeFormat: "macOS is holding the limit at %d%%.",
        chargingToFull: "macOS is charging to 100% this time. The limit applies again afterwards.",
        approvalCaption: "Allow Vorssaint in Login Items so its protected helper can set the limit.",
        failed: "macOS did not confirm the limit. Switch it off and on to try again.",
        unsupported: "The charge limit needs a MacBook with macOS 27."
    )

    static let nl = ChargeLimitStrings(
        pageTitle: "Laadlimiet",
        hubDescription: "Stopt met laden van de batterij bij het percentage dat je kiest, ook onder de 80% die macOS toestaat.",
        enable: "Laden van de batterij beperken",
        enableCaption: "macOS bewaakt de limiet, ook als de Mac slaapt of Vorssaint is gesloten. Boven de limiet kan de Mac op de batterij werken tot die is bereikt. macOS laadt nog steeds af en toe op tot 100% om de batterijmeting nauwkeurig te houden.",
        limitLabel: "Laden tot",
        activeFormat: "macOS houdt de limiet op %d%%.",
        chargingToFull: "macOS laadt deze keer op tot 100%. Daarna geldt de limiet weer.",
        approvalCaption: "Sta Vorssaint toe bij Inloggen, zodat het beveiligde hulpprogramma de limiet kan instellen.",
        failed: "macOS heeft de limiet niet bevestigd. Zet hem uit en weer aan om het opnieuw te proberen.",
        unsupported: "De laadlimiet vereist een MacBook met macOS 27."
    )

    static let ptBR = ChargeLimitStrings(
        pageTitle: "Limite de carga",
        hubDescription: "Para de carregar a bateria na porcentagem que você escolher, abaixo dos 80% que o macOS permite.",
        enable: "Limitar a carga da bateria",
        enableCaption: "O macOS mantém o limite, mesmo com o Mac em repouso ou o Vorssaint fechado. Acima do limite, o Mac pode usar a bateria até chegar a ele. O macOS ainda carrega até 100% de vez em quando para manter a leitura da bateria precisa.",
        limitLabel: "Carregar até",
        activeFormat: "O macOS está mantendo o limite em %d%%.",
        chargingToFull: "O macOS está carregando até 100% desta vez. Depois o limite volta a valer.",
        approvalCaption: "Permita o Vorssaint nos Itens de Início para que o auxiliar protegido defina o limite.",
        failed: "O macOS não confirmou o limite. Desative e ative de novo para tentar outra vez.",
        unsupported: "O limite de carga precisa de um MacBook com macOS 27."
    )

    static let tr = ChargeLimitStrings(
        pageTitle: "Şarj sınırı",
        hubDescription: "Pili, macOS’in izin verdiği %80’in altında da olsa seçtiğiniz yüzdede şarj etmeyi durdurur.",
        enable: "Pil şarjını sınırla",
        enableCaption: "Sınırı macOS korur; Mac uyurken veya Vorssaint kapalıyken de geçerlidir. Sınırın üzerindeyken Mac, sınıra inene kadar pille çalışabilir. macOS, pil göstergesini doğru tutmak için ara sıra yine %100’e kadar şarj eder.",
        limitLabel: "Şarj üst sınırı",
        activeFormat: "macOS sınırı %%%d değerinde tutuyor.",
        chargingToFull: "macOS bu kez %100’e kadar şarj ediyor. Ardından sınır yeniden geçerli olur.",
        approvalCaption: "Korumalı yardımcının sınırı ayarlayabilmesi için Giriş Öğeleri’nde Vorssaint’e izin verin.",
        failed: "macOS sınırı onaylamadı. Yeniden denemek için kapatıp açın.",
        unsupported: "Şarj sınırı için macOS 27 yüklü bir MacBook gerekir."
    )

    static let ru = ChargeLimitStrings(
        pageTitle: "Лимит заряда",
        hubDescription: "Останавливает зарядку на выбранном проценте, в том числе ниже 80%, доступных в macOS.",
        enable: "Ограничивать заряд аккумулятора",
        enableCaption: "Лимит удерживает macOS, даже когда Mac спит или Vorssaint закрыт. Если заряд выше лимита, Mac может работать от аккумулятора, пока не дойдёт до него. Иногда macOS всё же заряжает до 100%, чтобы показания аккумулятора оставались точными.",
        limitLabel: "Заряжать до",
        activeFormat: "macOS удерживает лимит %d%%.",
        chargingToFull: "В этот раз macOS заряжает до 100%. Затем лимит снова начнёт действовать.",
        approvalCaption: "Разрешите Vorssaint в Объектах входа, чтобы его защищённый помощник мог задать лимит.",
        failed: "macOS не подтвердила лимит. Выключите и включите его, чтобы повторить попытку.",
        unsupported: "Для лимита заряда нужен MacBook с macOS 27."
    )

    static let es = ChargeLimitStrings(
        pageTitle: "Límite de carga",
        hubDescription: "Detiene la carga de la batería en el porcentaje que elijas, por debajo del 80 % que permite macOS.",
        enable: "Limitar la carga de la batería",
        enableCaption: "macOS mantiene el límite, también con el Mac en reposo o Vorssaint cerrado. Por encima del límite, el Mac puede usar la batería hasta llegar a él. macOS sigue cargando al 100 % de vez en cuando para que la lectura de la batería sea precisa.",
        limitLabel: "Cargar hasta",
        activeFormat: "macOS mantiene el límite en %d %%.",
        chargingToFull: "macOS está cargando al 100 % esta vez. Después se vuelve a aplicar el límite.",
        approvalCaption: "Permite Vorssaint en Ítems de inicio para que su asistente protegido pueda fijar el límite.",
        failed: "macOS no confirmó el límite. Desactívalo y actívalo para volver a intentarlo.",
        unsupported: "El límite de carga necesita un MacBook con macOS 27."
    )

    static let ca = ChargeLimitStrings(
        pageTitle: "Límit de càrrega",
        hubDescription: "Atura la càrrega de la bateria al percentatge que triïs, també per sota del 80% que permet el macOS.",
        enable: "Limita la càrrega de la bateria",
        enableCaption: "El macOS manté el límit, també quan el Mac dorm o el Vorssaint és tancat. Per sobre del límit, el Mac pot funcionar amb la bateria fins que hi arribi. El macOS encara carrega fins al 100% de tant en tant perquè la lectura de la bateria sigui precisa.",
        limitLabel: "Carrega fins al",
        activeFormat: "El macOS manté el límit al %d%%.",
        chargingToFull: "Aquesta vegada el macOS carrega fins al 100%. Després el límit es torna a aplicar.",
        approvalCaption: "Permet el Vorssaint a Ítems d’inici de sessió perquè el seu assistent protegit pugui definir el límit.",
        failed: "El macOS no ha confirmat el límit. Desactiva’l i torna’l a activar per provar-ho de nou.",
        unsupported: "El límit de càrrega necessita un MacBook amb el macOS 27."
    )

    static let sk = ChargeLimitStrings(
        pageTitle: "Limit nabíjania",
        hubDescription: "Zastaví nabíjanie batérie na percentách, ktoré si vyberiete, aj pod 80 %, ktoré povoľuje macOS.",
        enable: "Obmedziť nabíjanie batérie",
        enableCaption: "Limit drží macOS, aj keď Mac spí alebo je Vorssaint zatvorený. Nad limitom môže Mac bežať z batérie, kým naň neklesne. macOS občas aj tak nabije na 100 %, aby údaj o batérii zostal presný.",
        limitLabel: "Nabíjať do",
        activeFormat: "macOS drží limit na %d %%.",
        chargingToFull: "Tentoraz macOS nabíja na 100 %. Potom bude limit opäť platiť.",
        approvalCaption: "Povoľte Vorssaint v časti Položky a rozšírenia spúšťané pri prihlásení, aby jeho chránený pomocník mohol nastaviť limit.",
        failed: "macOS limit nepotvrdil. Vypnite ho a zapnite, aby sa to skúsilo znova.",
        unsupported: "Limit nabíjania vyžaduje MacBook s macOS 27."
    )

    static let cs = ChargeLimitStrings(
        pageTitle: "Limit nabíjení",
        hubDescription: "Zastaví nabíjení baterie na procentech, která si vyberete, i pod 80 %, která povoluje macOS.",
        enable: "Omezit nabíjení baterie",
        enableCaption: "Limit drží macOS, i když Mac spí nebo je Vorssaint zavřený. Nad limitem může Mac běžet z baterie, dokud na něj neklesne. macOS občas i tak nabije na 100 %, aby údaj o baterii zůstal přesný.",
        limitLabel: "Nabíjet do",
        activeFormat: "macOS drží limit na %d %%.",
        chargingToFull: "Tentokrát macOS nabíjí na 100 %. Potom bude limit znovu platit.",
        approvalCaption: "Povolte Vorssaint v části Položky přihlášení, aby jeho chráněný pomocník mohl nastavit limit.",
        failed: "macOS limit nepotvrdil. Vypněte ho a zapněte, aby se to zkusilo znovu.",
        unsupported: "Limit nabíjení vyžaduje MacBook s macOS 27."
    )

    static let de = ChargeLimitStrings(
        pageTitle: "Ladelimit",
        hubDescription: "Stoppt das Laden der Batterie beim gewählten Prozentwert, auch unter den 80 %, die macOS erlaubt.",
        enable: "Laden der Batterie begrenzen",
        enableCaption: "macOS hält das Limit, auch im Ruhezustand oder wenn Vorssaint geschlossen ist. Über dem Limit läuft der Mac eventuell mit Batterie, bis es erreicht ist. macOS lädt trotzdem ab und zu auf 100 %, damit die Batterieanzeige genau bleibt.",
        limitLabel: "Laden bis",
        activeFormat: "macOS hält das Limit bei %d %%.",
        chargingToFull: "macOS lädt dieses Mal auf 100 %. Danach gilt das Limit wieder.",
        approvalCaption: "Erlaube Vorssaint unter Anmeldeobjekte, damit das geschützte Hilfsprogramm das Limit setzen kann.",
        failed: "macOS hat das Limit nicht bestätigt. Schalte es aus und wieder ein, um es erneut zu versuchen.",
        unsupported: "Das Ladelimit benötigt ein MacBook mit macOS 27."
    )

    static let fr = ChargeLimitStrings(
        pageTitle: "Limite de charge",
        hubDescription: "Arrête la charge de la batterie au pourcentage choisi, même sous les 80 % autorisés par macOS.",
        enable: "Limiter la charge de la batterie",
        enableCaption: "macOS maintient la limite, même lorsque le Mac est en veille ou que Vorssaint est fermé. Au-dessus de la limite, le Mac peut utiliser la batterie jusqu’à l’atteindre. macOS charge tout de même à 100 % de temps en temps pour garder une mesure précise de la batterie.",
        limitLabel: "Charger jusqu’à",
        activeFormat: "macOS maintient la limite à %d %%.",
        chargingToFull: "macOS charge à 100 % cette fois. La limite s’appliquera de nouveau ensuite.",
        approvalCaption: "Autorisez Vorssaint dans Ouverture pour que son assistant protégé puisse définir la limite.",
        failed: "macOS n’a pas confirmé la limite. Désactivez-la puis réactivez-la pour réessayer.",
        unsupported: "La limite de charge nécessite un MacBook sous macOS 27."
    )

    static let it = ChargeLimitStrings(
        pageTitle: "Limite di carica",
        hubDescription: "Interrompe la carica della batteria alla percentuale che scegli, anche sotto l’80% consentito da macOS.",
        enable: "Limita la carica della batteria",
        enableCaption: "macOS mantiene il limite, anche quando il Mac è in stop o Vorssaint è chiuso. Sopra il limite, il Mac può usare la batteria finché non lo raggiunge. Ogni tanto macOS carica comunque al 100% per mantenere precisa la lettura della batteria.",
        limitLabel: "Carica fino a",
        activeFormat: "macOS mantiene il limite al %d%%.",
        chargingToFull: "Questa volta macOS sta caricando al 100%. Poi il limite tornerà attivo.",
        approvalCaption: "Consenti Vorssaint in Elementi login, così il suo assistente protetto può impostare il limite.",
        failed: "macOS non ha confermato il limite. Disattivalo e riattivalo per riprovare.",
        unsupported: "Il limite di carica richiede un MacBook con macOS 27."
    )

    static let ja = ChargeLimitStrings(
        pageTitle: "充電上限",
        hubDescription: "macOSで選べる80%より低い値も含め、選んだパーセントでバッテリーの充電を止めます。",
        enable: "バッテリーの充電を制限",
        enableCaption: "上限はmacOSが維持するため、Macのスリープ中やVorssaintの終了後も有効です。上限を超えているときは、上限に下がるまでバッテリーで動作することがあります。バッテリー残量を正確に保つため、macOSはときどき100%まで充電します。",
        limitLabel: "充電の上限",
        activeFormat: "macOSが上限を%d%%に維持しています。",
        chargingToFull: "今回はmacOSが100%まで充電しています。その後、上限が再び有効になります。",
        approvalCaption: "保護されたヘルパーが上限を設定できるように、ログイン項目でVorssaintを許可してください。",
        failed: "macOSが上限を確認できませんでした。オフにしてからオンにして、もう一度お試しください。",
        unsupported: "充電上限にはmacOS 27を搭載したMacBookが必要です。"
    )

    static let ko = ChargeLimitStrings(
        pageTitle: "충전 한도",
        hubDescription: "macOS가 허용하는 80%보다 낮은 값을 포함해, 선택한 퍼센트에서 배터리 충전을 멈춥니다.",
        enable: "배터리 충전 제한",
        enableCaption: "한도는 macOS가 유지하므로 Mac이 잠자는 동안이나 Vorssaint를 종료한 뒤에도 적용됩니다. 한도를 넘은 상태에서는 한도에 도달할 때까지 배터리로 작동할 수 있습니다. 배터리 잔량을 정확하게 유지하기 위해 macOS가 가끔 100%까지 충전합니다.",
        limitLabel: "충전 상한",
        activeFormat: "macOS가 한도를 %d%%로 유지하고 있습니다.",
        chargingToFull: "이번에는 macOS가 100%까지 충전하고 있습니다. 이후 한도가 다시 적용됩니다.",
        approvalCaption: "보호된 도우미가 한도를 설정할 수 있도록 로그인 항목에서 Vorssaint를 허용하세요.",
        failed: "macOS가 한도를 확인하지 않았습니다. 껐다가 다시 켜서 시도하세요.",
        unsupported: "충전 한도를 사용하려면 macOS 27이 설치된 MacBook이 필요합니다."
    )

    static let zhHans = ChargeLimitStrings(
        pageTitle: "充电上限",
        hubDescription: "在你选择的百分比停止给电池充电，可低于macOS允许的80%。",
        enable: "限制电池充电",
        enableCaption: "上限由macOS维持，Mac睡眠或Vorssaint关闭时同样有效。电量高于上限时，Mac可能会使用电池供电，直到降至上限。为保持电量读数准确，macOS仍会偶尔充电至100%。",
        limitLabel: "充电至",
        activeFormat: "macOS正将上限保持在%d%%。",
        chargingToFull: "macOS本次会充电至100%，之后上限将重新生效。",
        approvalCaption: "请在登录项中允许Vorssaint，以便其受保护的辅助程序设置上限。",
        failed: "macOS未确认该上限。请关闭后再打开以重试。",
        unsupported: "充电上限需要运行macOS 27的MacBook。"
    )

    static let zhTW = ChargeLimitStrings(
        pageTitle: "充電上限",
        hubDescription: "在你選擇的百分比停止為電池充電，可低於macOS允許的80%。",
        enable: "限制電池充電",
        enableCaption: "上限由macOS維持，Mac睡眠或Vorssaint關閉時同樣有效。電量高於上限時，Mac可能會使用電池供電，直到降至上限。為了讓電量讀數保持準確，macOS仍會偶爾充電至100%。",
        limitLabel: "充電至",
        activeFormat: "macOS正將上限維持在%d%%。",
        chargingToFull: "macOS這次會充電至100%，之後上限將重新生效。",
        approvalCaption: "請在登入項目中允許Vorssaint，讓受保護的輔助程式設定上限。",
        failed: "macOS未確認此上限。請關閉後再開啟以重試。",
        unsupported: "充電上限需要執行macOS 27的MacBook。"
    )

    static let zhHK = ChargeLimitStrings(
        pageTitle: "充電上限",
        hubDescription: "在你選擇的百分比停止為電池充電，可低於macOS容許的80%。",
        enable: "限制電池充電",
        enableCaption: "上限由macOS維持，Mac睡眠或Vorssaint關閉時同樣有效。電量高於上限時，Mac可能會使用電池供電，直至降至上限。為保持電量讀數準確，macOS仍會間中充電至100%。",
        limitLabel: "充電至",
        activeFormat: "macOS正將上限維持在%d%%。",
        chargingToFull: "macOS今次會充電至100%，之後上限會重新生效。",
        approvalCaption: "請在登入項目中允許Vorssaint，讓受保護的輔助程式設定上限。",
        failed: "macOS未確認此上限。請關閉後再開啟以重試。",
        unsupported: "充電上限需要執行macOS 27的MacBook。"
    )

    static let uk = ChargeLimitStrings(
        pageTitle: "Ліміт заряду",
        hubDescription: "Зупиняє заряджання на вибраному відсотку, зокрема нижче 80%, які дозволяє macOS.",
        enable: "Обмежувати заряд акумулятора",
        enableCaption: "Ліміт утримує macOS, навіть коли Mac спить або Vorssaint закрито. Якщо заряд вищий за ліміт, Mac може працювати від акумулятора, доки не досягне його. Іноді macOS усе ж заряджає до 100%, щоб показники акумулятора залишалися точними.",
        limitLabel: "Заряджати до",
        activeFormat: "macOS утримує ліміт %d%%.",
        chargingToFull: "Цього разу macOS заряджає до 100%. Потім ліміт знову почне діяти.",
        approvalCaption: "Дозвольте Vorssaint у розділі «Автозапуск», щоб його захищений помічник міг задати ліміт.",
        failed: "macOS не підтвердила ліміт. Вимкніть і ввімкніть його, щоб спробувати ще раз.",
        unsupported: "Для ліміту заряду потрібен MacBook із macOS 27."
    )
}
