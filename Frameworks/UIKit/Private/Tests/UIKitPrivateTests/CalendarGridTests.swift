import Foundation
import Testing
@testable import UIKitPrivate

// A calendar view's month; the sizes were observed on Mac Catalyst 27.0.
@Suite struct CalendarGridTests {
    @Test func sizes() {
        #expect(CalendarGrid.size(fittingWidth: 200) == CGSize(width: 280, height: 303.5))
        #expect(CalendarGrid.size(fittingWidth: 300) == CGSize(width: 300, height: 318))
        #expect(CalendarGrid.size(fittingWidth: 320) == CGSize(width: 320, height: 332))
        #expect(CalendarGrid.size(fittingWidth: 360) == CGSize(width: 360, height: 360.5))
        #expect(CalendarGrid.size(fittingWidth: 391) == CGSize(width: 391, height: 383))
        #expect(CalendarGrid.size(fittingWidth: 700) == CGSize(width: 391, height: 383))
    }

    @Test func places() {
        // March 2025 starts on a Saturday (7); weeks start on Sunday (1).
        let march = CalendarGrid(firstWeekdayOfMonth: 7, firstWeekday: 1, days: 31)
        #expect(march.leadingBlanks == 6)
        #expect(march.place(ofDay: 1)! == (0, 6) && march.place(ofDay: 2)! == (1, 0) && march.place(ofDay: 31)! == (5, 1))
        #expect(march.place(ofDay: 0) == nil && march.place(ofDay: 32) == nil)
        #expect(march.day(row: 0, column: 5) == nil && march.day(row: 0, column: 6) == 1 && march.day(row: 5, column: 2) == nil)
        let monday = CalendarGrid(firstWeekdayOfMonth: 7, firstWeekday: 2, days: 31)
        #expect(monday.leadingBlanks == 5 && monday.weekday(ofColumn: 0) == 2 && monday.weekday(ofColumn: 6) == 1)
    }

    @Test func gregorian() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        calendar.firstWeekday = 1
        let grid = CalendarGrid(year: 2025, month: 3, calendar: calendar)
        #expect(grid == CalendarGrid(firstWeekdayOfMonth: 7, firstWeekday: 1, days: 31))
        #expect(CalendarGrid(year: 2024, month: 2, calendar: calendar)?.days == 29)
    }

    @Test func geometry() {
        let bounds = CGRect(x: 0, y: 0, width: 280, height: 320)
        #expect(CalendarGrid.cellRect(row: 0, column: 0, in: bounds) == CGRect(x: 0, y: 80, width: 40, height: 40))
        #expect(CalendarGrid.cell(at: CGPoint(x: 45, y: 125), in: bounds)! == (1, 1))
        #expect(CalendarGrid.cell(at: CGPoint(x: 45, y: 60), in: bounds) == nil)
        #expect(CalendarGrid.headerButton(at: CGPoint(x: 270, y: 20), in: bounds) == 1)
        #expect(CalendarGrid.headerButton(at: CGPoint(x: 220, y: 20), in: bounds) == -1)
        #expect(CalendarGrid.headerButton(at: CGPoint(x: 20, y: 20), in: bounds) == nil)
    }

    @Test func months() {
        #expect(CalendarGrid.month(12, ofYear: 2025, movedBy: 1) == (2026, 1))
        #expect(CalendarGrid.month(1, ofYear: 2025, movedBy: -1) == (2024, 12))
        #expect(CalendarGrid.month(5, ofYear: 2025, movedBy: 0) == (2025, 5))
    }
}
