// HIToolbarItem's calls of the 32-bit HIToolbox, off Apple platforms, over
// HIToolboxPrivate's toolbars. The item is a registered class, so a program
// can make its own kinds of item from it.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import Foundation
import GraphiteCore
import GraphiteEvents
import GraphiteViews
import HIToolboxPrivate
import HIToolboxHeaders

private let noError: Int32 = 0
private let parameterError: Int32 = -50
private let invalidWindow: Int32 = -5600

private var registry: ToolbarRegistry { .shared }

private func bytes(of address: UInt) -> [UInt8] { withUnsafeBytes(of: address) { Array($0) } }

/// kHIToolbarItemClassID.
private let itemClass = "com.apple.hitoolbaritem"

/// What an item is told of.
private enum ItemEvent {
    static let imageChanged: UInt32 = 1
    static let labelChanged: UInt32 = 2
    static let helpTextChanged: UInt32 = 3
    static let commandIDChanged: UInt32 = 4
    static let enabledStateChanged: UInt32 = 7
    static let selectedStateChanged: UInt32 = 12
}

enum Toolbars {
    /// Registers the item's class, and releases what toolbars and items kept
    /// when they go. Done before a program can name the class.
    static let setUp: Void = {
        addToolboxObjectFinalizer { address in registry.remove(address).forEach(release) }
        let handler = HIObjectClassHandler(types: [HIObjectEvent.construct, HIObjectEvent.destruct], constructData: 0, construct: { event in
            guard let made = Toolbars.address(in: event.event, HIObjectEvent.instanceParameter) else { return parameterError }
            registry.add(ToolbarItemModel(address: made))
            return noError
        }, install: { target, _ in
            guard let made = target.object?.address else { return }
            _ = target.install(key: EventHandlerKey(procedure: UInt.max, userData: made), types: [HIObjectEvent.initialize]) { event, _ in
                // kEventParamToolbarItemIdentifier and kEventParamAttributes.
                guard let item = registry.newItem(at: made),
                      let identifier = Toolbars.address(in: event.event, "tbii").flatMap({ string(UnsafeRawPointer(bitPattern: $0)) }),
                      let attributes = event.event.parameter("attr")?.bytes, attributes.count == 4,
                      item.initialize(identifier: identifier, attributes: attributes.withUnsafeBytes { $0.loadUnaligned(as: UInt32.self) })
                else { return .error(parameterError) }
                return .handled
            }
        })
        _ = HIObjectClassRegistry.shared.register(itemClass, base: nil, options: 0, handler: handler)
    }()

    /// A reference in an event.
    static func address(in event: CarbonEvent, _ name: GraphiteCore.FourCharCode) -> UInt? {
        guard let bytes = event.parameter(name)?.bytes, bytes.count == MemoryLayout<UInt>.size else { return nil }
        let address = bytes.withUnsafeBytes { $0.loadUnaligned(as: UInt.self) }
        return address == 0 ? nil : address
    }
}

func toolbarItem(_ item: OpaquePointer?) -> ToolbarItemModel? { registry.item(at: UInt(bitPattern: item)) }

private func with(_ item: OpaquePointer?, _ body: (ToolbarItemModel) -> Int32) -> Int32 {
    guard let found = toolbarItem(item) else { return parameterError }
    return body(found)
}

/// Tells an item's handlers that it changed, in one window if one is given.
private func tell(_ item: ToolbarItemModel, _ kind: UInt32, window: UInt = 0) {
    var event = CarbonEvent(type: GraphiteEvents.EventType(eventClass: "tbit", kind: kind), time: currentEventTime())
    if window != 0 { event.setParameter("wind", type: "wind", bytes: bytes(of: window)) }
    _ = HIObjectInstance.at(item.address)?.target.send(EventReference(event))
}

@c(HIToolbarItemCreate)
public func createToolbarItem(_ identifier: UnsafeRawPointer?, _ options: UInt32, _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    guard output != nil, string(identifier) != nil, let classID = createString(itemClass) else { return parameterError }
    defer { Unmanaged<CFTypeRef>.fromOpaque(classID).release() }
    var event = CarbonEvent(type: HIObjectEvent.initialize, time: currentEventTime())
    event.setParameter("tbii", type: "cfst", bytes: bytes(of: UInt(bitPattern: identifier)))
    event.setParameter("attr", type: "magn", bytes: withUnsafeBytes(of: options) { Array($0) })
    let initialization = EventReference(event)
    return withExtendedLifetime(initialization) { createObject(classID, borrowed(initialization), output) }
}

@c(HIToolbarItemCopyIdentifier)
public func copyToolbarItemIdentifier(_ item: OpaquePointer?, _ output: UnsafeMutablePointer<UnsafeRawPointer?>?) -> Int32 {
    with(item) { copy($0.identifier, to: output) }
}

/// Gives a program a string of its own, or NULL for none.
private func copy(_ text: String?, to output: UnsafeMutablePointer<UnsafeRawPointer?>?) -> Int32 {
    guard let output else { return parameterError }
    output.pointee = text.flatMap { createString($0) }.map { UnsafeRawPointer($0) }
    return noError
}

// MARK: Attributes

@c(HIToolbarItemGetAttributes)
public func toolbarItemAttributes(_ item: OpaquePointer?, _ output: UnsafeMutablePointer<UInt32>?) -> Int32 {
    with(item) { found in
        guard let output else { return parameterError }
        output.pointee = found.state.attributes.rawValue
        return noError
    }
}

@c(HIToolbarItemGetAttributesInWindow)
public func toolbarItemAttributesInWindow(_ item: OpaquePointer?, _ window: OpaquePointer?, _ overridden: UnsafeMutablePointer<UInt32>?,
                                          _ combined: UnsafeMutablePointer<UInt32>?) -> Int32 {
    with(item) { found in
        guard window == nil || windowModel(window) != nil else { return invalidWindow }
        let address = UInt(bitPattern: window)
        overridden?.pointee = found.state.overridden(in: address).rawValue
        combined?.pointee = found.state.attributes(in: address).rawValue
        return noError
    }
}

/// Changes attributes, and tells the item if it is enabled or selected now and
/// wasn't, or the other way round.
private func change(_ found: ToolbarItemModel, window: UInt, _ body: (inout ToolbarItemState) -> Bool) -> Int32 {
    let old = found.state.attributes(in: window)
    guard body(&found.state) else { return parameterError }
    let changed = old.symmetricDifference(found.state.attributes(in: window))
    if changed.contains(.disabled) { tell(found, ItemEvent.enabledStateChanged, window: window) }
    if changed.contains(.selected) { tell(found, ItemEvent.selectedStateChanged, window: window) }
    return noError
}

@c(HIToolbarItemChangeAttributes)
public func changeToolbarItemAttributes(_ item: OpaquePointer?, _ set: UInt32, _ clear: UInt32) -> Int32 {
    with(item) { found in
        change(found, window: 0) { $0.change(set: .init(rawValue: set), clear: .init(rawValue: clear)) }
    }
}

@c(HIToolbarItemChangeAttributesInWindow)
public func changeToolbarItemAttributesInWindow(_ item: OpaquePointer?, _ window: OpaquePointer?, _ set: UInt32, _ clear: UInt32,
                                                _ inherit: UInt32) -> Int32 {
    guard window != nil else { return inherit == 0 ? changeToolbarItemAttributes(item, set, clear) : parameterError }
    return with(item) { found in
        guard let owner = windowModel(window) else { return invalidWindow }
        return change(found, window: owner.address) {
            $0.change(set: .init(rawValue: set), clear: .init(rawValue: clear), inherit: .init(rawValue: inherit), in: owner.address)
        }
    }
}

@c(HIToolbarItemIsEnabled)
public func isToolbarItemEnabled(_ item: OpaquePointer?) -> UInt8 {
    toolbarItem(item).map { !$0.state.attributes.contains(.disabled) } == true ? 1 : 0
}

@c(HIToolbarItemSetEnabled)
public func setToolbarItemEnabled(_ item: OpaquePointer?, _ isEnabled: UInt8) -> Int32 {
    let disabled = ToolbarItemAttributes.disabled.rawValue
    return changeToolbarItemAttributes(item, isEnabled == 0 ? disabled : 0, isEnabled == 0 ? 0 : disabled)
}

// MARK: What it shows and does

@c(HIToolbarItemSetLabel)
public func setToolbarItemLabel(_ item: OpaquePointer?, _ label: UnsafeRawPointer?) -> Int32 {
    with(item) { found in
        guard let text = string(label) else { return parameterError }
        found.label = text
        tell(found, ItemEvent.labelChanged)
        return noError
    }
}

@c(HIToolbarItemCopyLabel)
public func copyToolbarItemLabel(_ item: OpaquePointer?, _ output: UnsafeMutablePointer<UnsafeRawPointer?>?) -> Int32 {
    with(item) { copy($0.label, to: output) }
}

@c(HIToolbarItemSetHelpText)
public func setToolbarItemHelp(_ item: OpaquePointer?, _ short: UnsafeRawPointer?, _ long: UnsafeRawPointer?) -> Int32 {
    with(item) { found in
        found.shortHelp = string(short)
        found.longHelp = string(long)
        tell(found, ItemEvent.helpTextChanged)
        return noError
    }
}

@c(HIToolbarItemCopyHelpText)
public func copyToolbarItemHelp(_ item: OpaquePointer?, _ short: UnsafeMutablePointer<UnsafeRawPointer?>?,
                                _ long: UnsafeMutablePointer<UnsafeRawPointer?>?) -> Int32 {
    with(item) { found in
        if short != nil { _ = copy(found.shortHelp, to: short) }
        if long != nil { _ = copy(found.longHelp, to: long) }
        return noError
    }
}

@c(HIToolbarItemSetCommandID)
public func setToolbarItemCommand(_ item: OpaquePointer?, _ command: UInt32) -> Int32 {
    with(item) { found in
        found.commandID = command
        tell(found, ItemEvent.commandIDChanged)
        return noError
    }
}

@c(HIToolbarItemGetCommandID)
public func toolbarItemCommand(_ item: OpaquePointer?, _ output: UnsafeMutablePointer<UInt32>?) -> Int32 {
    with(item) { found in
        guard let output else { return parameterError }
        output.pointee = found.commandID
        return noError
    }
}

/// The IconRef is only remembered: there is no Icon Services here to own it.
@c(HIToolbarItemSetIconRef)
public func setToolbarItemIcon(_ item: OpaquePointer?, _ icon: IconRef?) -> Int32 {
    with(item) { found in
        found.icon = UInt(bitPattern: icon)
        tell(found, ItemEvent.imageChanged)
        return noError
    }
}

@c(HIToolbarItemCopyIconRef)
public func copyToolbarItemIcon(_ item: OpaquePointer?, _ output: UnsafeMutablePointer<IconRef?>?) -> Int32 {
    with(item) { found in
        guard let output else { return parameterError }
        output.pointee = IconRef(bitPattern: found.icon)
        return noError
    }
}

/// Keeps a reference in place of an old one.
private func keep(_ new: OpaquePointer?, in place: inout UInt) {
    let old = place
    place = UInt(bitPattern: new)
    // The new one first: it may be the old one.
    retain(place)
    release(old)
}

/// Gives a program a reference of its own, or NULL for none.
private func give(_ address: UInt, to output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    guard let output else { return parameterError }
    retain(address)
    output.pointee = OpaquePointer(bitPattern: address)
    return noError
}

@c(HIToolbarItemSetImage)
public func setToolbarItemImage(_ item: OpaquePointer?, _ image: OpaquePointer?) -> Int32 {
    with(item) { found in
        keep(image, in: &found.image)
        tell(found, ItemEvent.imageChanged)
        return noError
    }
}

@c(HIToolbarItemCopyImage)
public func copyToolbarItemImage(_ item: OpaquePointer?, _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    with(item) { give($0.image, to: output) }
}

@c(HIToolbarItemSetMenu)
public func setToolbarItemMenu(_ item: OpaquePointer?, _ menu: OpaquePointer?) -> Int32 {
    with(item) { found in
        guard menu == nil || menuModel(menu) != nil else { return parameterError }
        keep(menu, in: &found.menu)
        return noError
    }
}

@c(HIToolbarItemCopyMenu)
public func copyToolbarItemMenu(_ item: OpaquePointer?, _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    with(item) { give($0.menu, to: output) }
}

@c(HIToolbarItemGetToolbar)
public func toolbarOfItem(_ item: OpaquePointer?) -> OpaquePointer? {
    toolbarItem(item)?.toolbar.flatMap { OpaquePointer(bitPattern: $0.address) }
}

/// Nothing to write: no toolbar saves its configuration here.
@c(HIToolbarItemConfigDataChanged)
public func toolbarItemConfigurationChanged(_ item: OpaquePointer?) -> Int32 {
    with(item) { _ in noError }
}
#endif
