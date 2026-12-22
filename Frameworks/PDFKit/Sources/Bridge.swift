import CoreGraphics
import Foundation
import PDFKitPrivate

private extension PageRect {
    init(_ rect: CGRect) { self.init(x: rect.minX, y: rect.minY, width: rect.width, height: rect.height) }
    var rect: CGRect { CGRect(x: x, y: y, width: width, height: height) }
}

@_cdecl("PDFNormalizedRotation") func normalizedRotation(_ degrees: Int) -> Int { PageRotation.normalized(degrees) }
@_cdecl("PDFBoxTransform") func boxTransform(_ box: CGRect, _ rotation: Int) -> CGAffineTransform {
    let t = PageRotation.transform(box: PageRect(box), rotation: rotation)
    return CGAffineTransform(a: t[0], b: t[1], c: t[2], d: t[3], tx: t[4], ty: t[5])
}

/// The options as Internal.h declares them.
struct LayoutOptions {
    var mode: Int
    var isHorizontal, isBook, isRightToLeft: ObjCBool
    var top, left, bottom, right: Double

    var value: PageLayoutOptions {
        var options = PageLayoutOptions()
        options.mode = DisplayMode(rawValue: mode) ?? .single
        (options.isHorizontal, options.isBook, options.isRightToLeft) = (isHorizontal.boolValue, isBook.boolValue, isRightToLeft.boolValue)
        (options.top, options.left, options.bottom, options.right) = (top, left, bottom, right)
        return options
    }
}

private final class LayoutBox: NSObject {
    let layout: PageLayout
    init(_ layout: PageLayout) { self.layout = layout }
}
private func layout(_ box: AnyObject) -> PageLayout { unsafeDowncast(box, to: LayoutBox.self).layout }

@_cdecl("PDFLayoutCreate") func layoutCreate(_ sizes: NSArray, _ current: Int, _ options: UnsafeRawPointer) -> Unmanaged<AnyObject> {
    let sizes = sizes.map { value -> (width: Double, height: Double) in
        let size = (value as! NSValue).sizeValue
        return (size.width, size.height)
    }
    return .passRetained(LayoutBox(PageLayout(sizes: sizes, current: current, options: options.load(as: LayoutOptions.self).value)))
}
@_cdecl("PDFLayoutGetSize") func layoutGetSize(_ box: AnyObject) -> CGSize { CGSize(width: layout(box).width, height: layout(box).height) }
@_cdecl("PDFLayoutGetRowSize") func layoutGetRowSize(_ box: AnyObject, _ page: Int) -> CGSize {
    layout(box).rowSize(of: page).map { CGSize(width: $0.width, height: $0.height) } ?? .zero
}
@_cdecl("PDFLayoutGetFrame") func layoutGetFrame(_ box: AnyObject, _ page: Int) -> CGRect { layout(box).frame(of: page)?.rect ?? .null }
@_cdecl("PDFLayoutGetFittingScale") func layoutGetFittingScale(_ box: AnyObject, _ view: CGSize) -> Double {
    layout(box).fittingScale(width: view.width, height: view.height)
}
@_cdecl("PDFLayoutCopyPages") func layoutCopyPages(_ box: AnyObject, _ rect: CGRect) -> Unmanaged<AnyObject> {
    .passRetained(IndexSet(layout(box).pages(in: PageRect(rect))) as NSIndexSet)
}
@_cdecl("PDFLayoutGetMainPage") func layoutGetMainPage(_ box: AnyObject, _ rect: CGRect) -> Int { layout(box).mainPage(in: PageRect(rect)) ?? -1 }
@_cdecl("PDFLayoutGetPage") func layoutGetPage(_ box: AnyObject, _ point: CGPoint, _ nearest: ObjCBool) -> Int {
    layout(box).page(at: (point.x, point.y), nearest: nearest.boolValue) ?? -1
}
@_cdecl("PDFStepPage") func stepPage(_ page: Int, _ step: Int, _ count: Int, _ options: UnsafeRawPointer) -> Int {
    PageStep.page(from: page, by: step, count: count, options: options.load(as: LayoutOptions.self).value) ?? -1
}

private final class HistoryBox: NSObject { var history = PageHistory() }
private func history(_ box: AnyObject) -> HistoryBox { unsafeDowncast(box, to: HistoryBox.self) }

@_cdecl("PDFHistoryCreate") func historyCreate() -> Unmanaged<AnyObject> { .passRetained(HistoryBox()) }
@_cdecl("PDFHistoryLeave") func historyLeave(_ box: AnyObject, _ page: Int) { history(box).history.leave(page) }
@_cdecl("PDFHistoryGo") func historyGo(_ box: AnyObject, _ back: ObjCBool, _ page: Int) -> Int {
    (back.boolValue ? history(box).history.goBack(from: page) : history(box).history.goForward(from: page)) ?? -1
}
@_cdecl("PDFHistoryCanGo") func historyCanGo(_ box: AnyObject, _ back: ObjCBool) -> ObjCBool {
    ObjCBool(!(back.boolValue ? history(box).history.back : history(box).history.forward).isEmpty)
}

@_cdecl("PDFLimitedScale") func limitedScale(_ scale: Double, _ least: Double, _ most: Double) -> Double {
    ZoomScale.limited(scale, from: least, to: most) ?? 0
}
@_cdecl("PDFZoomStep") func zoomStep() -> Double { ZoomScale.step }

@_cdecl("PDFAppearanceCopyText") func appearanceCopyText(_ font: NSString, _ size: Double, _ color: NSArray) -> Unmanaged<AnyObject> {
    .passRetained(DefaultAppearance(fontName: font as String, fontSize: size, color: color.map { ($0 as! NSNumber).doubleValue }).text as NSString)
}
@_cdecl("PDFAppearanceCopyFont") func appearanceCopyFont(_ text: NSString, _ size: UnsafeMutablePointer<Double>) -> Unmanaged<AnyObject> {
    let appearance = DefaultAppearance(text as String)
    size.pointee = appearance.fontSize
    return .passRetained(appearance.fontName as NSString)
}
@_cdecl("PDFAppearanceCopyColor") func appearanceCopyColor(_ text: NSString) -> Unmanaged<AnyObject> {
    .passRetained(DefaultAppearance(text as String).color as NSArray)
}
