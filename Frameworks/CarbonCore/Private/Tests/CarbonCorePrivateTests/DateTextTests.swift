import GraphiteCore
import Testing
@testable import CarbonCorePrivate

// Dates and times as text and as long records, from the Date, Time, and
// Measurement Utilities Reference.

@Suite struct DateTextTests {

    private func moment(_ year: Int16, _ month: Int16, _ day: Int16, _ hour: Int16 = 0, _ minute: Int16 = 0, _ second: Int16 = 0) -> MacDate {
        MacDate(DateParts(year: year, month: month, day: day, hour: hour, minute: minute, second: second))
    }

    @Test func writing() {
        let date = moment(1992, 1, 31, 13, 5, 9)
        #expect(DateText.date(date, .short) == "1/31/92")
        #expect(DateText.date(date, .abbreviated) == "Fri, Jan 31, 1992")
        #expect(DateText.date(date, .long) == "Friday, January 31, 1992")
        #expect(DateText.time(date, seconds: false) == "1:05 PM" && DateText.time(date, seconds: true) == "1:05:09 PM")
        #expect(DateText.time(moment(1904, 1, 1), seconds: false) == "12:00 AM")
        #expect(DateText.date(moment(2005, 3, 4), .short) == "3/4/05")
    }

    private func read(_ text: String, today: MacDate? = nil) -> (parts: [Int16], length: Int, status: DateReadStatus) {
        let found = DateText.readDate(Array(text.utf8), today: today ?? moment(2008, 6, 15))
        return ([found.date.year, found.date.month, found.date.day], found.length, found.status)
    }

    @Test func readingDates() {
        #expect(read("1/31/92") == ([1992, 1, 31], 7, []))
        #expect(read("Friday, January 31, 1992") == ([1992, 1, 31], 24, .hasMonthName))
        #expect(read("Fri, Jan 31, 1992 at 5") == ([1992, 1, 31], 17, [.hasMonthName, .hasMoreText]))
        #expect(read("31 january 1992") == ([1992, 1, 31], 15, [.hasMonthName, .otherOrder]))
        #expect(read("31-1-1992") == ([1992, 1, 31], 9, [.otherOrder, .otherSeparator]))
        #expect(read("1992-01-31") == ([1992, 1, 31], 10, [.otherOrder, .otherSeparator]))
        #expect(read("1/31.92") == ([1992, 1, 31], 7, [.otherSeparator, .mixedSeparators]))
        #expect(DateText.readDate(Array("1/31/92".utf8)).date.dayOfWeek == 6)
    }

    @Test func whatADateLeavesOut() {
        #expect(read("3/4") == ([2008, 3, 4], 3, []))
        #expect(read("March 4") == ([2008, 3, 4], 7, .hasMonthName))
        // Years of two digits are the nearest ones.
        #expect(read("3/4/45").parts[0] == 2045 && read("3/4/70").parts[0] == 1970)
        #expect(read("3/4/02", today: moment(1998, 1, 1)).parts[0] == 2002)
        // The number before a colon starts a time.
        #expect(read("3/4 5:30") == ([2008, 3, 4], 3, .hasMoreText))
    }

    @Test func noDates() {
        #expect(read("").status == .notFound && read("hello").status == .notFound && read("5").status == .notFound)
        #expect(read("2/30/2008").status == .invalid && read("13/13/2008").status == .invalid)
        #expect(read("2/29/2008").status == [] && read("2/29/2007").status == .invalid)
    }

    private func time(_ text: String) -> (parts: [Int16], length: Int, status: DateReadStatus) {
        let found = DateText.readTime(Array(text.utf8))
        return ([found.hour, found.minute, found.second], found.length, found.status)
    }

    @Test func readingTimes() {
        #expect(time("1:05:09 PM") == ([13, 5, 9], 10, []))
        #expect(time("12:00 am") == ([0, 0, 0], 8, []) && time("12:30pm") == ([12, 30, 0], 7, []))
        #expect(time("17:45") == ([17, 45, 0], 5, []) && time("5 p") == ([17, 0, 0], 3, []))
        #expect(time("17.45") == ([17, 45, 0], 5, .otherSeparator))
        #expect(time("5:30, then") == ([5, 30, 0], 4, .hasMoreText))
        #expect(time("noon").status == .notFound && time("25:00").status == .invalid && time("5:60").status == .invalid)
    }

    @Test func validity() {
        var date = LongDate(moment(2008, 2, 29, 12, 30))
        #expect(date.invalidField(checking: 0x7FF) == nil && date.date == moment(2008, 2, 29, 12, 30))
        date[.year] = 2007
        #expect(date.invalidField(checking: 0x7F) == .day && date.invalidField(checking: 1 << 1) == nil)
        date[.second] = 60
        #expect(date.invalidField(checking: 0x7F) == .second)
        #expect(LongDate(moment(2050, 1, 1)).invalidField(checking: LongDate.smallDates | 0x7F) == .year)
    }

    @Test func changing() {
        var date = moment(2008, 1, 30, 9, 0)
        func change(_ field: LongDate.Field, _ step: Int, _ value: Int16 = 0) -> LongDate.Change {
            LongDate.change(&date, field.rawValue, by: step, to: value, checking: 0x7F)
        }
        #expect(change(.day, 1) == .done && date == moment(2008, 1, 31, 9))
        #expect(change(.day, 1) == .outOfRange && change(.month, 1) == .outOfRange && date == moment(2008, 1, 31, 9))
        #expect(change(.month, 0, 12) == .done && date == moment(2008, 12, 31, 9))
        #expect(change(.half, 1) == .done && date == moment(2008, 12, 31, 21) && change(.half, -1) == .done && date == moment(2008, 12, 31, 9))
        #expect(change(.dayOfWeek, -1) == .done && date == moment(2008, 12, 30, 9))
        #expect(change(.weekOfYear, 0, 1) == .done && LongDate(date)[.weekOfYear] == 1)
        #expect(LongDate.change(&date, 12, by: 1, to: 0, checking: 0) == .badField)
    }
}
