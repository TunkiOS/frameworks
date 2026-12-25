import UIKit
import ObjectiveC

// The classes UIKit shares with AppKit are not UIKit's own: they are UIFoundation's, the framework under both,
// which UIKit re-exports, as on the system (Mac Catalyst 27.0, recorded by
// Frameworks/UIFoundation/Tests/Integration/SystemSharedClassImages.m).

/// The folder a class's framework is in, and the framework's name.
private func home(of type: AnyClass) -> (folder: String, framework: String) {
    let image = URL(fileURLWithPath: class_getImageName(type).map { String(cString: $0) } ?? "")
    var bundle = image.deletingLastPathComponent()
    while bundle.pathExtension != "framework" && bundle.pathComponents.count > 1 { bundle.deleteLastPathComponent() }
    return (bundle.deletingLastPathComponent().path, bundle.deletingPathExtension().lastPathComponent)
}

func runSharedClassTests() {
    let uikit = home(of: UIView.self)
    let shared: [AnyClass] = [NSParagraphStyle.self, NSMutableParagraphStyle.self, NSTextTab.self, NSShadow.self,
                              NSStringDrawingContext.self, NSAdaptiveImageGlyph.self]
    for type in shared {
        let found = home(of: type)
        check(found.framework == "UIFoundation" && found.folder == uikit.folder,
              "\(type) is the UIFoundation's that was built with this UIKit, not \(found.framework)'s in \(found.folder)")
    }
    // The shared classes take what is UIKit's from the process they are in.
    check(NSShadow().shadowColor is UIColor, "a shadow's default color is a UIColor in a UIKit process")
    check(NSParagraphStyle.default.tabStops.count == 12 && NSParagraphStyle.default.tabStops.first is NSTextTab, "the default style's tab stops are UIKit's NSTextTab")
    // QUIRK: a context that nothing was measured with has no scale; measuring records 1 and the bounds. Observed
    // on Mac Catalyst 27.0 by Scripts/test-uifoundation.sh, which runs the same checks against the system.
    let context = NSStringDrawingContext()
    check(context.actualScaleFactor == 0 && context.totalBounds == .zero, "a new drawing context has recorded nothing")
    let size = NSAttributedString(string: "shared").boundingRect(with: CGSize(width: 200, height: 200), options: [.usesLineFragmentOrigin], context: context).size
    check(context.actualScaleFactor == 1 && context.totalBounds.size == size && size.width > 0, "measuring records its scale and bounds in the context")
}
