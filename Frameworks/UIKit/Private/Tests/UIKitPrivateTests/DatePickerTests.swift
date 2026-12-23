import Testing
@testable import UIKitPrivate

@Test func dateRange() {
    var range = DateRange(raw: 0, minimum: 100, maximum: 1000)
    #expect(range.value == 100)
    range.raw = 5000
    #expect(range.value == 1000)
    range.minimum = 2000
    #expect(range.value == 5000)
    range.minimum = nil
    range.maximum = nil
    #expect(range.value == 5000)
    #expect(DateRange(raw: 7, minimum: nil, maximum: 5).value == 5)
}

@Test func datePickerMath() {
    #expect(DatePickerMath.isValidMinuteInterval(1) && DatePickerMath.isValidMinuteInterval(15) && DatePickerMath.isValidMinuteInterval(30))
    #expect(!DatePickerMath.isValidMinuteInterval(0) && !DatePickerMath.isValidMinuteInterval(7) && !DatePickerMath.isValidMinuteInterval(60))
    #expect(DatePickerMath.secondsToRoundDown(minute: 17, interval: 30) == 17 * 60)
    #expect(DatePickerMath.secondsToRoundDown(minute: 47, interval: 15) == 2 * 60)
    #expect(DatePickerMath.secondsToRoundDown(minute: 47, interval: 1) == 0)
    #expect(DatePickerMath.countDown(125, interval: 1) == 120)
    #expect(DatePickerMath.countDown(-5, interval: 1) == 60)
    #expect(DatePickerMath.countDown(0, interval: 1) == 60)
    #expect(DatePickerMath.countDown(59, interval: 1) == 60)
    #expect(DatePickerMath.countDown(86_399, interval: 1) == 86_340)
    #expect(DatePickerMath.countDown(86_400, interval: 1) == 60)
    #expect(DatePickerMath.countDown(100_000, interval: 1) == 60)
    #expect(DatePickerMath.countDown(11_250, interval: 1) == 11_220)
    #expect(DatePickerMath.countDown(29 * 60, interval: 15) == 900)
    #expect(DatePickerMath.countDown(0, interval: 15) == 900)
    #expect(DatePickerMath.countDown(86_340, interval: 15) == 85_500)
    #expect(DatePickerMath.countDown(1000, interval: 5) == 900)
}
