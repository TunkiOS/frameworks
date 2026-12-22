import CoreGraphics
import Foundation
import QuickLookUIPrivate

@_cdecl("QLPreviewKindForType") func previewKind(_ conforms: @convention(block) (NSString) -> ObjCBool) -> Int {
    PreviewKind { conforms($0 as NSString).boolValue }.rawValue
}

private final class SelectionBox: NSObject { var selection = PreviewSelection() }
private func box(_ object: AnyObject) -> SelectionBox { unsafeDowncast(object, to: SelectionBox.self) }

@_cdecl("QLSelectionCreate") func selectionCreate() -> Unmanaged<AnyObject> { .passRetained(SelectionBox()) }
@_cdecl("QLSelectionGetIndex") func selectionGetIndex(_ object: AnyObject) -> Int { box(object).selection.index }
@_cdecl("QLSelectionSetIndex") func selectionSetIndex(_ object: AnyObject, _ index: Int, _ count: Int) {
    box(object).selection.setCount(count)
    box(object).selection.index = index
}
@_cdecl("QLSelectionReload") func selectionReload(_ object: AnyObject, _ count: Int) { box(object).selection.reload(count: count) }
@_cdecl("QLSelectionHasItem") func selectionHasItem(_ object: AnyObject) -> ObjCBool { ObjCBool(box(object).selection.current != nil) }
@_cdecl("QLSelectionStep") func selectionStep(_ object: AnyObject, _ step: Int) -> Int { box(object).selection.step(step) ?? -1 }

@_cdecl("QLFittedSize") func fittedSize(_ content: CGSize, _ screen: CGSize) -> CGSize {
    let size = PreviewSize.fitted(width: content.width, height: content.height, screenWidth: screen.width, screenHeight: screen.height)
    return CGSize(width: size.width, height: size.height)
}
