import Foundation
import MobileTimer
import MobileTimerSupport

func check(_ isTrue: Bool, _ what: String, line: Int = #line) {
    precondition(isTrue, "line \(line): \(what)")
}
func wait(_ seconds: Double) { RunLoop.main.run(until: .now + seconds) }

final class Clock: NSObject, StopwatchDateProvider {
    var now = Date.now
    func date() -> Date { now }
    func update(_ date: Date) { now = date }
}
final class Display: NSObject, StopwatchViewModelDelegate {
    var calls: [String] = [], lap = -1.0, total = -1.0, isRunning = false, isStopped = false, updates = 0
    func didUpdateCurrentInterval(_ currentInterval: TimeInterval, adjustedCurrentInterval: TimeInterval, totalInterval: TimeInterval, adjustedTotalInterval: TimeInterval,
                                  isStopwatchRunning isRunning: Bool, isStopwatchStopped isStopped: Bool) {
        (lap, total, self.isRunning, self.isStopped) = (currentInterval, totalInterval, isRunning, isStopped)
        updates += 1
    }
    func didStartLapTimer() { calls.append("start") }
    func didPauseLapTimer() { calls.append("pause") }
    func didPauseStopwatch() { calls.append("stand") }
    func didResumeLapTimer() { calls.append("resume") }
    func didLapLapTimer() { calls.append("lap") }
    func didResetLapTimer() { calls.append("reset") }
    func didClearAllLaps() { calls.append("clear") }
    func didAddLap(_ lap: TimeInterval) { calls.append("add \(lap)") }
}

/// The calls and the values are those of Apple's framework on macOS 27.0, where the time that is shown while it runs is always the real one.
func testCourse() {
    let clock = Clock(), zero = clock.now, display = Display()
    let model = MTStopwatchViewModel(stopwatch: MTMutableStopwatch(), manager: MTStopwatchManager(), delegate: display, dateProvider: clock, registerForNotifications: false,
                                     broadcastUpdates: false)
    func at(_ time: Double, _ change: () -> Void) -> MTStopwatch {
        clock.now = zero + time
        change()
        return model.stopwatch
    }
    var stopwatch = at(0, model.startLapTimer)
    check(stopwatch.state == .running && stopwatch.startDate == zero, "started")
    stopwatch = at(2, model.lapLapTimer)
    check(stopwatch.laps == [2] && stopwatch.previousLapsTotalInterval == 2 && stopwatch.startDate == zero + 2, "a lap")
    _ = at(5, model.lapLapTimer)
    stopwatch = at(6, model.pauseLapTimer)
    check(stopwatch.state == .paused && stopwatch.offset == 1 && stopwatch.startDate == nil && stopwatch.laps == [2, 3], "paused")
    stopwatch = at(8, model.updateTime)
    check(display.lap == 1 && display.total == 6 && !display.isRunning && !display.isStopped && stopwatch.currentInterval == 1, "shown")
    _ = at(9, model.resumeLapTimer)
    stopwatch = at(11, model.lapLapTimer)
    check(stopwatch.laps == [2, 3, 3] && stopwatch.offset == 0 && (0...2).map(model.runningTotal(forLap:)) == [0, 2, 5], "laps")
    _ = at(12, model.pauseLapTimer)
    stopwatch = at(14, model.clearAllLaps)
    check(stopwatch.laps == [] && stopwatch.previousLapsTotalInterval == 0 && stopwatch.offset == 1 && stopwatch.state == .paused, "cleared")
    stopwatch = at(15, model.resetLapTimer)
    check(stopwatch.state == .stopped && stopwatch.offset == 0 && stopwatch.currentInterval == 0 && display.total == 0 && display.isStopped, "reset")
    for change in [model.lapLapTimer, model.resumeLapTimer, model.pauseLapTimer] { stopwatch = at(16, change) }
    check(stopwatch.state == .stopped && stopwatch.laps == [], "nothing to do")
    _ = at(20, model.startLapTimer)
    stopwatch = at(21) { model.addLap(4) }
    check(stopwatch.laps == [4] && stopwatch.startDate == zero + 20 && display.calls.filter { $0 != "stand" } == [], "added")
}

func testTime() {
    let provider = DefaultDateProvider()
    provider.update(.distantPast)
    check(abs(provider.date().timeIntervalSinceNow) < 1, "the real time")
}

// Not on Apple's framework, whose manager has the person's own stopwatch.
func testTwoModels() {
    let manager = MTStopwatchManager(), stopwatch = MTStopwatch(id: "X"), displays = [Display(), Display()]
    let models = displays.map {
        MTStopwatchViewModel(stopwatch: stopwatch.mutableCopy() as! MTStopwatch, manager: manager, delegate: $0, dateProvider: nil, registerForNotifications: true, broadcastUpdates: true)
    }
    models[0].startLapTimer()
    check(models[1].stopwatch.state == .running && displays[1].calls == ["start"] && displays[0].calls == [], "started")
    models[1].updateWithDisplayLink()
    wait(0.3)
    check(displays[1].updates > 2 && displays[1].isRunning && displays[1].total > 0.1, "shown over and over")
    models[0].lapLapTimer()
    models[0].addLap(2)
    models[0].pauseLapTimer()
    check(displays[1].calls == ["start", "lap", "add 2.0", "pause", "stand"] && models[1].stopwatch.laps.count == 2, "followed")
    let updates = displays[1].updates
    wait(0.1)
    check(displays[1].updates == updates, "not shown anymore")
    models[1].resetLapTimer()
    check(models[0].stopwatch.state == .stopped && displays[0].calls == ["clear", "reset"], "both ways")
}

testTime()
if ProcessInfo.processInfo.environment["ONLY_VALUES"] == nil {
    testCourse()
    testTwoModels()
}
print("MobileTimerSupport tests passed")
