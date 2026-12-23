import Foundation
import MobileTimerPrivate

private nonisolated(unsafe) let shared = MTDateFormatting()
/// Holds the text, because a class can't have a stored property of another module's type. It is made again when the language changes.
private final class TextBox: @unchecked Sendable {
    private let lock = NSLock()
    private var stored: TimeText?
    private var token: (any NSObjectProtocol)?

    init() {
        token = NotificationCenter.default.addObserver(forName: NSLocale.currentLocaleDidChangeNotification, object: nil, queue: nil) { [weak self] _ in
            guard let self else { return }
            lock.withLock { self.stored = nil }
        }
    }
    deinit { token.map(NotificationCenter.default.removeObserver) }
    var text: TimeText {
        lock.withLock {
            let text = stored ?? TimeText(locale: .current)
            stored = text
            return text
        }
    }
}

@objc @implementation
extension MTDateFormatting {
    private final let box = TextBox()

    @objc(sharedInstance)
    class func sharedInstance() -> Self { unsafeDowncast(shared, to: self) }

    var use24HourTime: Bool { box.text.has24Hours }
    var timeDesignatorAppearsBeforeTime: Bool { box.text.startsWithWord }
    var usesFlexibleDayPeriods: Bool { box.text.usesPartsOfTheDay }

    @objc(localizedTimeStringFromDate:timeDesignator:)
    func localizedTimeString(from date: Date, timeDesignator: AutoreleasingUnsafeMutablePointer<NSString?>?) -> String {
        localizedTimeString(from: date, for: nil, timeDesignator: timeDesignator)
    }
    @objc(localizedTimeStringFromDate:forTimeZone:timeDesignator:)
    func localizedTimeString(from date: Date, for timeZone: TimeZone?, timeDesignator: AutoreleasingUnsafeMutablePointer<NSString?>?) -> String {
        timeDesignator?.pointee = self.timeDesignator(for: date, timeZone: timeZone) as NSString?
        return box.text.digits(date, in: timeZone ?? .current)
    }
    @objc(timeDesignatorForDate:)
    func timeDesignator(for date: Date) -> String? { timeDesignator(for: date, timeZone: nil) }
    @objc(timeDesignatorForDate:timeZone:)
    func timeDesignator(for date: Date, timeZone: TimeZone?) -> String? { box.text.word(date, in: timeZone ?? .current) }
}
