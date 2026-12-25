import Foundation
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

/// The C library's fork, which Swift marks unavailable.
@_silgen_name("fork") private func forkProcess() -> pid_t

/// Whether the block stops the program: it runs in a child process, which must die of a signal.
private func stopsTheProgram(_ body: () -> Void) -> Bool {
    fflush(stdout)
    let child = forkProcess()
    if child == 0 {
        // The child's output would repeat the parent's; it says nothing.
        let null = open("/dev/null", O_WRONLY)
        dup2(null, 1)
        dup2(null, 2)
        body()
        _exit(0)
    }
    var status: Int32 = 0
    waitpid(child, &status, 0)
    // A signal number in the low seven bits means the child was killed by it.
    return status & 0x7f != 0 && status & 0x7f != 0x7f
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
    // The collection layouts' parts and the diffable snapshot are CollectionViewCore's, the same way.
    let collection: [AnyClass] = [NSCollectionLayoutAnchor.self, NSCollectionLayoutBoundarySupplementaryItem.self, NSCollectionLayoutDecorationItem.self,
                                  NSCollectionLayoutDimension.self, NSCollectionLayoutEdgeSpacing.self, NSCollectionLayoutGroup.self,
                                  NSCollectionLayoutGroupCustomItem.self, NSCollectionLayoutItem.self, NSCollectionLayoutSection.self,
                                  NSCollectionLayoutSize.self, NSCollectionLayoutSpacing.self, NSCollectionLayoutSupplementaryItem.self,
                                  NSDiffableDataSourceSnapshotReference.self]
    for type in collection {
        let found = home(of: type)
        check(found.framework == "CollectionViewCore" && found.folder == uikit.folder,
              "\(type) is the CollectionViewCore's that was built with this UIKit, not \(found.framework)'s in \(found.folder)")
    }
    // The constraint and the anchors are CoreAutoLayout's. NSLayoutAnchor itself is reached as the anchors'
    // superclass: Swift finds a generic Objective-C class by its name, which in this process may be the system's.
    let constraints: [AnyClass] = [NSLayoutConstraint.self, NSLayoutXAxisAnchor.self, NSLayoutYAxisAnchor.self, NSLayoutDimension.self,
                                   class_getSuperclass(NSLayoutDimension.self)].compactMap { $0 }
    for type in constraints {
        let found = home(of: type)
        check(found.framework == "CoreAutoLayout" && found.folder == uikit.folder,
              "\(type) is the CoreAutoLayout's that was built with this UIKit, not \(found.framework)'s in \(found.folder)")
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

    // QUIRK: no content that could be written makes an adaptive image glyph, and the Swift conversions of
    // content that makes none stop the program; observed on Mac Catalyst 27.0, where the system's stop with a failed
    // assertion.
    let content = Data("junk".utf8)
    var text = AttributedString("\u{FFFC}")
    text.uiKit.adaptiveImageGlyph = AttributedString.AdaptiveImageGlyph(imageContent: content)
    check(stopsTheProgram { _ = NSAdaptiveImageGlyph(AttributedString.AdaptiveImageGlyph(imageContent: content)) }, "a glyph of content that makes none stops the program")
    check(stopsTheProgram { _ = try? NSAttributedString(text, including: \.uiKit) }, "converting text whose glyph content makes none stops the program")
    check(!stopsTheProgram { _ = try? NSAttributedString(AttributedString("plain"), including: \.uiKit) }, "converting text without a glyph does not")
}
