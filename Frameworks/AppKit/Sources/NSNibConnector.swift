#if os(macOS)
import Foundation

@objc @implementation
extension NSNibConnector {
    @nonobjc private weak var sourceObject: AnyObject?
    @nonobjc private weak var destinationObject: AnyObject?
    @nonobjc private var name = ""

    /// No objects, an empty label.
    @objc override init() { super.init() }

    /// Reads "NSSource", "NSDestination" and "NSLabel".
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        sourceObject = coder.decodeObject(forKey: "NSSource") as AnyObject?
        destinationObject = coder.decodeObject(forKey: "NSDestination") as AnyObject?
        name = coder.decodeObject(forKey: "NSLabel") as? String ?? ""
    }

    /// Writes "NSSource", "NSDestination" and "NSLabel".
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        coder.encode(sourceObject, forKey: "NSSource")
        coder.encode(destinationObject, forKey: "NSDestination")
        coder.encode(name, forKey: "NSLabel")
    }

    /// The source kept, weakly.
    @objc weak var source: AnyObject? {
        get { sourceObject }
        set { sourceObject = newValue }
    }

    /// The destination kept, weakly.
    @objc weak var destination: AnyObject? {
        get { destinationObject }
        set { destinationObject = newValue }
    }

    /// The label kept.
    @objc var label: String {
        get { name }
        set { name = newValue }
    }

    /// Replaces the source, the destination, or both, when they are the old object.
    @objc(replaceObject:withObject:) func replace(_ oldObject: Any, with newObject: Any) {
        let old = oldObject as AnyObject
        if sourceObject === old { sourceObject = newObject as AnyObject }
        if destinationObject === old { destinationObject = newObject as AnyObject }
    }

    /// Nothing to connect.
    @objc func establishConnection() {}
}

@objc @implementation
extension NSNibOutletConnector {
    /// Sets the outlet by key-value coding.
    @objc public override func establishConnection() {
        guard let source = source as? NSObject, !label.isEmpty else { return }
        source.setValue(destination, forKey: label)
    }
}

@objc @implementation
extension NSNibControlConnector {
    /// The destination becomes the source's target, and the label its action.
    // QUIRK: the action is set only when the destination is nil (the first
    // responder) or answers the label's selector; otherwise the source keeps
    // the action it had. The label is used as it is, with no colon added.
    // Observed on macOS 27.0.1 by establishing connectors from a button to
    // objects that do and do not answer the label. Pinned by
    // runNibAdditionTests.
    @objc public override func establishConnection() {
        guard let source = source as? NSObject else { return }
        if source.responds(to: #selector(setter: NSControl.target)) { source.setValue(destination, forKey: "target") }
        guard !label.isEmpty else { return }
        let action = NSSelectorFromString(label)
        if let destination = destination as? NSObject, !destination.responds(to: action) { return }
        let setter = #selector(setter: NSControl.action)
        guard source.responds(to: setter) else { return }
        typealias SetAction = @convention(c) (NSObject, Selector, Selector?) -> Void
        unsafeBitCast(source.method(for: setter), to: SetAction.self)(source, setter, action)
    }
}
#endif
