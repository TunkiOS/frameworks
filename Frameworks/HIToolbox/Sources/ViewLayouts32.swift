// The HIView calls of the 32-bit HIToolbox, off Apple platforms, for how views
// are laid out, their features and whether they are drawn. HIToolboxPrivate's
// ViewLayouts does the work.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import GraphiteCore
import GraphiteControls
import GraphiteViews
import HIToolboxPrivate
import HIToolboxHeaders

private let noError: Int32 = 0
private let parameterError: Int32 = -50

private var registry: ControlRegistry { .shared }

private func with(_ view: OpaquePointer?, _ body: (ControlModel) -> Int32) -> Int32 {
    guard let found = controlModel(view) else { return ViewStatus.noView }
    return body(found)
}

// MARK: Layout

/// A record's view, which it doesn't keep.
private func reference(_ view: View?) -> Unmanaged<HIToolboxHeaders.HIView>? {
    registry.model(ofLayoutView: view).flatMap { UnsafeRawPointer(bitPattern: $0.address) }.map { Unmanaged.fromOpaque($0) }
}

private func layoutView(_ reference: Unmanaged<HIToolboxHeaders.HIView>?) -> View? {
    controlModel(reference.map { OpaquePointer($0.toOpaque()) })?.layoutView
}

private func side(_ record: HISideBinding) -> SideBinding {
    SideBinding(SideBinding.Kind(rawValue: record.kind), to: layoutView(record.toView), offset: Double(record.offset))
}

private func scale(_ record: HIAxisScale) -> AxisScale {
    AxisScale(ratio: Double(record.ratio), of: layoutView(record.toView), kind: record.kind)
}

private func position(_ record: HIAxisPosition) -> AxisPosition {
    AxisPosition(AxisPosition.Kind(rawValue: record.kind), in: layoutView(record.toView), offset: Double(record.offset))
}

private func store(_ side: SideBinding, _ record: inout HISideBinding) {
    record.toView = reference(side.view)
    record.kind = side.kind.rawValue
    record.offset = .init(side.offset)
}

private func store(_ scale: AxisScale, _ record: inout HIAxisScale) {
    record.toView = reference(scale.view)
    record.kind = scale.kind
    record.ratio = .init(scale.ratio)
}

private func store(_ position: AxisPosition, _ record: inout HIAxisPosition) {
    record.toView = reference(position.view)
    record.kind = position.kind.rawValue
    record.offset = .init(position.offset)
}

@c(HIViewSetLayoutInfo)
public func setViewLayout(_ view: OpaquePointer?, _ info: UnsafePointer<HILayoutInfo>?) -> Int32 {
    guard let found = controlModel(view), let info = info?.pointee else { return parameterError }
    var layout = ViewLayout()
    layout.top = side(info.binding.top)
    layout.left = side(info.binding.left)
    layout.bottom = side(info.binding.bottom)
    layout.right = side(info.binding.right)
    layout.scaleX = scale(info.scale.x)
    layout.scaleY = scale(info.scale.y)
    layout.positionX = position(info.position.x)
    layout.positionY = position(info.position.y)
    found.layout = layout
    return noError
}

/// HIViewGetLayoutInfo: paramErr for a record of another version, whose code
/// the reference doesn't give.
@c(HIViewGetLayoutInfo)
public func viewLayout(_ view: OpaquePointer?, _ info: UnsafeMutablePointer<HILayoutInfo>?) -> Int32 {
    guard let layout = controlModel(view)?.layout, let info, info.pointee.version == 0 else { return parameterError }
    store(layout.top, &info.pointee.binding.top)
    store(layout.left, &info.pointee.binding.left)
    store(layout.bottom, &info.pointee.binding.bottom)
    store(layout.right, &info.pointee.binding.right)
    store(layout.scaleX, &info.pointee.scale.x)
    store(layout.scaleY, &info.pointee.scale.y)
    store(layout.positionX, &info.pointee.position.x)
    store(layout.positionY, &info.pointee.position.y)
    return noError
}

@c(HIViewSuspendLayout)
public func suspendViewLayout(_ view: OpaquePointer?) -> Int32 {
    with(view) { found in
        found.isLayoutSuspended = true
        return noError
    }
}

@c(HIViewResumeLayout)
public func resumeViewLayout(_ view: OpaquePointer?) -> Int32 {
    with(view) { found in
        found.isLayoutSuspended = false
        return noError
    }
}

@c(HIViewIsLayoutActive)
public func viewLayoutIsActive(_ view: OpaquePointer?) -> UInt8 {
    controlModel(view).map(registry.isLayoutActive) == true ? 1 : 0
}

@c(HIViewIsLayoutLatentlyActive)
public func viewLayoutIsLatentlyActive(_ view: OpaquePointer?) -> UInt8 {
    controlModel(view).map(registry.isLayoutLatentlyActive) == true ? 1 : 0
}

/// HIViewApplyLayout: moves nothing, for any view or none, as recorded.
@c(HIViewApplyLayout)
public func applyViewLayout(_ view: OpaquePointer?) -> Int32 { noError }

// MARK: Features

@c(HIViewGetFeatures)
public func viewFeatures(_ view: OpaquePointer?, _ output: UnsafeMutablePointer<UInt64>?) -> Int32 {
    with(view) { found in
        guard let output else { return parameterError }
        found.updateDefinitionFeatures()
        output.pointee = UInt64(found.viewFeatures.rawValue)
        return noError
    }
}

@c(HIViewChangeFeatures)
public func changeViewFeatures(_ view: OpaquePointer?, _ set: UInt64, _ clear: UInt64) -> Int32 {
    with(view) { found in
        do throws(ToolboxStatus) { try found.changeViewFeatures(set: set, clear: clear) } catch { return error.status }
        return noError
    }
}

// MARK: Drawing

@c(HIViewIsDrawingEnabled)
public func viewDrawingIsEnabled(_ view: OpaquePointer?) -> UInt8 {
    controlModel(view).map(registry.isDrawingEnabled) == true ? 1 : 0
}

/// HIViewSetDrawingEnabled: a view that can be drawn again is.
@c(HIViewSetDrawingEnabled)
public func setViewDrawingEnabled(_ view: OpaquePointer?, _ enabled: UInt8) -> Int32 {
    with(view) { found in
        if found.setDrawingEnabled(enabled != 0) { redrawControl(found) }
        return noError
    }
}
#endif
