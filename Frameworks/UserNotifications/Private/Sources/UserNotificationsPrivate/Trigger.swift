import Foundation

/// When a notification is delivered.
public enum Trigger: Equatable, Sendable {
    case interval(TimeInterval, repeats: Bool)
    case calendar(DateComponents, repeats: Bool)
    /// By a server, and never by this program.
    case push

    public var repeats: Bool {
        switch self {
        case .interval(_, let repeats), .calendar(_, let repeats): return repeats
        case .push: return false
        }
    }

    /// The next time after a date, or nil if there is none.
    public func next(after date: Date, calendar: Calendar = .current) -> Date? {
        switch self {
        case .interval(let seconds, _): return date.addingTimeInterval(seconds)
        case .calendar(let components, _):
            var calendar = components.calendar ?? calendar
            if let zone = components.timeZone { calendar.timeZone = zone }
            return calendar.nextDate(after: date, matching: components, matchingPolicy: .nextTime)
        case .push: return nil
        }
    }
}

/// The files that can be attached to notifications.
public enum AttachmentType {
    private static let types = [
        "png": "public.png", "jpg": "public.jpeg", "jpeg": "public.jpeg", "jpe": "public.jpeg", "gif": "com.compuserve.gif", "heic": "public.heic",
        "heif": "public.heif", "aif": "public.aiff-audio", "aiff": "public.aiff-audio", "wav": "com.microsoft.waveform-audio",
        "wave": "com.microsoft.waveform-audio", "mp3": "public.mp3", "m4a": "com.apple.m4a-audio", "mpg": "public.mpeg", "mpeg": "public.mpeg",
        "m2v": "public.mpeg-2-video", "mp4": "public.mpeg-4", "avi": "public.avi", "mov": "com.apple.quicktime-movie", "qt": "com.apple.quicktime-movie",
    ]

    /// The type of a file with an extension, or of the type that a program says it is. It is nil if it can't be attached.
    public static func type(hint: String?, extension name: String) -> String? {
        if let hint { return types.values.contains(hint) ? hint : nil }
        return types[name.lowercased()]
    }
}
