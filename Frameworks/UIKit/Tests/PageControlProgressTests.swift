import Foundation
import UIKit

// Page control progress. The values were observed on the system's UIKit on Mac Catalyst 27.0; the
// timer needs a window, which a program without an application cannot make there, so it is not run.

final class ProgressWatcher: NSObject, UIPageControlTimerProgressDelegate {
    var visibilityChanges = 0
    var askedPages: [Int] = []
    func pageControlProgress(_ progress: UIPageControlProgress, initialProgressForPage page: Int) -> Float {
        askedPages.append(page)
        return 0.25
    }
    func pageControlProgressVisibilityDidChange(_ progress: UIPageControlProgress) { visibilityChanges += 1 }
}

func runPageControlProgressTests() {
    let progress = UIPageControlProgress()
    check(progress.currentProgress == 0 && !progress.isProgressVisible && progress.delegate == nil, "a new progress")
    progress.currentProgress = 0.4
    check(progress.currentProgress == 0.4, "a progress within range")
    progress.currentProgress = 1.7
    check(progress.currentProgress == 1, "a progress above 1 is 1")
    progress.currentProgress = -1
    check(progress.currentProgress == 0, "a progress below 0 is 0")

    let watcher = ProgressWatcher()
    progress.delegate = watcher
    let pc = UIPageControl()
    pc.progress = progress
    check(pc.progress === progress && progress.isProgressVisible && watcher.visibilityChanges == 1,
          "a progress given to a page control is shown, with no pages too")
    pc.numberOfPages = 3
    progress.currentProgress = 0.6
    pc.currentPage = 1
    check(watcher.askedPages == [1] && progress.currentProgress == 0.25, "a new page starts at the delegate's progress")
    pc.currentPage = 1
    check(watcher.askedPages == [1], "the same page asks nothing")
    pc.progress = nil
    check(pc.progress == nil && progress.isProgressVisible && watcher.visibilityChanges == 1, "a progress let go stays shown")

    let timer = UIPageControlTimerProgress(preferredDuration: 3)
    check(timer.preferredDuration == 3 && timer.currentProgress == 0 && !timer.isRunning && !timer.isProgressVisible
          && !timer.resetsToInitialPageAfterEnd, "a new timer progress")
    check(timer.duration(forPage: 0) == 3 && timer.duration(forPage: -1) == 3, "every page takes the preferred time")
    timer.resumeTimer()
    check(!timer.isRunning, "a timer with no page control does not run")
    pc.progress = timer
    timer.resumeTimer()
    check(timer.isProgressVisible && !timer.isRunning, "nor one whose page control is in no window")
    timer.pauseTimer()
    timer.preferredDuration = 0.2
    check(timer.preferredDuration == 0.2 && timer.duration(forPage: 0) == 0.2, "a new preferred time")
}
