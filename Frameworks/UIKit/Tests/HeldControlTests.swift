import Foundation
import UIKit

// What a control does while a finger stays on it, as Apple documents it: a stepper goes on stepping, a page control follows the
// finger. No touch can be given to the system's controls from a program, so the times a stepper keeps are ours.

func runStepperRepeatTests() {
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 300, height: 100)), stepper = UIStepper(frame: CGRect(x: 20, y: 20, width: 94, height: 32))
    let hits = ControlHits()
    stepper.addTarget(hits, action: #selector(ControlHits.hit), for: .valueChanged)
    window.addSubview(stepper)
    window.makeKeyAndVisible()
    func hold(_ x: CGFloat, for seconds: TimeInterval, at time: TimeInterval, lifts: Bool = true) {
        let finger = Finger(window, x, 36, at: time)
        RunLoop.main.run(until: Date(timeIntervalSinceNow: seconds))
        if lifts { finger.up(at: time + seconds) } else { finger.cancel(at: time + seconds) }
    }

    hold(100, for: 0.2, at: 9600)
    check(stepper.value == 1 && hits.count == 1, "a short touch steps once: \(stepper.value)")
    hold(100, for: 1, at: 9602)
    let held = stepper.value
    check(held > 3 && hits.count == Int(held), "a held button steps on, telling of each step: \(held) \(hits.count)")
    RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.3))
    check(stepper.value == held, "until the finger lifts")
    hold(30, for: 1, at: 9604, lifts: false)
    let down = stepper.value
    RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.3))
    check(down < held - 2 && stepper.value == down, "down too, until the touch is taken away")

    stepper.value = 98
    hold(100, for: 1, at: 9606)
    check(stepper.value == 100, "no further than the maximum")
    (stepper.value, stepper.isContinuous, hits.count) = (0, false, 0)
    hold(100, for: 1, at: 9608)
    check(stepper.value > 2 && hits.count == 1, "one that is not continuous tells once, at the end")
    (stepper.value, stepper.autorepeat) = (0, false)
    hold(100, for: 1, at: 9610)
    check(stepper.value == 1, "one that does not repeat steps once")
    window.isHidden = true
}

func runPageControlDragTests() {
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 300, height: 100)), pages = UIPageControl(frame: CGRect(x: 50, y: 30, width: 200, height: 40))
    pages.numberOfPages = 5
    var heard: [String] = []
    pages.addAction(UIAction { _ in heard.append("\(pages.currentPage) \(pages.interactionState.rawValue)") }, for: .valueChanged)
    window.addSubview(pages)
    window.makeKeyAndVisible()
    // The dots are 18 points apart around the middle of the view, at 150.
    let finger = Finger(window, 114, 50, at: 9700)
    finger.move(118, 50, at: 9700.1)
    check(heard.isEmpty, "a finger that hardly moves changes nothing")
    finger.move(133, 50, at: 9700.2)
    finger.move(169, 50, at: 9700.3)
    finger.move(290, 50, at: 9700.4)
    finger.up(at: 9700.5)
    check(heard == ["1 2", "3 2", "4 2"] && UIPageControl.InteractionState.continuous.rawValue == 2, "the page follows the finger along the dots: \(heard)")
    (pages.currentPage, heard) = (1, [])
    pages.allowsContinuousInteraction = false
    let other = Finger(window, 100, 50, at: 9702)
    other.move(140, 50, at: 9702.1)
    other.move(200, 50, at: 9702.2)
    check(heard.isEmpty, "not where that is turned off")
    other.up(at: 9702.3)
    check(heard == ["2 1"], "where lifting the finger goes on a page: \(heard)")

    // The dots as they are drawn.
    func picture() -> Data? {
        UIGraphicsImageRenderer(bounds: pages.bounds).image { pages.layer.render(in: $0.cgContext) }.pngData()
    }
    (pages.currentPageIndicatorTintColor, pages.pageIndicatorTintColor) = (.red, .blue)
    let second = picture()
    pages.defersCurrentPageDisplay = true
    let tap = Finger(window, 240, 50, at: 9704)
    tap.up(at: 9704.05)
    check(pages.currentPage == 3 && picture() == second, "a page the user chose is not shown while that is deferred")
    pages.updateCurrentPageDisplay()
    let third = picture()
    check(third != second, "until it is asked for")
    pages.currentPage = 2
    check(picture() == second, "a page the program sets is shown at once")
    window.isHidden = true
}

/// A delegate that is told of suggestions.
private final class SuggestionListener: NSObject, UITextFieldDelegate, UITextViewDelegate {
    var heard: [String] = []
    @objc(textField:insertInputSuggestion:) func field(_ field: UITextField, insert suggestion: NSObject) { heard.append("field \(field.text ?? "") \(suggestion)") }
    @objc(textView:insertInputSuggestion:) func view(_ view: UITextView, insert suggestion: NSObject) { heard.append("view \(view.text ?? "") \(suggestion)") }
}

/// Apple documents that the delegate puts a suggestion's text in, and the text view or field does not.
func runInputSuggestionTests() {
    let listener = SuggestionListener(), field = UITextField(), view = UITextView(), insert = NSSelectorFromString("insertInputSuggestion:")
    (field.text, view.text) = ("a", "b")
    _ = field.perform(insert, with: "x" as NSString)
    (field.delegate, view.delegate) = (listener, listener)
    _ = field.perform(insert, with: "x" as NSString)
    _ = view.perform(insert, with: "y" as NSString)
    check(listener.heard == ["field a x", "view b y"] && field.text == "a" && view.text == "b", "the delegate hears of a suggestion: \(listener.heard)")
}

/// Apple documents that a section that pages by groups turns one at a time, that one that stops at a group's leading edge may pass
/// several, and that the collection view goes on scrolling the other way.
@MainActor func runSectionDragTests() {
    final class Choices: NSObject, UICollectionViewDelegate {
        var chosen: [IndexPath] = []
        func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) { chosen.append(indexPath) }
    }
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 400, height: 400))
    window.makeKeyAndVisible()
    var time = 9800.0
    for (behavior, lands) in [(UICollectionLayoutSectionOrthogonalScrollingBehavior.groupPaging, 100 ... 100), (.continuousGroupLeadingBoundary, 100 ... 600), (.paging, 400 ... 400)] as [(UICollectionLayoutSectionOrthogonalScrollingBehavior, ClosedRange<CGFloat>)] {
        let size = NSCollectionLayoutSize(widthDimension: .absolute(100), heightDimension: .absolute(80))
        let layout = UICollectionViewCompositionalLayout { _, _ in
            let section = NSCollectionLayoutSection(group: .horizontal(layoutSize: size, subitems: [NSCollectionLayoutItem(layoutSize: size)]))
            section.orthogonalScrollingBehavior = behavior
            return section
        }
        let source = PlaceItems(), choices = Choices(), view = itemsView(layout, source)
        source.sections = Array(repeating: Array(0..<12), count: 12)
        view.frame = window.bounds
        view.delegate = choices
        window.addSubview(view)
        view.layoutIfNeeded()
        let scroll = view.subviews.lazy.compactMap { $0 as? UIScrollView }.first!

        UIApplication.shared._compatAdvanceTime(to: time)
        let finger = Finger(window, 350, 40, at: time)
        for step in 1...6 { finger.move(350 - CGFloat(step) * 20, 40, at: time + Double(step) * 0.02) }
        check(scroll.contentOffset.x > 50 && view.contentOffset == .zero, "a drag across scrolls the section: \(scroll.contentOffset)")
        finger.up(at: time + 0.13)
        UIApplication.shared._compatAdvanceTime(to: time + 8)
        let offset = scroll.contentOffset.x
        check(lands.contains(offset) && offset.truncatingRemainder(dividingBy: 100) == 0, "and lets it stop at a group: \(offset)")
        view.layoutIfNeeded()
        let tap = Finger(window, 150, 40, at: time + 9)
        tap.up(at: time + 9.05)
        check(choices.chosen == [at(0, Int(offset / 100) + 1)], "a tap chooses the item that is there: \(choices.chosen)")

        let other = Finger(window, 200, 250, at: time + 12)
        for step in 1...6 { other.move(200, 250 - CGFloat(step) * 20, at: time + 12 + Double(step) * 0.02) }
        check(view.contentOffset.y > 50 && scroll.contentOffset.x == offset, "a drag up scrolls the view: \(view.contentOffset)")
        other.cancel(at: time + 12.2)
        UIApplication.shared._compatAdvanceTime(to: time + 20)
        view.removeFromSuperview()
        time += 30
    }
    window.isHidden = true
}

/// A layout that has a drag end at a multiple of 70 points.
private final class StoppingLayout: UICollectionViewFlowLayout {
    var asked: [CGPoint] = []
    override func targetContentOffset(forProposedContentOffset proposedContentOffset: CGPoint, withScrollingVelocity velocity: CGPoint) -> CGPoint {
        asked.append(velocity)
        return CGPoint(x: proposedContentOffset.x, y: (proposedContentOffset.y / 70).rounded(.up) * 70)
    }
}

/// Apple documents that a layout is asked where a drag that ends has the content stop.
@MainActor func runLayoutStopTests() {
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 300, height: 400)), layout = StoppingLayout(), source = PlaceItems(), view = itemsView(layout, source)
    source.sections = [Array(0..<400)]
    window.addSubview(view)
    window.makeKeyAndVisible()
    view.layoutIfNeeded()
    UIApplication.shared._compatAdvanceTime(to: 9900)
    let finger = Finger(window, 150, 300, at: 9900)
    for step in 1...6 { finger.move(150, 300 - CGFloat(step) * 20, at: 9900 + Double(step) * 0.02) }
    finger.up(at: 9900.13)
    UIApplication.shared._compatAdvanceTime(to: 9910)
    let offset = view.contentOffset.y
    check(offset > 100 && offset.truncatingRemainder(dividingBy: 70) == 0, "a drag ends where the layout says: \(offset)")
    check(layout.asked.count == 1 && layout.asked[0].y > 100, "told of the speed in points a second: \(layout.asked)")
    window.isHidden = true
}
