import CoreGraphics
import Foundation
import UIKit

// Scenes, activation configurations and renderers made with nothing. The expected values were recorded from the
// system's UIKit on Mac Catalyst 27.0 with the same calls.

@MainActor
func runNewSceneTests() {
    let scene = madeWithNothing(UIScene.self)
    check(scene.value(forKey: "session") == nil && scene.activationState == .unattached && scene.delegate == nil, "a new scene has no session")
    check(scene.description.hasPrefix("<UIScene: 0x") && scene.description.hasSuffix("; role: 0x0; persistentIdentifier: 0x0; activationState: UISceneActivationStateUnattached>"), "and says so: \(scene)")
    scene.title = "t"
    check(scene.title == "t", "a new scene takes a title")
    scene.title = nil
    check(scene.value(forKey: "title") == nil, "and loses it")
    if #available(iOS 15.0, *) {
        scene.subtitle = "s"
        check(scene.subtitle == "s", "a new scene takes a subtitle")
    }
    let conditions = UISceneActivationConditions()
    scene.activationConditions = conditions
    check(scene.activationConditions === conditions, "a new scene takes conditions")
    scene.userActivity = NSUserActivity(activityType: "a.b")
    check(scene.userActivity != nil, "a new scene takes an activity")

    let windowScene = madeWithNothing(UIWindowScene.self)
    check(windowScene.interfaceOrientation == .unknown && windowScene.value(forKey: "statusBarManager") == nil && windowScene.keyWindow == nil,
          "a new window scene has no orientation, status bar or key window")
    let window = UIWindow(windowScene: windowScene)
    check(window.frame == .zero && window.windowScene === windowScene, "a window made for a new scene has no size")
    let framed = UIWindow(frame: CGRect(x: 0, y: 0, width: 10, height: 10))
    framed.windowScene = windowScene
    check(framed.windowScene === windowScene, "a window moves to a new scene")

    // The initializer that takes a session goes on working (SceneTests has the scenes UIKit connects).
    let configuration = madeWithNothing(UIWindowScene.ActivationConfiguration.self)
    check(configuration.value(forKey: "userActivity") == nil && configuration.options == nil && configuration.preview == nil,
          "a new activation configuration has nothing")
    let full = UIWindowScene.ActivationConfiguration(userActivity: NSUserActivity(activityType: "a.b"))
    let options = UIWindowScene.ActivationRequestOptions()
    options.preferredPresentationStyle = .prominent
    full.options = options
    let copy = full.copy() as? UIWindowScene.ActivationConfiguration
    check(copy !== full && copy?.userActivity === full.userActivity, "a configuration copies with its activity")
    check(copy?.options !== options && copy?.options?.preferredPresentationStyle == .prominent, "and with a copy of its options")

    let asked = UIScene.ActivationRequestOptions()
    asked.requestingScene = scene
    let askedCopy = asked.copy() as? UIScene.ActivationRequestOptions
    check(askedCopy !== asked && askedCopy?.requestingScene === scene, "request options copy")

    conditions.canActivateForTargetContentIdentifierPredicate = NSPredicate(format: "self == 'a'")
    let conditionsCopy = conditions.copy() as? UISceneActivationConditions
    check(conditionsCopy !== conditions && conditionsCopy?.isEqual(conditions) == true && conditionsCopy?.hash == conditions.hash, "conditions copy to equal ones")
    conditions.prefersToActivateForTargetContentIdentifierPredicate = NSPredicate(format: "self == 'b'")
    check(conditionsCopy?.isEqual(conditions) == false, "and a copy keeps its own predicates")

    // Only the application UIKit makes is one.
    check(raisesInChild { _ = madeWithNothing(UIApplication.self) }, "a second application is refused")
}

/// A renderer of a program's own that sets itself up in its designated initializer.
private final class CountedRenderer: UIGraphicsImageRenderer {
    static nonisolated(unsafe) var made = 0
    override init(bounds: CGRect, format: UIGraphicsRendererFormat) {
        CountedRenderer.made += 1
        super.init(bounds: bounds, format: format)
    }
}

func runNewRendererTests() {
    let image = madeWithNothing(UIGraphicsImageRenderer.self)
    check(type(of: image.format) == UIGraphicsImageRendererFormat.self && image.format.bounds == .zero, "a new image renderer has a format and no size")
    var drawn = false
    let empty = image.image { _ in drawn = true }
    check(!drawn && empty.size == .zero, "it draws nothing, and makes an empty image")
    check(image.pngData { _ in }.isEmpty, "and empty data")

    let pdf = madeWithNothing(UIGraphicsPDFRenderer.self)
    check(type(of: pdf.format) == UIGraphicsPDFRendererFormat.self && pdf.format.bounds == .zero, "a new PDF renderer has a format and no size")
    var page = CGRect.null
    let data = pdf.pdfData { context in
        context.beginPage()
        page = context.pdfContextBounds
    }
    check(page.size == CGSize(width: 612, height: 792) && data.starts(with: Data("%PDF".utf8)), "its pages are US Letter: \(page)")

    let base = madeWithNothing(UIGraphicsRenderer.self)
    check(type(of: base.format) == UIGraphicsRendererFormat.self, "a new renderer has a plain format")
    check((try? base.runDrawingActions({ _ in }, completionActions: nil)) == nil, "and nothing to draw in")

    let before = CountedRenderer.made
    let own = CountedRenderer(bounds: CGRect(x: 0, y: 0, width: 2, height: 2), format: UIGraphicsImageRendererFormat())
    check(CountedRenderer.made == before + 1 && own.image { _ in }.size == CGSize(width: 2, height: 2), "a program's renderer is set up once")
}
