#if os(macOS)
import Foundation

// An item of a collection view. It keeps its selection and highlight, the
// outlets to its view's image view and text field, and a weak link back to
// the collection view, which the collection view sets when it shows the item.

@objc @implementation
extension NSCollectionViewItem {
    @objc(_compatItemCollectionView) private weak var itemCollectionView: NSCollectionView?
    private var itemSelected = false
    private var itemHighlight = NSCollectionViewItem.HighlightState.none
    @objc(_compatItemImageView) private weak var itemImageView: NSImageView?
    @objc(_compatItemTextField) private weak var itemTextField: NSTextField?

    /// Whether the item is selected.
    @objc(selected) var isSelected: Bool {
        @objc(isSelected) get { itemSelected }
        set { itemSelected = newValue }
    }
    /// How the item is highlighted.
    @objc var highlightState: NSCollectionViewItem.HighlightState {
        get { itemHighlight }
        set { itemHighlight = newValue }
    }

    /// An "icon" part for the image view and a "label" part for the text field, each a picture of that view in its frame; with neither, one "icon" part of the whole view.
    /// QUIRK: an item with neither outlet still gives one part; observed on macOS 27.0.1 through NSCollectionViewItem.draggingImageComponents, pinned by CollectionLayoutTests.
    @objc var draggingImageComponents: [NSDraggingImageComponent] {
        var parts: [(NSDraggingItem.ImageComponentKey, NSView)] = []
        if let itemImageView { parts.append((NSDraggingItem.ImageComponentKey("icon"), itemImageView)) }
        if let itemTextField { parts.append((NSDraggingItem.ImageComponentKey("label"), itemTextField)) }
        if parts.isEmpty { parts.append((NSDraggingItem.ImageComponentKey("icon"), view)) }
        return parts.map { key, shown in
            let component = NSDraggingImageComponent(key: key)
            component.frame = shown === view ? shown.bounds : shown.frame
            component.contents = Self.picture(of: shown)
            return component
        }
    }

    /// A new item of the same class with the same identifier, represented object and selection, and a copy of the view: the same classes and frames, with the outlets pointing into the copy.
    /// QUIRK: the highlight state is not copied; observed on macOS 27.0.1 through NSCollectionViewItem.copy(), pinned by CollectionLayoutTests.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        let copy = (Swift.type(of: self) as NSObject.Type).init() as! NSCollectionViewItem
        copy.identifier = identifier
        copy.representedObject = representedObject
        copy.isSelected = itemSelected
        if isViewLoaded {
            let (cloned, map) = Self.clone(view)
            copy.view = cloned
            copy.imageView = itemImageView.flatMap { map[ObjectIdentifier($0)] } as? NSImageView
            copy.textField = itemTextField.flatMap { map[ObjectIdentifier($0)] } as? NSTextField
        }
        return copy
    }
}

extension NSCollectionViewItem {
    /// Links the item to the collection view that shows it.
    @nonobjc func attach(to collectionView: NSCollectionView?) {
        itemCollectionView = collectionView
    }

    /// A picture of the view as it draws now.
    @nonobjc static func picture(of view: NSView) -> NSImage {
        let image = NSImage(size: view.bounds.size)
        if let rep = view.bitmapImageRepForCachingDisplay(in: view.bounds) {
            view.cacheDisplay(in: view.bounds, to: rep)
            image.addRepresentation(rep)
        }
        return image
    }

    /// A copy of a view and its subviews, each of the same class and frame; text fields keep their text and image views their image. The map leads from each original to its copy.
    @nonobjc static func clone(_ view: NSView) -> (NSView, [ObjectIdentifier: NSView]) {
        var map: [ObjectIdentifier: NSView] = [:]
        func copyView(_ original: NSView) -> NSView {
            let copy = (Swift.type(of: original) as NSView.Type).init(frame: original.frame)
            copy.identifier = original.identifier
            copy.isHidden = original.isHidden
            if let field = original as? NSTextField, let target = copy as? NSTextField {
                target.stringValue = field.stringValue
                target.isEditable = field.isEditable
                target.isBordered = field.isBordered
                target.drawsBackground = field.drawsBackground
            }
            if let imageView = original as? NSImageView, let target = copy as? NSImageView { target.image = imageView.image }
            for subview in original.subviews { copy.addSubview(copyView(subview)) }
            map[ObjectIdentifier(original)] = copy
            return copy
        }
        return (copyView(view), map)
    }
}
#endif
