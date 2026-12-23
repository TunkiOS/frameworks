import MobileTimerUI
import UIKit

// The names, types and values are those of macOS 27.0, whose Mac Catalyst has Apple's framework: this passes there too.

func check(_ condition: Bool, _ what: String, line: Int = #line) {
    if !condition { fatalError("\(what) (line \(line))") }
}

func testTimeView() {
    let view = MTUITimeView(frame: .zero)
    check(view.text == nil && view.time == 0, "nothing at first")
    for (seconds, text) in [(0, "00:00.00"), (0.999, "00:00.99"), (59.996, "00:59.99"), (3599.99, "59:59.98"), (3661.25, "1:01:01.25"), (-1, "00:00.00")] {
        view.time = seconds
        check(view.text == text, "\(seconds) seconds")
    }
}

func testDateLabels() {
    let label = MTUIDateLabel(frame: .zero)
    check(label.date == nil && label.dateLabel.text == nil && label.font.pointSize == 17 && label.intrinsicContentSize == .zero, "a label")
    label.timeZone = TimeZone(secondsFromGMT: 0)
    label.date = Date(timeIntervalSinceReferenceDate: 788_918_400 + 3 * 3600 + 15 * 60)
    check(label.dateLabel.text?.contains("15") == true && label.intrinsicContentSize.width > 0, "a time")
    check(label.dateLabel.text?.contains { $0.isWhitespace } == false, "without a gap")

    let digital = MTUIDigitalClockLabel(frame: .zero)
    check(digital.font.pointSize == 25 && digital.timeDesignatorFont.pointSize == 14, "a digital clock")
    check(digital.setHour(15, minute: 7) && !digital.setHour(15, minute: 7) && digital.dateLabel.text?.contains(":07") == true, "an hour and a minute")
}

func testAnalogClock() {
    typealias Clock = MTUIAnalogClockView
    check(Clock.analogClock(withStyle: 0) == nil && Clock.size(forStyle: 0) == .zero && Clock.style() == -1 && Clock.clockSize() == .zero, "no style")
    check(Clock.size(forStyle: 1) == CGSize(width: 120, height: 120) && Clock.class(forStyle: 1) == MTUICollectionCellAnalogClockView.self, "the style of cells")
    let clock = Clock.analogClock(withStyle: 1)!
    check(clock.frame.size == CGSize(width: 120, height: 120) && clock.intrinsicContentSize == clock.frame.size && clock.style == 1, "its size")
    check(clock.time == nil && clock.runMode == -1 && clock.updateInterval() == 0.075 && clock.coarseUpdateInterval() == 2.5 && !clock.isStarted, "a clock")
    check(clock.faceView.image?.size == clock.frame.size, "its face")
    clock.timeZone = TimeZone(secondsFromGMT: 0)
    let midnight = Date(timeIntervalSinceReferenceDate: 788_918_400)
    for (hours, hour, minute, isNight) in [(0, 0, 0, true), (5.99, 5, 59, true), (6, 6, 0, false), (17.99, 17, 59, false), (18, 18, 0, true)] {
        clock.time = midnight + hours * 3600
        check(clock.hour == hour && clock.minute == minute && clock.isNighttime == isNight, "\(hours) hours")
    }
    // 3:15:30: the hour's hand is at 97.5 degrees, the minute's at 90 and the second's at 180.
    clock.setTime(midnight + 3 * 3600 + 15 * 60 + 30, animated: false)
    func isTurned(_ height: CGFloat, _ degrees: Double) -> Bool {
        clock.subviews.contains { $0.bounds.height == height && abs($0.transform.a - cos(degrees * .pi / 180)) < 1e-6 && abs($0.transform.b - sin(degrees * .pi / 180)) < 1e-6 }
    }
    check(isTurned(32, 97.5) && isTurned(55, 90) && isTurned(61, 180), "the hands")
    clock.timeZone = TimeZone(secondsFromGMT: 3 * 3600)
    check(clock.hour == 6, "another time zone")

    // Apple's only goes with a run mode.
    clock.runMode = 0
    clock.start()
    check(clock.isStarted && Clock.isClockRegistered(clock) && abs(clock.time!.timeIntervalSinceNow) < 1, "it goes")
    let time = clock.time!
    let end = Date(timeIntervalSinceNow: 5)
    while clock.time == time, Date() < end { RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.05)) }
    check(clock.time! > time, "with the time")
    clock.stop()
    check(!clock.isStarted && !Clock.isClockRegistered(clock), "until it stops")
}

func testWorldClock() {
    typealias Cell = MTUIWorldClockCellView
    // Apple's names the day by the time it is now, whatever the date is.
    let now = Date(), secondOfDay = Int(now.timeIntervalSince(Calendar.current.startOfDay(for: now)))
    for (offset, text) in [(0, "+0 HRS"), (3600, "+1 HR"), (-3600, "-1 HR"), (19800, "+5:30"), (1800, "+30 MINS"), (-18300, "-5:05"), (90, "+1 MINS"),
                           (30, "+0 MINS"), (43200, "+12 HRS"), (-86400, "-24 HRS"), (86400, "+24 HRS")] {
        let there = secondOfDay + offset, day = there < 0 ? "Yesterday" : there >= 86400 ? "Tomorrow" : "Today"
        func shown(_ abbreviation: String?, _ space: Bool) -> String {
            Cell.dayAndTimeZoneOffsetString(from: now, withTimeZoneOffset: offset, timeZoneAbbreviation: abbreviation, spaceBeforeTimeDesignator: space)
        }
        check(shown(nil, true) == "\(day), \(text)" && shown("ABC", true) == "\(day), ABC, \(text)", "\(offset) seconds away")
        check(shown(nil, false) == "\(day), " + text.filter { $0 != " " }, "\(offset) seconds away without a space")
    }

    check(Cell.defaultHeight == 96, "the height")
    let cell = Cell(frame: CGRect(x: 0, y: 0, width: 320, height: 96))
    check(!cell.started && cell.runMode == 2 && cell.updateInterval() == 1 && cell.coarseUpdateInterval() == 60 && !cell.shouldStackViews, "a cell")
    check(cell.nameLabel.font.pointSize == 28 && cell.combinedLabel.font.pointSize == 15 && cell.digitalClock.font.pointSize == 40, "its fonts")
    check(cell.combinedLabel.text == nil, "without a time zone")
    cell.nameLabel.text = "Here"
    cell.setTimeZone(.current)
    cell.layoutIfNeeded()
    check(cell.combinedLabel.text == "Today, +0HRS" && cell.digitalClock.dateLabel.text != nil, "here")
    check(cell.digitalClock.frame.maxX == 312 && cell.nameLabel.frame.minX == 8 && cell.nameLabel.frame.maxX <= cell.digitalClock.frame.minX, "side by side")
    cell.start()
    check(cell.started && MTUIAnalogClockView.isClockRegistered(cell), "it goes")
    cell.stop()
    cell.setEditing(true, animated: false)
    cell.layoutIfNeeded()
    check(!cell.started && cell.digitalClock.isHidden && cell.nameLabel.frame.width == 304, "editing")
}

func testGlyphs() {
    var widths: [CGFloat] = []
    for style in 0..<2 as Range<UInt> {
        let view = MTUIGlyphTimeView(font: .systemFont(ofSize: 17), textColor: .red, glyphName: "bell.fill", style: style)
        view.timeLabel.text = "12:34"
        check(view.glyphName == "bell.fill" && view.style == style && view.timeLabel.textColor == .red, "a glyph and a time")
        check(view.glyphImageView.image?.renderingMode == .alwaysOriginal, "the color is in the image")
        let size = UIImage.SymbolConfiguration(pointSize: UIFont.systemFont(ofSize: 17).capHeight * 1.2, weight: .regular)
        check(view.glyphImageView.image?.size == UIImage(systemName: "bell.fill", withConfiguration: size)?.size, "the symbol's size")
        widths.append(view.systemLayoutSizeFitting(UIView.layoutFittingCompressedSize).width)
        view.setComponentColor(.blue)
        check(view.timeLabel.textColor == .blue, "another color")
    }
    check(widths[1] - widths[0] == 3, "style 1 has more room")
    for points in [12, 34, 60] as [CGFloat] {
        let font = UIFont.systemFont(ofSize: points), view = MTUIGlyphTimeView(font: font, textColor: .red, glyphName: "bell.fill", style: 0)
        let expected = UIImage(systemName: "bell.fill", withConfiguration: UIImage.SymbolConfiguration(pointSize: font.capHeight * 1.2, weight: .regular))
        check(view.glyphImageView.image?.size == expected?.size, "the symbol's size for \(points) points")
    }
}

func testCountdown() {
    let view = MTUITimerCountdownView(barColor: .red, backgroundBarColor: .gray, barWidth: 6)
    view.frame = CGRect(x: 0, y: 0, width: 100, height: 80)
    view.layoutIfNeeded()
    check(view.state == .stopped && !view.isStarted() && view.barWidth == 6 && view.remainingTime == 0 && view.duration == 0, "a ring")
    check(view.backgroundCircleLayer.path?.boundingBoxOfPath == CGRect(x: 3, y: -7, width: 94, height: 94), "as wide as the view")
    view.setAnimationRemainingTime(30, totalTime: 60)
    check(view.remainingTime == 30 && view.duration == 60 && view.state == .stopped, "times")
    let steps: [(() -> Void, MTUITimerCountdownState)] = [(view.start, .running), (view.pause, .paused), (view.resume, .running), (view.pause, .paused),
                                                         (view.stop, .stopped), (view.resume, .running), (view.stop, .stopped)]
    for (index, (step, state)) in steps.enumerated() {
        step()
        check(view.state == state && view.isStarted() == (state != .stopped), "step \(index)")
        check((view.countdownCircleLayer.animationKeys()?.isEmpty == false) == (state != .stopped), "its animation in step \(index)")
        // Apple's layer stands still from the time it is stopped while paused.
        check((index > 3 || (view.countdownCircleLayer.speed == 0) == (state == .paused)) && view.remainingTime == 30, "its time in step \(index)")
    }
}

func testTableCells() {
    for style in [.default, .subtitle, .value1] as [UITableViewCell.CellStyle] {
        for cell in [MTUIBaseTableViewCell(style: style, reuseIdentifier: "x"), MTUIChevronTableViewCell(style: style, reuseIdentifier: "x")] {
            check(cell.reuseIdentifier == "x" && (cell.detailTextLabel == nil) == (style == .default) && cell.preferredHeight() == -1, "a row")
            check(cell.backgroundColor == .systemGroupedBackground && cell.textLabel?.textColor == .white, "its colors")
            check(cell.selectedBackgroundView?.backgroundColor == .quaternaryLabel, "its color while selected")
            check(cell.accessoryType == (cell is MTUIChevronTableViewCell ? .disclosureIndicator : .none), "its arrow")
        }
    }
    let cell = MTUIBaseTableViewCell()
    check(cell.reuseIdentifier == "kMTUIBaseTableViewCellIdentifier" && cell.detailTextLabel != nil, "a row without a style")
    let below = MTUIBaseTableViewCell(style: .subtitle, reuseIdentifier: nil)
    check(cell.detailTextLabel?.font == below.detailTextLabel?.font && cell.detailTextLabel?.font != cell.textLabel?.font, "its second label is the smaller one")
}

testTimeView()
testDateLabels()
testAnalogClock()
testWorldClock()
testGlyphs()
testCountdown()
testTableCells()
check(!MTUIShouldUseLargePadLayout() || UIDevice.current.userInterfaceIdiom == .pad, "the large layout is for tablets")
print("MobileTimerUI tests passed")
