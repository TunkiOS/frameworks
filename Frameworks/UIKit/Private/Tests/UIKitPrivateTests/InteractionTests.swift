import Testing
@testable import UIKitPrivate

// Drag and drop, pointer, focus, keys and the other interactions. Values
// marked observed were read from the system's UIKit on Mac Catalyst 27.0.

@Test func previewOutlineOfTextLines() {
    let outlines = PreviewOutline.textLines([LayoutRect(x: 0, y: 0, width: 10, height: 5), LayoutRect(x: 0, y: 5, width: 20, height: 5)])
    #expect(outlines.count == 2)
    #expect(outlines[0].rect == LayoutRect(x: -14, y: -10, width: 38, height: 25))
    // Observed: the path's bounds are the lines' grown by 14 and 10.
    #expect(PreviewOutline.bounds(outlines) == LayoutRect(x: -14, y: -10, width: 48, height: 30))
    let one = PreviewOutline.textLines([LayoutRect(x: 0, y: 0, width: 100, height: 20)])
    #expect(PreviewOutline.bounds(one) == LayoutRect(x: -14, y: -10, width: 128, height: 40))
    #expect(one[0].cornerRadius == 13)
    #expect(PreviewOutline.textLines([]).isEmpty)
    #expect(PreviewOutline.bounds([]) == nil)
}

@Test func dropOperationsResolve() {
    #expect(DropOperationValue.resolve(proposed: 3, allowsMove: true) == .move)
    #expect(DropOperationValue.resolve(proposed: 3, allowsMove: false) == .copy)
    #expect(DropOperationValue.resolve(proposed: 2, allowsMove: false) == .copy)
    #expect(DropOperationValue.resolve(proposed: 1, allowsMove: true) == .forbidden)
    #expect(DropOperationValue.resolve(proposed: 9, allowsMove: true) == .cancel)
    #expect(DropOperationValue.copy.performs && DropOperationValue.move.performs)
    #expect(!DropOperationValue.cancel.performs && !DropOperationValue.forbidden.performs)
}

@Test func dropTargetsAreFollowed() {
    var tracker = DropTargetTracker<String>()
    #expect(tracker.move(to: nil) == DropTargetChange(exited: nil, entered: nil))
    #expect(tracker.move(to: "a") == DropTargetChange(exited: nil, entered: "a"))
    #expect(tracker.move(to: "a") == DropTargetChange(exited: nil, entered: nil))
    #expect(tracker.move(to: "b") == DropTargetChange(exited: "a", entered: "b"))
    tracker.note("c")
    tracker.note("a")
    #expect(tracker.move(to: nil) == DropTargetChange(exited: "b", entered: nil))
    #expect(tracker.participants == ["a", "b", "c"])
    #expect(tracker.current == nil)
}

@Test func springLoadingActivatesAfterTheDelay() {
    var timer = SpringLoadTimer()
    #expect(timer.drag(at: (0, 0), time: 10) == .possible)
    #expect(timer.drag(at: (3, 3), time: 10.2) == .possible)
    #expect(timer.drag(at: (3, 3), time: 10.6) == .activating)
    // Moving too far starts again.
    #expect(timer.drag(at: (40, 0), time: 10.8) == .possible)
    #expect(timer.drag(at: (40, 0), time: 11.9) == .activated)
    #expect(timer.drag(at: (90, 90), time: 20) == .activated)
    timer.end()
    #expect(timer.state == .inactive)
}

@Test func shapesResolveAgainstBounds() {
    let bounds = LayoutRect(x: 0, y: 0, width: 100, height: 40)
    #expect(ShapeGeometry(kind: .rect(cornerRadius: 0, curve: 0, corners: 0xF)).resolve(in: bounds)
            == ResolvedShapeGeometry(rect: bounds, cornerRadius: 0, corners: 0xF))
    #expect(ShapeGeometry(kind: .rect(cornerRadius: 50, curve: 0, corners: 0xF)).resolve(in: bounds).cornerRadius == 50)
    #expect(ShapeGeometry(kind: .capsule).resolve(in: bounds).cornerRadius == 20)
    #expect(ShapeGeometry(kind: .circle).resolve(in: bounds).rect == LayoutRect(x: 30, y: 0, width: 40, height: 40))
    let fixed = LayoutRect(x: 5, y: 5, width: 10, height: 10)
    #expect(ShapeGeometry(kind: .fixedRect(fixed, cornerRadius: 2, curve: 0, corners: 1)).resolve(in: bounds).rect == fixed)
    let inset = ShapeGeometry(kind: .capsule).inset(by: ShapeInsets(top: 5, left: 10, bottom: 5, right: 10))
    #expect(inset.resolve(in: bounds) == ResolvedShapeGeometry(rect: LayoutRect(x: 10, y: 5, width: 80, height: 30), cornerRadius: 15, corners: 0xF))
    let rounded = ShapeGeometry(kind: .rect(cornerRadius: 8, curve: 0, corners: 0xF)).inset(by: ShapeInsets(top: 2, left: 2, bottom: 2, right: 2))
    #expect(rounded.resolve(in: bounds) == ResolvedShapeGeometry(rect: LayoutRect(x: 2, y: 2, width: 96, height: 36), cornerRadius: 6, corners: 0xF))
    // Edges that pass one another leave a negative size.
    #expect(ShapeInsets(top: 30, left: 0, bottom: 30, right: 0).apply(to: bounds).height == -20)
}
