import Foundation
import UIKit

// The large content viewer, as documented: a finger held on an item shows it large, at the accessibility text sizes.

private final class LargeContentLog: NSObject, UILargeContentViewerInteractionDelegate {
    var ended: [String] = []
    func largeContentViewerInteraction(_ interaction: UILargeContentViewerInteraction, didEndOn item: (any UILargeContentViewerItem)?, at point: CGPoint) {
        ended.append("\(item?.largeContentTitle ?? "none") \(Int(point.x))")
    }
}

@MainActor private func texts(_ view: UIView) -> [String] { ((view as? UILabel)?.text.map { [$0] } ?? []) + view.subviews.flatMap { texts($0) } }

@MainActor func runLargeContentTests() {
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 320, height: 480))
    window.windowLevel = .alert
    let controller = UIViewController()
    window.rootViewController = controller
    window.makeKeyAndVisible()
    defer { window.isHidden = true }
    let bar = UIView(frame: CGRect(x: 0, y: 0, width: 200, height: 50)), log = LargeContentLog()
    for (index, name) in ["First", "Second"].enumerated() {
        let item = UIView(frame: CGRect(x: index * 100, y: 0, width: 100, height: 50))
        item.showsLargeContentViewer = true
        item.largeContentTitle = name
        bar.addSubview(item)
    }
    bar.addInteraction(UILargeContentViewerInteraction(delegate: log))
    controller.view.addSubview(bar)
    window.layoutIfNeeded()

    let plain = Finger(window, 50, 25, at: 95_000)
    UIApplication.shared._compatAdvanceTime(to: 95_002)
    check(texts(window).isEmpty, "at an ordinary text size nothing is shown")
    plain.up(at: 95_002.1)
    check(log.ended.isEmpty, "and the delegate hears nothing")

    controller.traitOverrides.preferredContentSizeCategory = .accessibilityLarge
    window.layoutIfNeeded()
    let finger = Finger(window, 50, 25, at: 95_010)
    UIApplication.shared._compatAdvanceTime(to: 95_012)
    check(texts(window) == ["First"], "a finger held on an item shows it: \(texts(window))")
    finger.move(150, 25, at: 95_012.1)
    check(texts(window) == ["Second"], "and the next one it goes to: \(texts(window))")
    finger.move(150, 300, at: 95_012.2)
    check(texts(window).isEmpty, "and none beside them")
    finger.move(140, 25, at: 95_012.3)
    finger.up(at: 95_012.4)
    check(texts(window).isEmpty && log.ended == ["Second 140"], "lifting it ends on the item: \(log.ended)")
}
