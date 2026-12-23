import Foundation

extension CAStateElement {
    /// A new element for what another one changed.
    @nonobjc fileprivate static func taking(back element: CAStateElement) -> Self {
        let inverse = (self as NSObject.Type).init() as! Self
        inverse.target = element.target
        inverse.source = element
        return inverse
    }
}

@objc @implementation
extension CAStateElement {
    weak var target: CALayer?
    var source: CAStateElement?
    var keyPath: String? { nil }
    var targetName: String? { target?.name }

    @objc(apply:) func apply(_ undo: CAState?) {}

    @objc(matches:) func matches(_ element: CAStateElement) -> Bool {
        type(of: element) == type(of: self) && element.target === target && element.keyPath == keyPath
    }

    @objc(copyWithZone:) func copy(with zone: NSZone? = nil) -> Any {
        let copy = (type(of: self) as NSObject.Type).init() as! CAStateElement
        copy.target = target
        copy.source = source
        return copy
    }
}

@objc @implementation
extension CAStateSetValue {
    public override init() { super.init() }

    public override var keyPath: String? {
        get { path }
        set { path = newValue }
    }
    @nonobjc private final var path: String?
    var value: Any?

    @objc(apply:) public override func apply(_ undo: CAState?) {
        guard let target, let path else { return }
        if let undo {
            let inverse = CAStateSetValue.taking(back: self)
            inverse.keyPath = path
            inverse.value = target.value(forKeyPath: path)
            undo.addElement(inverse)
        }
        target.setValue(value, forKeyPath: path)
    }

    @objc(copyWithZone:) public override func copy(with zone: NSZone? = nil) -> Any {
        let copy = super.copy(with: zone) as! CAStateSetValue
        copy.path = path
        copy.value = value
        return copy
    }
}

/// Removes an object from a target's array. It is the object that followed, and nil if the object wasn't there.
private func remove(_ object: Any, from target: CALayer, at path: String) -> (wasThere: Bool, next: Any?) {
    var objects = target.value(forKeyPath: path) as? [AnyObject] ?? []
    guard let index = objects.firstIndex(where: { $0 === object as AnyObject }) else { return (false, nil) }
    objects.remove(at: index)
    target.setValue(objects, forKeyPath: path)
    return (true, index < objects.count ? objects[index] : nil)
}

@objc @implementation
extension CAStateAddElement {
    public override init() { super.init() }

    public override var keyPath: String? {
        get { path }
        set { path = newValue }
    }
    @nonobjc private final var path: String?
    var object: Any?
    var beforeObject: Any?

    @objc(apply:) public override func apply(_ undo: CAState?) {
        guard let target, let path, let object else { return }
        var objects = target.value(forKeyPath: path) as? [AnyObject] ?? []
        let before = beforeObject.map { $0 as AnyObject }
        objects.insert(object as AnyObject, at: objects.firstIndex { $0 === before } ?? objects.count)
        target.setValue(objects, forKeyPath: path)
        guard let undo else { return }
        let inverse = CAStateRemoveElement.taking(back: self)
        inverse.keyPath = path
        inverse.object = object
        undo.addElement(inverse)
    }

    @objc(copyWithZone:) public override func copy(with zone: NSZone? = nil) -> Any {
        let copy = super.copy(with: zone) as! CAStateAddElement
        copy.path = path
        copy.object = object
        copy.beforeObject = beforeObject
        return copy
    }
}

@objc @implementation
extension CAStateRemoveElement {
    public override init() { super.init() }

    public override var keyPath: String? {
        get { path }
        set { path = newValue }
    }
    @nonobjc private final var path: String?
    var object: Any?

    @objc(apply:) public override func apply(_ undo: CAState?) {
        guard let target, let path, let object else { return }
        let (wasThere, next) = remove(object, from: target, at: path)
        guard wasThere, let undo else { return }
        let inverse = CAStateAddElement.taking(back: self)
        inverse.keyPath = path
        inverse.object = object
        inverse.beforeObject = next
        undo.addElement(inverse)
    }

    @objc(copyWithZone:) public override func copy(with zone: NSZone? = nil) -> Any {
        let copy = super.copy(with: zone) as! CAStateRemoveElement
        copy.path = path
        copy.object = object
        return copy
    }
}

@objc @implementation
extension CAState {
    var name: String?
    var basedOn: String?
    @nonobjc private final var enabledValue = true
    @objc(enabled) var isEnabled: Bool {
        @objc(isEnabled) get { enabledValue }
        set { enabledValue = newValue }
    }
    @nonobjc private final var initialValue = false
    @objc(initial) var isInitial: Bool {
        @objc(isInitial) get { initialValue }
        set { initialValue = newValue }
    }
    @nonobjc private final var lockedValue = false
    @objc(locked) var isLocked: Bool {
        @objc(isLocked) get { lockedValue }
        set { lockedValue = newValue }
    }
    var nextDelay: Double = .infinity
    var previousDelay: Double = .infinity
    var elements: [CAStateElement]?

    @objc(addElement:) func addElement(_ element: CAStateElement) { elements = (elements ?? []) + [element] }
    @objc(removeElement:) func removeElement(_ element: CAStateElement?) { elements?.removeAll { $0 === element } }

    /// The elements are copied as well.
    @objc(copyWithZone:) func copy(with zone: NSZone? = nil) -> Any {
        let copy = CAState()
        copy.name = name
        copy.basedOn = basedOn
        copy.isEnabled = isEnabled
        copy.isInitial = isInitial
        copy.isLocked = isLocked
        copy.nextDelay = nextDelay
        copy.previousDelay = previousDelay
        copy.elements = elements?.map { $0.copy() as! CAStateElement }
        return copy
    }
}
