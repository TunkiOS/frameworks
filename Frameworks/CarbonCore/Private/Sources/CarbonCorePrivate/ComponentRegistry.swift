// The Component Manager's list of components, and the instances of them that are open: what is found first, and what is known of each.

/// What a component is, and what a program looks for; 0 is anything there.
public struct ComponentDescriptor: Equatable, Sendable {
    public var type: UInt32, subtype: UInt32, manufacturer: UInt32
    public var flags: UInt32, mask: UInt32

    public init(type: UInt32, subtype: UInt32, manufacturer: UInt32, flags: UInt32 = 0, mask: UInt32 = 0) {
        (self.type, self.subtype, self.manufacturer) = (type, subtype, manufacturer)
        (self.flags, self.mask) = (flags, mask)
    }

    /// Whether a component is one of those looked for; only the flags of the mask count.
    public func matches(_ component: ComponentDescriptor) -> Bool {
        (type == 0 || type == component.type) && (subtype == 0 || subtype == component.subtype) && (manufacturer == 0 || manufacturer == component.manufacturer)
            && flags & mask == component.flags & mask
    }

    fileprivate var order: (UInt32, UInt32, UInt32) { (type, subtype, manufacturer) }
}

public enum ComponentStatus {
    public static let invalidID: Int16 = -3000, hasInstances: Int16 = -3001, notCaptured: Int16 = -3002
    public static let notFound: Int16 = -2003, notThreadSafe: Int16 = -2098
    /// What a call to an instance that isn't one gives.
    public static let badInstance = Int32(bitPattern: 0x8000_8001)
    public static let badSelector = Int32(bitPattern: 0x8000_8002)
}

/// A file of resources by its path, in the resource fork or the data fork.
public struct ResourceFilePlace: Equatable, Sendable {
    public var path: String, isDataFork: Bool

    public init(path: String, isDataFork: Bool) {
        self.path = path
        self.isDataFork = isDataFork
    }
}

public struct ComponentRegistry: Sendable {

    public struct Component: Sendable {
        public var descriptor: ComponentDescriptor
        /// The address of the procedure that does the component's work.
        public var routine: UInt
        public var name: [UInt8], info: [UInt8], icon: [UInt8]
        public var context = 0
        /// The file its resources are in, and the function there that does its work, if it was registered from a file.
        public var resourceFile: ResourceFilePlace?
        public var function: String?
        public fileprivate(set) var isCaptured = false
        public var isThreadSafe: Bool { descriptor.flags & 1 << 28 != 0 }
    }

    public struct Instance: Sendable {
        public let component: UInt
        public var storage: UInt = 0
        public var error: Int16 = 0
    }

    private var components: [UInt: Component] = [:]
    public private(set) var instances: [UInt: Instance] = [:]
    /// The components in the order they are found.
    private var order: [UInt] = []
    private var nextNumber: UInt = 0x1_0004
    private var typeSeeds: [UInt32: Int32] = [:]
    /// Changes whenever the list does.
    public private(set) var seed: Int32 = 1

    public init() {}

    private mutating func newNumber() -> UInt {
        defer { nextNumber += 1 }
        return nextNumber
    }

    private mutating func noteChange(_ type: UInt32) {
        seed &+= 1
        typeSeeds[type, default: 0] &+= 1
    }

    public func seed(of type: UInt32) -> Int32 { typeSeeds[type] ?? 0 }

    // MARK: The list

    /// Among components of one kind, the newest is found first.
    private mutating func insert(_ number: UInt, _ descriptor: ComponentDescriptor) {
        let place = order.firstIndex { components[$0]!.descriptor.order >= descriptor.order } ?? order.count
        order.insert(number, at: place)
    }

    public mutating func register(_ descriptor: ComponentDescriptor, routine: UInt, name: [UInt8] = [], info: [UInt8] = [], icon: [UInt8] = [], afterExisting: Bool = false) -> UInt {
        let number = newNumber()
        if afterExisting { order.append(number) } else { insert(number, descriptor) }
        components[number] = Component(descriptor: descriptor, routine: routine, name: name, info: info, icon: icon)
        noteChange(descriptor.type)
        return number
    }

    /// Whether there is a component of the same type, subtype, manufacturer and flags.
    public func has(_ descriptor: ComponentDescriptor) -> Bool {
        components.values.contains { $0.descriptor.type == descriptor.type && $0.descriptor.subtype == descriptor.subtype
            && $0.descriptor.manufacturer == descriptor.manufacturer && $0.descriptor.flags == descriptor.flags }
    }

    /// The number of the component of a component's or an instance's number.
    public func component(_ number: UInt) -> UInt? { components[number] != nil ? number : instances[number]?.component }

    public subscript(_ number: UInt) -> Component? {
        get { component(number).flatMap { components[$0] } }
        set { if let number = component(number), let newValue { components[number] = newValue } }
    }

    public mutating func unregister(_ number: UInt) -> Int16 {
        guard let component = components[number] else { return ComponentStatus.invalidID }
        guard instanceCount(number) == 0 else { return ComponentStatus.hasInstances }
        components[number] = nil
        order.removeAll { $0 == number }
        noteChange(component.descriptor.type)
        return 0
    }

    /// The component after another, or the first, that is what is looked for. One that is captured isn't found.
    public func next(after number: UInt, _ wanted: ComponentDescriptor) -> UInt? {
        let start = order.firstIndex(of: number).map { $0 + 1 } ?? 0
        return order[start...].first { wanted.matches(components[$0]!.descriptor) }
    }

    public func count(_ wanted: ComponentDescriptor) -> Int { order.filter { wanted.matches(components[$0]!.descriptor) }.count }

    /// Which differences don't count when a component is to be found before those like it.
    public struct Differences: OptionSet, Sendable {
        public let rawValue: Int16
        public init(rawValue: Int16) { self.rawValue = rawValue }
        public static let flags = Differences(rawValue: 1), manufacturer = Differences(rawValue: 2), subtype = Differences(rawValue: 4)
    }

    /// Puts a component before the first of those like it.
    public mutating func setDefault(_ number: UInt, _ differences: Differences) -> Int16 {
        guard let descriptor = components[number]?.descriptor else { return ComponentStatus.invalidID }
        guard let old = order.firstIndex(of: number) else { return 0 }
        let first = order.firstIndex {
            let other = components[$0]!.descriptor
            return other.type == descriptor.type && (differences.contains(.subtype) || other.subtype == descriptor.subtype)
                && (differences.contains(.manufacturer) || other.manufacturer == descriptor.manufacturer) && (differences.contains(.flags) || other.flags == descriptor.flags)
        }
        guard let first, first < old else { return 0 }
        order.remove(at: old)
        order.insert(number, at: first)
        noteChange(descriptor.type)
        return 0
    }

    /// Hides a component, for the one that takes its place.
    public mutating func capture(_ number: UInt) -> Bool {
        guard let component = components[number], !component.isCaptured else { return false }
        components[number]!.isCaptured = true
        order.removeAll { $0 == number }
        noteChange(component.descriptor.type)
        return true
    }

    public mutating func uncapture(_ number: UInt) -> Int16 {
        guard let component = components[number] else { return ComponentStatus.invalidID }
        guard component.isCaptured else { return ComponentStatus.notCaptured }
        components[number]!.isCaptured = false
        insert(number, component.descriptor)
        noteChange(component.descriptor.type)
        return 0
    }

    // MARK: Instances

    public mutating func open(_ number: UInt) -> UInt? {
        guard let component = component(number) else { return nil }
        let instance = newNumber()
        instances[instance] = Instance(component: component)
        return instance
    }

    public mutating func close(_ instance: UInt) { instances[instance] = nil }

    public func instanceCount(_ number: UInt) -> Int {
        guard let component = component(number) else { return 0 }
        return instances.values.filter { $0.component == component }.count
    }

    public mutating func setStorage(_ storage: UInt, of instance: UInt) { instances[instance]?.storage = storage }
    public mutating func setError(_ error: Int16, of instance: UInt) { instances[instance]?.error = error }

    /// The last error of an instance, which is forgotten.
    public mutating func takeError(of instance: UInt) -> Int16 {
        guard let error = instances[instance]?.error else { return ComponentStatus.invalidID }
        instances[instance]!.error = 0
        return error
    }
}
