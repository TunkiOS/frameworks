#if os(macOS)
import AppKitPrivate
import Foundation
import ObjectiveC

// Bindings, NSObject's NSKeyValueBindingCreation: a binding observes the
// bound object's key path and sets the receiver's binding from it, now and
// whenever it changes. The binding name is the receiver's key ("value" is a
// control's object value), unless the receiver applies it in a way of its
// own (BoundControls.swift). A control's "value" goes back to the bound
// object when the user changes it: as its action is sent, when a text
// field's editing ends, and as its text changes if the binding updates
// continuously. Other changes made in the receiver do not go back.

/// One binding of a receiver to a key path of an observed object.
final class KeyValueBinding: NSObject {
    /// Not retained: the receiver owns its bindings.
    unowned(unsafe) var receiver: NSObject?
    var name = ""
    var observed: NSObject?
    var keyPath = ""
    var options: [String: Any] = [:]
    /// Set while the receiver's value goes to the bound object, whose change
    /// then is not set back in the receiver (a text field being typed in
    /// keeps its text).
    var pushing = false
    /// How many times over the bound value is being applied, when the choice
    /// a control tells of is not the user's.
    var updates = 0
    var observing = false
    /// A pop-up button's item for a value none of its own has.
    var placeholderItem: NSMenuItem?

    /// The context the binding observes with, telling its notifications from others.
    private static let context = UnsafeMutableRawPointer.allocate(byteCount: 1, alignment: 1)

    /// The binding's name without the number of a second or later binding of its kind.
    var kind: String { BindingRules.kind(of: name) }

    var updatesContinuously: Bool { (options["NSContinuouslyUpdatesValue"] as? NSNumber)?.boolValue ?? false }

    func option(_ name: String) -> Any? {
        let value = options[name]
        return value is NSNull ? nil : value
    }

    /// The receiver's object value to the bound object.
    func push() {
        guard let receiver, observed != nil, !pushing, receiver.responds(to: NSSelectorFromString("objectValue")) else { return }
        var value = receiver.value(forKey: "objectValue")
        // Text typed in a field with a formatter is the formatter's object
        // for it, as validating the edit gives; text the formatter cannot
        // read changes nothing.
        if let text = value as? String,
           let formatter = (receiver as? NSControl)?.formatter ?? (receiver as? NSCell)?.formatter {
            var parsed: AnyObject?
            guard formatter.getObjectValue(&parsed, for: text, errorDescription: nil) else { return }
            value = parsed
        }
        push(value)
    }

    /// The value, back through the binding's transformer if it has one, set
    /// in the bound object.
    func push(_ newValue: Any?) {
        guard let observed, !pushing, updates == 0 else { return }
        var value = newValue
        if let transformer = transformer {
            guard Swift.type(of: transformer).allowsReverseTransformation() else { return }
            value = transformer.reverseTransformedValue(value)
        }
        pushing = true
        defer { pushing = false }
        observed.setValue(value, forKeyPath: keyPath)
    }

    /// The transformer the options name or give.
    private var transformer: ValueTransformer? {
        if let name = option("NSValueTransformerName") as? String {
            return ValueTransformer(forName: NSValueTransformerName(name))
        }
        return option("NSValueTransformer") as? ValueTransformer
    }

    func start() {
        guard let observed else { return }
        observing = true
        observed.addObserver(self, forKeyPath: keyPath, options: [.initial, .new], context: Self.context)
    }

    func stop() {
        guard let observed else { return }
        if observing {
            observed.removeObserver(self, forKeyPath: keyPath, context: Self.context)
            observing = false
        }
        self.observed = nil
    }

    override func observeValue(forKeyPath keyPath: String?, of object: Any?, change: [NSKeyValueChangeKey: Any]?,
                               context: UnsafeMutableRawPointer?) {
        guard context == Self.context else {
            super.observeValue(forKeyPath: keyPath, of: object, change: change, context: context)
            return
        }
        update()
    }

    /// The bound value as read, before the options change it.
    func read(_ path: String, of object: NSObject) -> Any? {
        let value = object.value(forKeyPath: path)
        return value is NSNull ? nil : value
    }

    /// The bound value, transformed as the options say.
    func currentValue() -> Any? { converted(observed.flatMap { read(keyPath, of: $0) }) }

    func converted(_ bound: Any?) -> Any? {
        if bound is SelectionMarker { return bound }
        var value = bound
        if let transformer { value = transformer.transformedValue(value) }
        if value == nil || value is NSNull, let placeholder = option("NSNullPlaceholder") { value = placeholder }
        return value
    }

    /// The placeholder the options give for a marker, or the receiver's own.
    private func placeholder(for marker: SelectionMarker) -> Any? {
        let key = marker.isMultiple ? "NSMultipleValuesPlaceholder" : "NSNoSelectionPlaceholder"
        if let given = option(key) { return given }
        guard receiver is NSTextField, name == "value" else { return nil }
        return BindingRules.textValueOptions.first { $0.0 == key }.flatMap { entry -> String? in
            if case .text(let text) = entry.1 { return text }
            return nil
        }
    }

    /// The bound value set in the receiver.
    func update() {
        guard let receiver, observed != nil, observing, !pushing else { return }
        updates += 1
        defer { updates -= 1 }
        var value = currentValue()
        if let marker = value as? SelectionMarker { value = placeholder(for: marker) }
        if applySpecially(value, to: receiver) { return }
        switch name {
        case "value":
            if receiver.responds(to: NSSelectorFromString("setObjectValue:")) {
                receiver.setValue(value, forKey: "objectValue")
            } else {
                assign(receiver, value)
            }
        case "hidden", "enabled", "editable", "selectable":
            guard receiver.responds(to: NSSelectorFromString(BindingRules.setterName(for: name))) else { return }
            if let value, !(value is NSNumber) && !(value as AnyObject).responds(to: NSSelectorFromString("boolValue")) { return }
            receiver.setValue(NSNumber(value: Self.truth(value)), forKey: name)
        case "selectionIndex":
            if let controller = receiver as? NSArrayController, let number = value as? NSNumber {
                _ = controller.setSelectionIndex(number.uintValue)
            } else if receiver.responds(to: NSSelectorFromString("setSelectionIndex:")), let number = value as? NSNumber {
                receiver.setValue(number, forKey: "selectionIndex")
            }
        case "selectionIndexes":
            if let controller = receiver as? NSArrayController {
                _ = controller.setSelectionIndexes((value as? IndexSet) ?? [])
            } else {
                assign(receiver, value)
            }
        case "title" where value is NSAttributedString && receiver.responds(to: NSSelectorFromString("setAttributedTitle:")):
            receiver.setValue(value, forKey: "attributedTitle")
        default:
            assign(receiver, value)
        }
    }

    /// Whether a bound value counts as true: a number or anything else with a
    /// true Boolean value.
    static func truth(_ value: Any?) -> Bool {
        guard let value else { return false }
        if let number = value as? NSNumber { return number.boolValue }
        let object = value as AnyObject
        guard object.responds(to: NSSelectorFromString("boolValue")) else { return false }
        return (object.value(forKey: "boolValue") as? NSNumber)?.boolValue ?? false
    }

    /// Sets the bound value through the receiver's setter for the binding's
    /// name; a receiver with none (a menu item's "value", say) keeps what it
    /// has.
    private func assign(_ target: NSObject, _ value: Any?) {
        guard target.responds(to: NSSelectorFromString(BindingRules.setterName(for: name))) else { return }
        // Key-value coding unboxes scalar values for the setter.
        if value == nil, let scalar = Self.scalarDefault(target, name) {
            target.setValue(scalar, forKey: name)
        } else {
            target.setValue(value, forKey: name)
        }
    }

    /// Zero for a scalar setter given nil, which key-value coding would refuse.
    private static func scalarDefault(_ target: NSObject, _ key: String) -> Any? {
        guard let method = class_getInstanceMethod(Swift.type(of: target), NSSelectorFromString(BindingRules.setterName(for: key))),
              let encoding = method_copyArgumentType(method, 2) else { return nil }
        defer { free(encoding) }
        let first = encoding.pointee
        // "@" an object, "#" a class: nil is a value for them.
        return first == 0x40 || first == 0x23 ? nil : NSNumber(value: 0)
    }

    /// The binding's information: the observed object, the key path and the
    /// options, each option the receiver reports given a value.
    func info() -> [NSBindingInfoKey: Any] {
        var dictionary: [NSBindingInfoKey: Any] = [:]
        if let observed { dictionary[NSBindingInfoKey(rawValue: "NSObservedObject")] = observed }
        dictionary[NSBindingInfoKey(rawValue: "NSObservedKeyPath")] = keyPath
        var reported: [String: Any] = [:]
        if receiver is NSTextField, name == "value" {
            for (key, value) in BindingRules.textValueOptions {
                switch value {
                case .none: reported[key] = NSNull()
                case .flag(let flag): reported[key] = NSNumber(value: flag)
                case .text(let text): reported[key] = text
                @unknown default: reported[key] = NSNull()
                }
            }
        } else {
            for key in BindingRules.defaultOptionNames { reported[key] = NSNull() }
            reported["NSRaisesForNotApplicableKeys"] = NSNumber(value: true)
        }
        for (key, value) in options { reported[key] = value }
        dictionary[NSBindingInfoKey(rawValue: "NSOptions")] = reported
        return dictionary
    }
}

/// Goes when the object it is associated with does, and the object's
/// bindings with it.
final class BindingSet: NSObject {
    var bindings: [String: KeyValueBinding] = [:]

    deinit {
        for binding in bindings.values {
            binding.receiver = nil
            binding.stop()
        }
    }
}

/// Each receiver's bindings by name, kept with the receiver.
enum BindingTable {
    private static let key = UnsafeRawPointer(UnsafeMutableRawPointer.allocate(byteCount: 1, alignment: 1))

    private static func set(of receiver: NSObject, creating: Bool) -> BindingSet? {
        if let existing = objc_getAssociatedObject(receiver, key) as? BindingSet { return existing }
        guard creating else { return nil }
        let made = BindingSet()
        objc_setAssociatedObject(receiver, key, made, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        return made
    }

    /// The receiver's bindings by name.
    static func bindings(of receiver: NSObject) -> [String: KeyValueBinding] {
        set(of: receiver, creating: false)?.bindings ?? [:]
    }

    static func bind(_ receiver: NSObject, _ name: String, to observed: NSObject, keyPath: String, options: [String: Any]) {
        unbind(receiver, name)
        let binding = KeyValueBinding()
        binding.receiver = receiver
        binding.name = name
        binding.observed = observed
        binding.keyPath = keyPath
        binding.options = options
        set(of: receiver, creating: true)?.bindings[name] = binding
        binding.start()
    }

    static func unbind(_ receiver: NSObject, _ name: String) {
        guard let set = set(of: receiver, creating: false) else { return }
        set.bindings.removeValue(forKey: name)?.stop()
    }

    /// A control's value, changed by the user, to the object its "value" is
    /// bound to; `continuously` for a change that is not the last (text being
    /// typed), which only a binding that updates continuously takes.
    static func pushValue(of receiver: NSObject, continuously: Bool = false) {
        // The binding is the control's, or its cell's.
        var binding = bindings(of: receiver)["value"]
        if binding == nil, let cell = (receiver as? NSControl)?.cell { binding = bindings(of: cell)["value"] }
        guard let binding, !continuously || binding.updatesContinuously else { return }
        binding.push()
    }
}

/// The bindings an app exposed on classes, by class.
private enum ExposedBindings {
    nonisolated(unsafe) static var added: [ObjectIdentifier: [String]] = [:]

    static func names(for start: AnyClass) -> [String] {
        var names: [String] = []
        var current: AnyClass? = start
        while let cls = current {
            for name in (BindingRules.exposedByClass[NSStringFromClass(cls)] ?? []) + (added[ObjectIdentifier(cls)] ?? [])
            where !names.contains(name) {
                names.append(name)
            }
            current = class_getSuperclass(cls)
        }
        return names
    }
}

/// The bindings of NSObject's NSKeyValueBindingCreation category, which is
/// written in Objective-C (NSKeyValueBinding.m) and comes here by this
/// class's name.
@objc(_AppKitBindingSupport)
final class BindingSupport: NSObject {
    /// Lists the binding as available on the class and its subclasses.
    @objc(exposeBinding:onClass:) class func exposeBinding(_ binding: String, on cls: AnyClass) {
        let key = ObjectIdentifier(cls)
        if !(ExposedBindings.added[key] ?? []).contains(binding) {
            ExposedBindings.added[key, default: []].append(binding)
        }
    }

    /// The bindings the object's class lists, its superclasses' with them.
    @objc(exposedBindingsOf:) class func exposedBindings(of object: NSObject) -> [String] {
        ExposedBindings.names(for: Swift.type(of: object))
    }

    /// The class of the values an exposed binding takes.
    @objc(valueClassForBinding:of:) class func valueClass(forBinding binding: String, of object: NSObject) -> AnyClass? {
        guard exposedBindings(of: object).contains(binding),
              let name = BindingRules.valueClassName(forBinding: binding, textual: object is NSTextField) else { return nil }
        return NSClassFromString(name)
    }

    /// Binds the receiver's binding to the key path of the object.
    @objc(bind:of:toObject:withKeyPath:options:)
    class func bind(_ binding: String, of receiver: NSObject, to observable: NSObject, withKeyPath keyPath: String, options: [String: Any]?) {
        BindingTable.bind(receiver, binding, to: observable, keyPath: keyPath, options: options ?? [:])
    }

    /// Removes the binding; the receiver keeps its value.
    @objc(unbind:of:) class func unbind(_ binding: String, of receiver: NSObject) {
        BindingTable.unbind(receiver, binding)
    }

    /// What the binding is bound to, or nil.
    @objc(infoForBinding:of:) class func info(forBinding binding: String, of receiver: NSObject) -> [String: Any]? {
        guard let info = BindingTable.bindings(of: receiver)[binding]?.info() else { return nil }
        var plain: [String: Any] = [:]
        for (key, value) in info { plain[key.rawValue] = value }
        return plain
    }
}
#endif
