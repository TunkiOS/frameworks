// Controls with a program's own definition function in the 32-bit HIToolbox,
// off Apple platforms: CreateCustomControl, the definitions registered for
// NewControl, and the calls that only send a definition a message.
// HIToolboxPrivate's CustomControls says which message is sent for what;
// these functions call the function and fill its records in. The function is
// called with its window's port current, except to set colors up, which it
// does in the port the caller chose.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import GraphiteCore
import GraphiteControls
import HIToolboxPrivate
import HIToolboxHeaders

private let noError: Int32 = 0
private let parameterError: Int32 = -50
private let memoryFullError: Int32 = -108
private let unimplementedError: Int32 = -4
/// errMessageNotSupported.
private let messageNotSupported: Int32 = -30580
/// controlHandleInvalidErr.
private let invalidControl: Int32 = -30599
/// dragNotAcceptedErr.
private let dragNotAccepted: Int32 = -1857

private typealias Message = ControlDefinitionMessage
/// The variation code, the control, the message and its parameter, a long.
private typealias DefinitionProcedure = @convention(c) (Int16, OpaquePointer?, Int16, Int) -> Int
/// The rectangle, value, visible state, maximum, minimum, definition ID,
/// reference, title and the collection to fill.
private typealias ConversionProcedure = @convention(c) (UnsafePointer<HIToolboxHeaders.Rect>?, Int16, UInt8, Int16, Int16, Int16, UInt,
                                                        UnsafePointer<UInt8>?, OpaquePointer?) -> Int32
private typealias ColorProcedure = @convention(c) (OpaquePointer?, Int16, Int16, UInt8) -> Int32
private typealias PaneBackgroundProcedure = @convention(c) (OpaquePointer?, UnsafeMutablePointer<ControlBackgroundRec>?) -> Void

private nonisolated(unsafe) var definitions = ControlDefinitionRegistry()

private func reference(_ model: ControlModel) -> OpaquePointer? { OpaquePointer(bitPattern: model.address) }

/// Sends a message whose parameter is a record's address.
private func tell<Record>(_ custom: CustomControl, _ message: Int16, _ record: inout Record) -> Int {
    withUnsafeMutablePointer(to: &record) { custom.tell(message, Int(bitPattern: $0)) }
}

// MARK: Making

/// The bytes of a collection's first item with a tag, or nil.
func collectionItem(_ collection: OpaquePointer?, _ tag: UInt32) -> [UInt8]? {
    var size: Int32 = 0
    guard GetTaggedCollectionItem(collection, tag, 1, &size, nil) == 0, size >= 0 else { return nil }
    var bytes = [UInt8](repeating: 0, count: Int(size))
    guard bytes.withUnsafeMutableBytes({ GetTaggedCollectionItem(collection, tag, 1, &size, $0.baseAddress) }) == 0 else { return nil }
    return bytes
}

/// A control with a definition function, told to initialize itself with the
/// collection. A result other than 0 from it makes no control.
private func make(in window: OpaquePointer?, bounds: GraphiteCore.Rect, procedure: UInt, variation: Int16,
                  request: ControlRequest?, collection: OpaquePointer?) -> Result<ControlModel, ToolboxStatus> {
    guard let address = UnsafeRawPointer(bitPattern: procedure) else { return .failure(ToolboxStatus(parameterError)) }
    let control = GraphiteControls.Control(bounds: bounds, definition: StandardControlDefinition())
    guard let made = Controls.add(control, to: window, procID: request?.procID) else { return .failure(ToolboxStatus(memoryFullError)) }
    let call = unsafeBitCast(address, to: DefinitionProcedure.self)
    let custom = CustomControl(variation: variation) { [unowned made] custom, message, parameter in
        if message == Message.setUpBackground || message == Message.applyTextColor {
            return call(custom.variation, reference(made), message, parameter)
        }
        return withPort(of: made) { call(custom.variation, reference(made), message, parameter) }
    }
    made.setDefinition(custom)
    if let request { made.take(request) }
    made.takeInitialValues { collectionItem(collection, $0) }
    let status = Int32(truncatingIfNeeded: custom.tell(Message.initialize, Int(bitPattern: collection)))
    guard controlModel(at: made.address) === made else { return .failure(ToolboxStatus(parameterError)) }
    guard status == noError else {
        custom.abandon()
        dropControl(at: made.address)
        return .failure(ToolboxStatus(status))
    }
    made.updateDefinitionFeatures()
    return .success(made)
}

/// Whether a program registered a definition for a definition ID's resource.
func hasRegisteredDefinition(_ request: ControlRequest) -> Bool { definitions.entry(for: request.definitionID) != nil }

/// NewControl for a registered definition. The definition gets a collection
/// that the program's conversion procedure filled in, or an empty one if it
/// gave none; the control has NewControl's arguments either way, and what
/// the collection says over them.
func makeRegisteredControl(_ request: ControlRequest, in window: OpaquePointer?) -> ControlModel? {
    guard let entry = definitions.entry(for: request.definitionID), windowModel(window) != nil,
          let collection = NewCollection() else { return nil }
    defer { DisposeCollection(collection) }
    if let address = UnsafeRawPointer(bitPattern: entry.conversion) {
        var bounds = HIToolboxHeaders.Rect(top: request.bounds.top, left: request.bounds.left,
                                           bottom: request.bounds.bottom, right: request.bounds.right)
        let title = [UInt8(request.title.bytes.count)] + request.title.bytes
        let status = unsafeBitCast(address, to: ConversionProcedure.self)(
            &bounds, request.value, request.isVisible ? 1 : 0, request.maximum, request.minimum, request.procID,
            request.reference, title, collection)
        guard status == noError else { return nil }
    }
    return try? make(in: window, bounds: request.bounds, procedure: entry.procedure, variation: request.variation,
                     request: request, collection: collection).get()
}

/// A ControlDefSpec's function: its type, then a union of the function and
/// a class, which only CreateCustomControl takes.
private func procedure(of specification: UnsafeRawPointer) -> Result<UInt, ToolboxStatus> {
    switch specification.loadUnaligned(as: UInt32.self) {
    case 0:
        let address = specification.loadUnaligned(fromByteOffset: 4, as: UInt.self)
        return address == 0 ? .failure(ToolboxStatus(parameterError)) : .success(address)
    case 1: return .failure(ToolboxStatus(unimplementedError))
    default: return .failure(ToolboxStatus(parameterError))
    }
}

/// CreateCustomControl: a control with a definition function. A 'boun' item
/// of the collection is used over the rectangle; with no collection the
/// definition gets an empty one.
@c(CreateCustomControl)
public func createCustomControl(_ window: OpaquePointer?, _ bounds: UnsafePointer<HIToolboxHeaders.Rect>?,
                                _ specification: UnsafeRawPointer?, _ initialValues: OpaquePointer?,
                                _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    guard let bounds = bounds?.pointee, let specification, let output else { return parameterError }
    output.pointee = nil
    guard windowModel(window) != nil else { return WindowStatus.invalidWindow }
    let empty = initialValues == nil ? NewCollection() : nil
    defer { if let empty { DisposeCollection(empty) } }
    let place = GraphiteCore.Rect(top: bounds.top, left: bounds.left, bottom: bounds.bottom, right: bounds.right)
    do throws(ToolboxStatus) {
        if specification.loadUnaligned(as: UInt32.self) == 1, let owner = windowModel(window) { // kControlDefObjectClass
            let type = specification.loadUnaligned(fromByteOffset: 4, as: UInt.self)
            output.pointee = reference(try makeControl(ofClass: type, in: owner.address, bounds: place,
                                                        collection: initialValues ?? empty).get())
            return noError
        }
        let address = try procedure(of: specification).get()
        output.pointee = reference(try make(in: window, bounds: place, procedure: address, variation: 0, request: nil,
                                            collection: initialValues ?? empty).get())
        return noError
    } catch {
        return error.status
    }
}

/// RegisterControlDefinition: the definition NewControl and GetNewControl
/// use for a definition ID with this resource ID, before any standard one.
/// NULL forgets it.
@c(RegisterControlDefinition)
public func registerControlDefinition(_ id: Int16, _ specification: UnsafeRawPointer?, _ conversion: UnsafeRawPointer?) -> Int32 {
    guard let specification else {
        definitions.register(id, procedure: 0, conversion: 0)
        return noError
    }
    switch procedure(of: specification) {
    case .success(let address):
        definitions.register(id, procedure: address, conversion: UInt(bitPattern: conversion))
        return noError
    case .failure(let error):
        return error.status
    }
}

// MARK: Going, and embedding

/// Tells the definitions among these controls that they go. One may dispose
/// of another's control.
func tellDefinitions(disposing models: [ControlModel]) {
    for each in ControlRegistry.shared.definitionsToDispose(models) where controlModel(at: each.address) === each { each.custom?.dispose() }
}

/// Tells the definition of the control another is embedded in that it was
/// added, or is about to be removed.
func tellEmbedder(of model: ControlModel, added: Bool) {
    guard let owner = model.control.superControl.flatMap(ControlRegistry.shared.model(of:)), let custom = owner.custom,
          custom.supports(ControlFeature.embedding) else { return }
    custom.tell(added ? Message.subControlAdded : Message.subControlRemoved, Int(bitPattern: model.address))
}

// MARK: Messages

/// SendControlMessage: what the control's definition answers, or 0 for a
/// standard control, which has no function to call.
@c(SendControlMessage)
public func sendControlMessage(_ control: OpaquePointer?, _ message: Int16, _ parameter: UnsafeMutableRawPointer?) -> Int {
    controlModel(control)?.custom?.tell(message, Int(bitPattern: parameter)) ?? 0
}

@c(GetControlDataHandle)
public func getControlDataHandle(_ control: OpaquePointer?) -> UnsafeMutableRawPointer? {
    controlModel(control).flatMap { UnsafeMutableRawPointer(bitPattern: $0.dataHandle) }
}

@c(SetControlDataHandle)
public func setControlDataHandle(_ control: OpaquePointer?, _ handle: UnsafeMutableRawPointer?) {
    controlModel(control)?.dataHandle = UInt(bitPattern: handle)
}

/// SetControlData, GetControlData and GetControlDataSize for a definition
/// that supports data access: its result and the size it set.
func accessData(of custom: CustomControl, setting: Bool, part: Int16, tag: UInt32, size: Int,
                _ data: UnsafeMutableRawPointer?) -> (status: Int16, size: Int) {
    guard custom.supports(ControlFeature.dataAccess) else { return (Int16(ControlDataTag.notSupported), 0) }
    var record = ControlDataAccessRec()
    record.tag = tag
    record.part = UInt32(bitPattern: Int32(part))
    record.size = size
    record.dataPtr = data?.assumingMemoryBound(to: CChar.self)
    let status = tell(custom, setting ? Message.setData : Message.getData, &record)
    return (Int16(truncatingIfNeeded: status), record.size)
}

/// GetControlRegion for a definition; an empty region for a part it can't
/// be asked about.
func definedRegion(of model: ControlModel, _ custom: CustomControl, part: Int16, _ region: RgnHandle) -> Int32 {
    SetEmptyRgn(region)
    guard let message = model.regionMessage(forPart: part) else { return noError }
    if message == Message.getRegion {
        var record = ControlGetRegionRec()
        record.region = region
        record.part = part
        return Int32(truncatingIfNeeded: tell(custom, message, &record))
    }
    custom.tell(message, Int(bitPattern: region))
    return noError
}

/// GetBestControlRect's size and baseline from a segmented view, or from a
/// definition that works one out, or nil. A definition is given the
/// control's own size.
func definedBestSize(of model: ControlModel) -> (height: Int16, width: Int16, baseline: Int16)? {
    if model.isSegmented {
        let best = model.control.segmentedBestSize
        return (best.height, best.width, best.baseline)
    }
    guard let custom = model.custom, custom.supports(ControlFeature.bestRect) else { return nil }
    var record = ControlCalcSizeRec()
    let bounds = model.control.bounds
    record.height = bounds.bottom &- bounds.top
    record.width = bounds.right &- bounds.left
    _ = tell(custom, Message.bestRect, &record)
    return (record.height, record.width, record.baseLine)
}

/// GetControlFeatures' result code for a control: a definition that knows
/// only the classic messages has no features to answer.
func featuresStatus(of model: ControlModel) -> Int16 {
    guard let custom = model.custom, custom.features == nil else { return Int16(noError) }
    return Int16(messageNotSupported)
}

/// GetControlClickActivation's answer from a definition, or nil.
func definedClickActivation(of model: ControlModel, _ point: HIToolboxHeaders.Point, _ modifiers: UInt16) -> (status: Int32, result: UInt32)? {
    guard let custom = model.custom, custom.supports(ControlFeature.clickActivation) else { return nil }
    var record = ControlClickActivationRec()
    record.localPoint = point
    record.modifiers = modifiers
    let status = Int32(truncatingIfNeeded: tell(custom, Message.clickActivation, &record))
    return (status, record.result)
}

/// A key for a definition that takes the focus: the part it answers.
func sendDefinedKey(to custom: CustomControl, keyCode: Int16, character: Int16, modifiers: UInt16) -> Int16 {
    guard custom.supports(ControlFeature.focus) else { return 0 }
    var record = ControlKeyDownRec()
    record.modifiers = modifiers
    record.keyCode = keyCode
    record.charCode = character
    return Int16(truncatingIfNeeded: tell(custom, Message.keyDown, &record))
}

/// HandleControlSetCursor: only a control of the program's own sets one.
@c(HandleControlSetCursor)
public func handleControlSetCursor(_ control: OpaquePointer?, _ point: HIToolboxHeaders.Point, _ modifiers: UInt16,
                                   _ wasSet: UnsafeMutablePointer<UInt8>?) -> Int32 {
    wasSet?.pointee = 0
    guard let found = controlModel(control) else { return ControlStatus.unknownControl }
    guard let custom = found.custom, custom.supports(ControlFeature.setCursor) else { return noError }
    var record = ControlSetCursorRec()
    record.localPoint = point
    record.modifiers = modifiers
    _ = tell(custom, Message.setCursor, &record)
    wasSet?.pointee = record.cursorWasSet ? 1 : 0
    return noError
}

/// HandleControlContextualMenuClick: only a control of the program's own
/// shows a menu.
@c(HandleControlContextualMenuClick)
public func handleControlContextualMenuClick(_ control: OpaquePointer?, _ point: HIToolboxHeaders.Point,
                                             _ wasShown: UnsafeMutablePointer<UInt8>?) -> Int32 {
    wasShown?.pointee = 0
    guard let found = controlModel(control) else { return ControlStatus.unknownControl }
    guard let custom = found.custom, custom.supports(ControlFeature.contextualMenus) else { return noError }
    var record = ControlContextualMenuClickRec()
    record.localPoint = point
    _ = tell(custom, Message.contextualMenuClick, &record)
    wasShown?.pointee = record.menuDisplayed ? 1 : 0
    return noError
}

/// The definition that takes drags over a control, if drag tracking was
/// enabled for it. No standard control here takes one.
private func dragDefinition(of model: ControlModel) -> CustomControl? {
    guard model.tracksDrags, let custom = model.custom, custom.supports(ControlFeature.dragAndDrop) else { return nil }
    return custom
}

@c(HandleControlDragTracking)
public func handleControlDragTracking(_ control: OpaquePointer?, _ tracking: Int16, _ drag: OpaquePointer?,
                                      _ likesDrag: UnsafeMutablePointer<UInt8>?) -> Int32 {
    likesDrag?.pointee = 0
    guard let found = controlModel(control) else { return ControlStatus.unknownControl }
    guard let message = Message.forDrag(tracking) else { return parameterError }
    guard let custom = dragDefinition(of: found) else { return noError }
    // A Boolean, so its low byte.
    likesDrag?.pointee = custom.tell(message, Int(bitPattern: drag)) & 0xFF == 0 ? 0 : 1
    return noError
}

/// HandleControlDragReceive: dragNotAcceptedErr for a control that takes no
/// drag, which is our choice of result.
@c(HandleControlDragReceive)
public func handleControlDragReceive(_ control: OpaquePointer?, _ drag: OpaquePointer?) -> Int32 {
    guard let found = controlModel(control) else { return ControlStatus.unknownControl }
    guard let custom = dragDefinition(of: found) else { return dragNotAccepted }
    return Int32(truncatingIfNeeded: custom.tell(Message.dragReceive, Int(bitPattern: drag)))
}

// MARK: Tracking

/// The parts of TrackControl a definition does itself: all of it, if it
/// handles tracking, or the indicator's dragging. The part to answer, or
/// nil when the mouse is to be followed as in a standard control.
func trackDefined(_ model: ControlModel, from start: HIToolboxHeaders.Point, modifiers: UInt16, _ action: UnsafeRawPointer?) -> Int16? {
    guard let custom = model.custom, model.isLive else { return nil }
    if model.isCustomView { return trackView(model, from: start, modifiers: modifiers, action) }
    if custom.supports(ControlFeature.tracking) {
        var record = ControlTrackingRec()
        record.startPt = start
        record.modifiers = modifiers
        record.action = unsafeBitCast(action, to: ControlActionUPP?.self)
        return Int16(truncatingIfNeeded: tell(custom, Message.handleTracking, &record))
    }
    guard model.part(at: GraphiteCore.Point(v: start.v, h: start.h)) == ControlTrack.indicatorPart else { return nil }
    // A definition that drags its own indicator says so with a result
    // other than 0, and the answer is then 0, whatever it changed.
    let dragsIndicator = 1
    guard custom.tell(Message.drag, dragsIndicator) == 0 else { return 0 }
    var constraint = IndicatorDragConstraint()
    constraint.limitRect.top = start.v
    constraint.limitRect.left = start.h
    _ = tell(custom, Message.thumb, &constraint)
    guard let outline = NewRgn() else { return 0 }
    defer { DisposeRgn(outline) }
    custom.tell(Message.thumbRegion, Int(bitPattern: outline))
    var limit = constraint.limitRect, slop = constraint.slopRect
    let axis = Int16(truncatingIfNeeded: constraint.axis)
    let moved = withPort(of: model) { dragGrayRgn(outline, start, &limit, &slop, axis, nil) }
    // Let go outside the slop, which moves nothing.
    guard UInt32(truncatingIfNeeded: moved) != 0x8000_8000, controlModel(at: model.address) === model else { return 0 }
    if moved != 0 { custom.tell(Message.position, moved) }
    return ControlTrack.indicatorPart
}

// MARK: Colors

/// SetControlColorProc: the procedure that sets a control's colors up,
/// before any container is asked. NULL removes it.
@c(SetControlColorProc)
public func setControlColorProc(_ control: OpaquePointer?, _ procedure: UnsafeRawPointer?) -> Int32 {
    guard let found = controlModel(control) else { return invalidControl }
    found.colorProcedure = UInt(bitPattern: procedure)
    return noError
}

/// Whether the control's own color procedure did the work.
private func callColorProcedure(of model: ControlModel, _ message: Int16, _ depth: Int16, _ isColorDevice: UInt8) -> Bool {
    guard let address = UnsafeRawPointer(bitPattern: model.colorProcedure) else { return false }
    return unsafeBitCast(address, to: ColorProcedure.self)(reference(model), message, depth, isColorDevice) == noError
}

/// SetUpControlBackground: the current port's background for erasing a
/// control, from its color procedure, or the nearest container with a
/// special background, or its window's content pattern or color.
@c(SetUpControlBackground)
public func setUpControlBackground(_ control: OpaquePointer?, _ depth: Int16, _ isColorDevice: UInt8) -> Int16 {
    guard let found = controlModel(control) else { return Int16(invalidControl) }
    if callColorProcedure(of: found, Message.setUpBackground, depth, isColorDevice) { return Int16(noError) }
    guard controlModel(control) === found else { return Int16(invalidControl) }
    if let owner = ControlRegistry.shared.backgroundOwner(of: found, forText: false) {
        var record = ControlBackgroundRec()
        record.depth = depth
        record.colorDevice = isColorDevice != 0
        if let custom = owner.custom { return Int16(truncatingIfNeeded: tell(custom, Message.setUpBackground, &record)) }
        guard let address = owner.paneProcedure(.background).flatMap({ UnsafeRawPointer(bitPattern: $0) }) else { return Int16(noError) }
        unsafeBitCast(address, to: PaneBackgroundProcedure.self)(reference(owner), &record)
        return Int16(noError)
    }
    guard let window = windowModel(OpaquePointer(bitPattern: found.window)) else { return Int16(WindowStatus.invalidWindow) }
    if let pattern = contentPattern(of: window) {
        BackPixPat(pattern)
        return Int16(noError)
    }
    let content = window.relations.contentColor
    var shade = HIToolboxHeaders.RGBColor(red: content.red, green: content.green, blue: content.blue)
    var plain = HIToolboxHeaders.Pattern()
    RGBBackColor(&shade)
    BackPat(&plain)
    return Int16(noError)
}

/// SetUpControlTextColor: the same for the current port's text color, which
/// is the theme's for a dialog when nothing else gives one.
@c(SetUpControlTextColor)
public func setUpControlTextColor(_ control: OpaquePointer?, _ depth: Int16, _ isColorDevice: UInt8) -> Int16 {
    guard let found = controlModel(control) else { return Int16(invalidControl) }
    if callColorProcedure(of: found, Message.applyTextColor, depth, isColorDevice) { return Int16(noError) }
    guard controlModel(control) === found else { return Int16(invalidControl) }
    let isActive: UInt8 = found.control.isActiveInHierarchy ? 1 : 0
    if let custom = ControlRegistry.shared.backgroundOwner(of: found, forText: true)?.custom {
        var record = ControlApplyTextColorRec()
        record.depth = depth
        record.colorDevice = isColorDevice != 0
        record.active = isActive != 0
        return Int16(truncatingIfNeeded: tell(custom, Message.applyTextColor, &record))
    }
    return Int16(truncatingIfNeeded: setThemeTextColorForWindow(OpaquePointer(bitPattern: found.window), isActive, depth, isColorDevice))
}
#endif
