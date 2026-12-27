import UIKitPrivate
import Foundation

@objc @implementation
extension UIPageControlProgress {
    @nonobjc final let progressRecord = PageProgressRecord()

    /// Makes a progress at 0, not yet shown.
    @objc public override init() {
        super.init()
    }

    /// The object told about the progress, which is not retained.
    @objc weak var delegate: (any UIPageControlProgressDelegate)?

    /// The progress of the current page, kept within 0 and 1.
    @objc var currentProgress: Float {
        get { progressRecord.progress }
        set {
            progressRecord.progress = PageProgressClock.clamped(newValue)
            progressRecord.pageControl?.setNeedsDisplay()
        }
    }

    /// Whether the progress is shown.
    /// QUIRK: it turns true when the progress is first given to a page control, whatever its number of
    /// pages, and stays true when the page control lets it go; observed on Mac Catalyst 27.0, pinned
    /// by runPageControlProgressTests.
    @objc(isProgressVisible) final func progressVisibleGetter() -> Bool { progressRecord.visible }
    @objc(progressVisible) var isProgressVisible: Bool { progressRecord.visible }
}

extension UIPageControlProgress {
    /// Ties the progress to the page control that shows it, or unties it.
    @nonobjc func attach(to pageControl: UIPageControl?) {
        progressRecord.pageControl = pageControl
        if pageControl != nil && !progressRecord.visible {
            progressRecord.visible = true
            delegate?.pageControlProgressVisibilityDidChange?(self)
        }
        attachmentDidChange()
    }

    /// Starts the progress of a page that became current, at what the delegate gives, or 0.
    /// QUIRK: the delegate is asked each time the page control's page changes, and not when it is set
    /// to the page it already shows; observed on Mac Catalyst 27.0, pinned by runPageControlProgressTests.
    @nonobjc func pageDidChange(to page: Int) {
        currentProgress = delegate?.pageControlProgress?(self, initialProgressForPage: page) ?? 0
        // The new page may be one with a time where the last had none, or the other way round.
        (self as? UIPageControlTimerProgress)?.updateTimer()
    }

    /// Called when the progress's page control, or that control's window, changes.
    @nonobjc func attachmentDidChange() {
        (self as? UIPageControlTimerProgress)?.updateTimer()
    }
}

@objc @implementation
extension UIPageControlTimerProgress {
    @nonobjc final let timerRecord = PageTimerRecord()

    /// Makes a timer progress with no time per page, which does not run until it is given one.
    /// QUIRK: the preferred duration is then 0, which cannot be set; observed on Mac Catalyst 27.0, pinned by
    /// runMadeConfigurationTests.
    @objc override init() {
        super.init()
        timerRecord.clock = PageProgressClock(preferredDuration: 0)
    }

    /// Makes a timer progress with a time per page.
    /// QUIRK: a time that is not above zero raises NSInternalInconsistencyException; observed on Mac
    /// Catalyst 27.0 by catching the exception.
    @objc(initWithPreferredDuration:) init(preferredDuration: TimeInterval) {
        UIPageControlTimerProgress.checkDuration(preferredDuration, name: "preferredDuration")
        super.init()
        timerRecord.clock = PageProgressClock(preferredDuration: preferredDuration)
    }

    /// Whether the timer starts over at the first page after the last.
    @objc var resetsToInitialPageAfterEnd: Bool {
        get { timerRecord.wraps }
        set { timerRecord.wraps = newValue }
    }

    /// Whether the timer is moving the progress.
    @objc(isRunning) final func runningGetter() -> Bool { timerRecord.timer != nil }
    @objc(running) var isRunning: Bool { timerRecord.timer != nil }

    /// Starts the timer, which runs while the page control is in a window.
    @objc func resumeTimer() {
        timerRecord.resumed = true
        updateTimer()
    }

    /// Stops the timer, keeping the progress.
    @objc func pauseTimer() {
        timerRecord.resumed = false
        updateTimer()
    }

    /// The time each page takes unless it has its own; raises unless it is above zero.
    @objc var preferredDuration: TimeInterval {
        get { timerRecord.clock.preferredDuration }
        set {
            UIPageControlTimerProgress.checkDuration(newValue, name: "preferredDuration")
            timerRecord.clock.preferredDuration = newValue
            updateTimer()
        }
    }

    /// Gives one page its own time; a time not above zero gives the page back the preferred duration.
    @objc(setDuration:forPage:) func setDuration(_ duration: TimeInterval, forPage page: Int) {
        timerRecord.clock.setDuration(duration, forPage: page)
        updateTimer()
    }

    /// The time a page takes.
    @objc(durationForPage:) func duration(forPage page: Int) -> TimeInterval {
        timerRecord.clock.duration(forPage: page)
    }
}

extension UIPageControlTimerProgress {
    /// The time between two steps of the timer.
    @nonobjc static let step: TimeInterval = 1.0 / 30

    /// Raises for a duration that is not above zero.
    @nonobjc static func checkDuration(_ duration: TimeInterval, name: String) {
        guard !PageProgressClock.isValidDuration(duration) else { return }
        NSException(name: .internalInconsistencyException,
                    reason: "\(name) (\(String(format: "%f", duration))) must be greater than zero.", userInfo: nil).raise()
    }

    /// Runs the timer when it is resumed and its page control is in a window, and stops it otherwise.
    @nonobjc func updateTimer() {
        let page = progressRecord.pageControl?.currentPage ?? 0
        let shouldRun = timerRecord.resumed && progressRecord.pageControl?.window != nil && timerRecord.clock.duration(forPage: page) > 0
        if shouldRun, timerRecord.timer == nil {
            let timer = Timer(timeInterval: Self.step, repeats: true) { [weak self] _ in
                MainActor.assumeIsolated { self?.tick() }
            }
            RunLoop.main.add(timer, forMode: .common)
            timerRecord.timer = timer
        } else if !shouldRun, let timer = timerRecord.timer {
            timer.invalidate()
            timerRecord.timer = nil
        }
    }

    /// Moves the progress one step, and the page control to the next page when the page is done.
    @nonobjc func tick() {
        guard let pageControl = progressRecord.pageControl else { return updateTimer() }
        let page = pageControl.currentPage
        currentProgress = timerRecord.clock.advanced(currentProgress, by: Self.step, onPage: page)
        delegate?.pageControlTimerProgressDidChange?(self)
        guard currentProgress >= 1 else { return }
        guard let next = PageProgressClock.page(after: page, of: pageControl.numberOfPages, wraps: timerRecord.wraps),
              delegate?.pageControlTimerProgress?(self, shouldAdvanceToPage: next) ?? true else {
            pauseTimer()
            return
        }
        pageControl.currentPage = next
        pageControl.sendActions(for: .valueChanged)
    }
}

/// A page control progress's values, in an object of their own.
final class PageProgressRecord {
    var progress: Float = 0
    var visible = false
    weak var pageControl: UIPageControl?
}

/// A timer progress's values, in an object of their own.
final class PageTimerRecord {
    var clock = PageProgressClock(preferredDuration: 1)
    var wraps = false
    var resumed = false
    var timer: Timer?
}
