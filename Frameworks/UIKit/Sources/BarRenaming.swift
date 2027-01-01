import Foundation
import CoreGraphics
import UIKitPrivate

// What a navigation bar's title does for the document it stands for: the menu of the document, and renaming it in a text
// field where the title is.

extension UINavigationItem {
    /// Whether the title opens a menu: one the program makes, or the document's.
    @nonobjc var opensTitleMenu: Bool { titleMenuProvider != nil || documentProperties != nil }

    /// The elements of the title's menu: the document's own, or what the program makes of them.
    ///
    /// QUIRK: the program is given a header, the commands for the document (Duplicate, Move, Rename…, Export As…) and a
    /// place for printing; observed on Mac Catalyst 27.0, pinned by runRenamingTests. There every command is given, and here
    /// only those that something answers to.
    @nonobjc func titleMenuElements(for responder: UIResponder) -> [UIMenuElement] {
        func commands(_ list: [(title: String, action: String)]) -> [UIMenuElement] {
            list.compactMap { entry in
                let action = Selector((entry.action))
                guard responder.target(forAction: action, withSender: nil) != nil else { return nil }
                return UICommand(_compatTitle: entry.title, image: nil, action: action, propertyList: nil, alternates: [])
            }
        }
        func group(_ identifier: UIMenu.Identifier, _ children: [UIMenuElement]) -> [UIMenuElement] {
            children.isEmpty ? [] : [UIMenu(_compatTitle: "", image: nil, identifier: identifier, options: .displayInline, children: children)]
        }
        let suggested = documentHeader
            + group(.document, commands([("Duplicate", "duplicate:"), ("Move", "move:"), ("Rename…", "rename:"), ("Export As…", "export:")]))
            + group(.print, commands([("Print…", "printContent:")]))
        guard let titleMenuProvider else { return documentProperties == nil ? [] : suggested }
        return titleMenuProvider(suggested)?.children ?? []
    }

    /// The document's name, over its commands.
    @nonobjc private var documentHeader: [UIMenuElement] {
        guard let name = documentProperties?.documentName ?? (documentProperties == nil ? nil : title) else { return [] }
        let header = menuAction(name) { _ in }
        header.image = UIImage(systemName: "doc")
        header.attributes = .disabled
        return [header]
    }

    /// Whether the user may rename what the item stands for.
    @nonobjc var canBeRenamed: Bool {
        if let swift = swiftRenameDelegate { return swift.navigationItemShouldBeginRenaming(self) }
        return __renameDelegate.map { $0.navigationItemShouldBeginRenaming?(self) ?? true } ?? false
    }

    /// The delegate as the protocol a Swift program implements, which Objective-C does not know.
    @nonobjc private var swiftRenameDelegate: (any UINavigationItemRenameDelegate)? { value(forKey: "renameDelegate") as? any UINavigationItemRenameDelegate }

    /// The text to start the renaming from, and what is selected of it.
    @nonobjc fileprivate func startOfRenaming(_ title: String) -> (String, NSRange) {
        var range = NSRange(location: 0, length: (title as NSString).length)
        if let swift = swiftRenameDelegate {
            let (text, selected) = swift.navigationItem(self, willBeginRenamingWith: title, selectedRange: title.startIndex..<title.endIndex)
            return (text, NSRange(selected, in: text))
        }
        return (__renameDelegate?.navigationItem?(self, willBeginRenamingWithSuggestedTitle: title, selectedRange: &range) ?? title, range)
    }

    /// Whether the renaming may end with a name.
    @nonobjc fileprivate func mayEndRenaming(_ name: String) -> Bool {
        if let swift = swiftRenameDelegate { return swift.navigationItem(self, shouldEndRenamingWith: name) }
        return __renameDelegate?.navigationItem?(self, shouldEndRenamingWithTitle: name) ?? true
    }

    /// Takes the new name, and tells the delegate.
    @nonobjc fileprivate func renamed(_ name: String) {
        title = name
        if let swift = swiftRenameDelegate { return swift.navigationItem(self, didEndRenamingWith: name) }
        __renameDelegate?.navigationItem(self, didEndRenamingWithTitle: name)
    }
}

extension UIDocumentProperties {
    /// The name in the metadata, or of the file it is of, which is known without loading the metadata.
    @nonobjc fileprivate var documentName: String? {
        if let file = _compatPendingURL() { return file.lastPathComponent }
        guard let data = value(forKey: "metadata") as? NSObject else { return nil }
        return data.value(forKey: "title") as? String ?? (data.value(forKey: "originalURL") as? URL)?.lastPathComponent
    }
}

#if SWIFT_PACKAGE
/// The overlay's protocol, which the package's target leaves out.
@MainActor protocol UINavigationItemRenameDelegate: AnyObject {
    func navigationItem(_: UINavigationItem, didEndRenamingWith title: String)
    func navigationItemShouldBeginRenaming(_: UINavigationItem) -> Bool
    func navigationItem(_: UINavigationItem, willBeginRenamingWith suggestedTitle: String, selectedRange: Range<String.Index>) -> (String, Range<String.Index>)
    func navigationItem(_: UINavigationItem, shouldEndRenamingWith title: String) -> Bool
}
#endif

/// A text field in the place of a navigation bar's title, and the renaming it is for.
///
/// QUIRK: the delegate is asked whether renaming may begin when the command is looked for, not as it begins; an empty name
/// counts as the old one; and a bar that goes on to another item ends the renaming, or gives it up when the delegate does not
/// let it end. Observed on Mac Catalyst 27.0, pinned by runRenamingTests.
final class TitleRenaming: NSObject, UITextFieldDelegate {
    let item: UINavigationItem
    let field = UITextField(frame: .zero)
    private weak var bar: UINavigationBar?
    private let old: String
    private var isDone = false

    /// The field's size, and where its text starts in it, as on Mac Catalyst 27.0.
    static let size = CGSize(width: 280, height: 34), textInset: CGFloat = 7

    init(_ item: UINavigationItem, in bar: UINavigationBar) {
        (self.item, self.bar, old) = (item, bar, item.title ?? "")
        let (text, range) = item.startOfRenaming(old)
        selection = range
        super.init()
        field.borderStyle = .roundedRect
        field.returnKeyType = .done
        field.clearButtonMode = .always
        field.autocorrectionType = .no
        field.text = text
        field.delegate = self
    }

    /// The characters to select once the field is being edited.
    private var selection: NSRange

    /// Starts editing, in a bar that has placed the field.
    func begin() {
        guard field.becomeFirstResponder(), let start = field.position(from: field.beginningOfDocument, offset: selection.location),
              let end = field.position(from: start, offset: selection.length) else { return }
        field.selectedTextRange = field.textRange(from: start, to: end)
    }

    /// Where the field goes for a title in the bar: its text starts where the title does.
    static func frame(title: CGRect, in room: CGRect) -> CGRect {
        let width = min(size.width, room.width), x = min(max(room.minX, title.minX - textInset), room.maxX - width)
        return CGRect(x: x, y: title.midY - size.height / 2, width: width, height: size.height)
    }

    /// The name in the field, or the old one when there is none.
    private var name: String { field.text.flatMap { $0.isEmpty ? nil : $0 } ?? old }

    private var mayEnd: Bool { item.mayEndRenaming(name) }

    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return false
    }

    func textFieldShouldEndEditing(_ textField: UITextField) -> Bool { isDone || mayEnd }

    func textFieldDidEndEditing(_ textField: UITextField) { finish(renames: true) }

    /// Ends because the bar shows another item.
    func leave() {
        guard !isDone else { return }
        finish(renames: mayEnd)
    }

    private func finish(renames: Bool) {
        guard !isDone else { return }
        isDone = true
        let name = name
        bar?.renamingEnded()
        _ = field.resignFirstResponder()
        field.removeFromSuperview()
        guard renames else { return }
        item.renamed(name)
    }
}

extension UINavigationBar {
    /// Starts renaming an item in the title's place, unless that is going on.
    @nonobjc func rename(_ item: UINavigationItem) {
        guard hosted.renaming?.item !== item else { return }
        hosted.renaming?.leave()
        let renaming = TitleRenaming(item, in: self)
        hosted.renaming = renaming
        setNeedsDisplay()
        setNeedsLayout()
        layoutIfNeeded()
        renaming.begin()
    }

    @nonobjc fileprivate func renamingEnded() {
        hosted.renaming = nil
        setNeedsDisplay()
        setNeedsLayout()
    }

    /// Puts the field of a renaming where the title is, or ends it when the bar shows another item.
    @nonobjc func placeRenaming(_ row: NavigationBarRow?) {
        guard let renaming = hosted.renaming else { return }
        guard let row, row.top === renaming.item else { return renaming.leave() }
        if renaming.field.superview !== self { addSubview(renaming.field) }
        let frame = TitleRenaming.frame(title: row.title, in: boundsBetweenSafeEdges.insetBy(dx: BarSizes.edgeMargin, dy: 0))
        if renaming.field.frame != frame { renaming.field.frame = frame }
    }
}
