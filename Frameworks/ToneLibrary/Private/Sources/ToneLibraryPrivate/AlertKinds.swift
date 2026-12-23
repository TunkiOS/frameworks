/// What alerts are for, in the order of their numbers, with the usual tone of each.
public enum AlertKinds {
    /// QUIRK: these are what Apple's TLToneManager gives as the default tones on macOS 27.0; `kinds` in the tests pins some.
    private static let all: [(name: String, tone: String?)] = [
        ("None", nil), ("IncomingCall", "<default>"), ("TextMessage", "texttone:Note"),
        ("TextMessageInConversation", "texttone:Text-Message-Alert-In-Conversation"), ("NewVoicemail", "texttone:Droplet"), ("NewMail", none),
        ("SentMail", "texttone:Sent Mail"), ("SentTweet", "texttone:Sent Tweet"), ("FacebookPost", "texttone:Sharing Post"),
        ("PhotosNotification", "texttone:Photos Sharing Post"), ("CalendarAlert", "texttone:Calendar Alert"), ("ReminderAlert", "texttone:Reminder Alert"),
        ("AirDropInvitation", "texttone:Air Drop Invitation"), ("Alarm", "system:Radial"), ("Timer", "system:Radial"), ("DigitalTouch", none),
        ("SystemNotification", none), ("AppNotification", "texttone:Rebound"), ("Emergency", none), ("Activity", none), ("Passbook", none),
        ("Breathe", none), ("SOS", none), ("ContinuityKeyboard", none), ("WalkieTalkie", none), ("Health", "texttone:Health"), ("Sleep", none),
        ("Handwashing", none), ("Classroom", "system:Sencha"), ("SoundRecognition", "texttone:Rebound"),
    ]
    private static let endings = ["playedToEnd", "reachedMaximumDuration", "stopped", "userInterruption", "systemInterruption", "failed"]

    /// The identifier for silence.
    public static let none = "<none>"

    public static func name(_ kind: Int) -> String { all.indices.contains(kind) ? "TLAlertType" + all[kind].name : "????" }
    public static func endingName(_ ending: Int) -> String { endings.indices.contains(ending) ? endings[ending] : "????" }
    public static func usualTone(_ kind: Int) -> String? { all.indices.contains(kind) ? all[kind].tone : nil }
    /// The tone it has now. Nobody can choose another one here.
    ///
    /// QUIRK: an emergency has the tone of a text message, although its usual one is silence. Observed on macOS 27.0; `kinds` pins it.
    public static func currentTone(_ kind: Int) -> String? { name(kind) == "TLAlertTypeEmergency" ? "texttone:Note" : usualTone(kind) }
    /// Whether its sound starts again at its end: calls, alarms, timers and classrooms.
    public static func repeats(_ kind: Int) -> Bool { [1, 13, 14, 28].contains(kind) }
}
