import Foundation
import Testing
@testable import UIKitPrivate

@Test func dateFields() {
    #expect(DateFields.parts(of: "M/d/y") == [.field("M"), .literal("/"), .field("d"), .literal("/"), .field("y")])
    #expect(DateFields.parts(of: "dd.MM.y, HH:mm") == [.field("dd"), .literal("."), .field("MM"), .literal("."), .field("y"),
                                                        .literal(", "), .field("HH"), .literal(":"), .field("mm")])
    #expect(DateFields.parts(of: "h 'h' mm") == [.field("h"), .literal(" h "), .field("mm")])
    #expect(DateFields.parts(of: "H:mm ") == [.field("H"), .literal(":"), .field("mm"), .literal(" ")])
    let us = Locale(identifier: "en_US")
    #expect(DateFields.format(mode: .date, locale: us) == "M/d/y")
    #expect(DateFields.format(mode: .countDownTimer, locale: us) == "H:mm ")
    #expect(DateFields.format(mode: .yearAndMonth, locale: us) == DateFields.format(mode: .time, locale: us))
    #expect(DateFields.format(mode: .dateAndTime, locale: Locale(identifier: "en_GB")) == "dd/MM/y, HH:mm")
    #expect(DateFields.unit(of: "MM") == .month && DateFields.unit(of: "a") == .hour && DateFields.isPeriod("a"))
    #expect(DateFields.maximumDigits(of: "y") == 4 && DateFields.maximumDigits(of: "d") == 2)
    #expect(DateFields.typed("13", pattern: "M", minuteInterval: 1) == nil)
    #expect(DateFields.typed("0", pattern: "M", minuteInterval: 1) == 1)
    #expect(DateFields.typed("45", pattern: "mm", minuteInterval: 1) == 45)
    #expect(DateFields.typed("60", pattern: "mm", minuteInterval: 1) == nil)
    #expect(DateFields.typed("1999", pattern: "y", minuteInterval: 1) == 1999)
    #expect(DateFields.hourOfDay(12, pattern: "h", current: 14) == 12)
    #expect(DateFields.hourOfDay(12, pattern: "h", current: 2) == 0)
    #expect(DateFields.hourOfDay(3, pattern: "h", current: 14) == 15)
    #expect(DateFields.hourOfDay(24, pattern: "k", current: 3) == 0)
}
