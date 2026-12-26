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
                              NSStringDrawingContext.self, NSAdaptiveImageGlyph.self,
                              NSTextList.self, NSTextBlock.self, NSTextTable.self, NSTextTableBlock.self,
                              NSTextAttachment.self, NSTextAttachmentViewProvider.self]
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
    runSharedTextValueTests()
}

/// Text lists, blocks, tables and attachments, whose classes are UIFoundation's: an archive names a class, and reading
/// it back finds the class by that name in the process. The two kits had a class of each name once, and a program with both
/// loaded read back objects of the other's, which are not the class it asked for.
private func runSharedTextValueTests() {
    func readBack<T: NSObject & NSSecureCoding>(_ object: T) -> T? {
        guard let data = try? NSKeyedArchiver.archivedData(withRootObject: object, requiringSecureCoding: true) else { return nil }
        return try? NSKeyedUnarchiver.unarchivedObject(ofClass: T.self, from: data)
    }
    let list = NSTextList(markerFormat: .decimal, options: 0)
    check(NSClassFromString("NSTextList") === NSTextList.self, "the class found by a list's name is its class")
    check(readBack(list)?.markerFormat == .decimal, "a list reads back from an archive")
    let block = NSTextBlock()
    block.backgroundColor = UIColor.red
    block.setBorderColor(UIColor.blue)
    block.setWidth(2, type: .absolute, for: .border)
    let readBlock = readBack(block)
    check(readBlock?.backgroundColor == UIColor.red && readBlock != nil, "a block reads back with its color")
    let table = NSTextTable()
    table.numberOfColumns = 2
    check(readBack(NSTextTableBlock(table: table, startingRow: 0, rowSpan: 1, startingColumn: 1, columnSpan: 1))?.table.numberOfColumns == 2, "a cell reads back with its table")

    let format = UIGraphicsImageRendererFormat()
    format.scale = 1
    guard let png = UIGraphicsImageRenderer(size: CGSize(width: 4, height: 3), format: format).image(actions: { $0.fill(CGRect(x: 0, y: 0, width: 4, height: 3)) }).pngData(),
          let picture = UIImage(data: png) else { check(false, "a picture for the attachments"); return }
    let pictured = NSTextAttachment()
    pictured.image = picture
    check(readBack(pictured)?.image?.size == CGSize(width: 4, height: 3), "an attachment reads back with its picture")
    // A paragraph style holds lists and blocks, and text holds attachments.
    let style = NSMutableParagraphStyle()
    style.textLists = [list]
    check(readBack(style)?.textLists.first?.markerFormat == .decimal, "a paragraph style reads back with its lists")

    // QUIRK: an attachment takes its picture's size, the size of the picture its data is, or 32 points square with
    // neither; observed on Mac Catalyst 27.0 through the public methods called here.
    let storage = NSTextContentStorage(), location = storage.documentRange.location
    let line = CGRect(x: 0, y: 0, width: 100, height: 20)
    func rooms(_ attachment: NSTextAttachment) -> [CGSize] {
        [attachment.attachmentBounds(for: nil, proposedLineFragment: line, glyphPosition: .zero, characterIndex: 0).size,
         attachment.attachmentBounds(forAttributes: [:], location: location, textContainer: nil, proposedLineFragment: line, position: .zero).size]
    }
    check(rooms(pictured) == [CGSize(width: 4, height: 3), CGSize(width: 4, height: 3)], "a picture takes its size: \(rooms(pictured))")
    let ofData = NSTextAttachment(data: png, ofType: "public.png")
    check(rooms(ofData) == [CGSize(width: 4, height: 3), CGSize(width: 4, height: 3)] && ofData.image == nil, "and so does a picture's data: \(rooms(ofData))")
    check(ofData.image(forBounds: line, textContainer: nil, characterIndex: 0)?.size == CGSize(width: 4, height: 3), "whose picture is drawn")
    check(pictured.image(forBounds: line, textContainer: nil, characterIndex: 0) === picture, "a picture set is what is drawn")
    check(rooms(NSTextAttachment(data: png, ofType: nil)) == [CGSize(width: 32, height: 32), CGSize(width: 32, height: 32)], "data without a type takes 32 points square")
    check(rooms(NSTextAttachment()) == [CGSize(width: 32, height: 32), CGSize(width: 32, height: 32)], "QUIRK: nothing at all: \(rooms(NSTextAttachment()))")

    // QUIRK: a provider is made only for a container in a TextKit 2 layout manager, and asking it for its view loads
    // the view; observed on Mac Catalyst 27.0 through the public methods called here.
    NSTextAttachment.registerViewProviderClass(SharedViewProvider.self, forFileType: "com.example.shared-view")
    let attachment = NSTextAttachment(data: Data([1]), ofType: "com.example.shared-view")
    let layoutManager = NSTextLayoutManager(), container = NSTextContainer(size: CGSize(width: 100, height: 100))
    check(attachment.viewProvider(forParentView: nil, location: location, textContainer: container) == nil, "no provider for a container of no layout manager")
    layoutManager.textContainer = container
    guard let provider = attachment.viewProvider(forParentView: nil, location: location, textContainer: container) else { check(false, "a provider of the registered class"); return }
    check(provider is SharedViewProvider && provider.textAttachment === attachment && provider.textLayoutManager === layoutManager, "the provider is of the registered class")
    check(provider.view?.frame.size == CGSize(width: 11, height: 12), "asking for the view loads it")
    // QUIRK: the bounds a provider gives are the intrinsic size of its view, loaded for it, and nothing without a view;
    // the view's frame and the attachment's bounds do not count, tracked or not. Observed on Mac Catalyst 27.0.
    attachment.bounds = CGRect(x: 1, y: 2, width: 3, height: 4)
    for (type, expected) in [(NSTextAttachmentViewProvider.self, .zero), (SharedViewProvider.self, CGRect(x: 0, y: 0, width: -1, height: -1)),
                             (SizedViewProvider.self, CGRect(x: 0, y: 0, width: 21, height: 22))] as [(NSTextAttachmentViewProvider.Type, CGRect)] {
        NSTextAttachment.registerViewProviderClass(type, forFileType: "com.example.shared-view")
        for tracks in [false, true] {
            guard let provider = attachment.viewProvider(forParentView: nil, location: location, textContainer: container) else { check(false, "a provider of \(type)"); continue }
            provider.tracksTextAttachmentViewBounds = tracks
            let bounds = provider.attachmentBounds(forAttributes: [:], location: location, textContainer: container, proposedLineFragment: line, position: .zero)
            check(bounds == expected, "the bounds of \(type), \(tracks ? "tracked" : "not tracked"), are \(expected): \(bounds)")
        }
    }
    attachment.allowsTextAttachmentView = false
    check(attachment.viewProvider(forParentView: nil, location: location, textContainer: container) == nil, "no provider for an attachment that allows no view")
}

/// A provider of a view 11 points by 12.
private final class SharedViewProvider: NSTextAttachmentViewProvider {
    override func loadView() { view = UIView(frame: CGRect(x: 0, y: 0, width: 11, height: 12)) }
}

/// A provider of a view 11 points by 12 that asks for 21 by 22.
private final class SizedViewProvider: NSTextAttachmentViewProvider {
    private final class Sized: UIView {
        override var intrinsicContentSize: CGSize { CGSize(width: 21, height: 22) }
    }
    override func loadView() { view = Sized(frame: CGRect(x: 0, y: 0, width: 11, height: 12)) }
}
