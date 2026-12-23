/// The names that a program has for objects of the registry, each with the number of times the program holds it.
///
/// Whatever a name is asked for twice is the same number both times, as it is for a port.
public final class ObjectNames<Object: AnyObject> {
    private var objects: [UInt32: (object: Object, count: UInt32)] = [:]
    private var names: [ObjectIdentifier: UInt32] = [:]
    // Far from the small numbers that a program's own ports have.
    private var last: UInt32 = 0x7F00_0003

    public init() {}

    /// The name of an object, held once more.
    public func name(for object: Object) -> UInt32 {
        if let name = names[ObjectIdentifier(object)] {
            objects[name]!.count += 1
            return name
        }
        last += 4
        objects[last] = (object, 1)
        names[ObjectIdentifier(object)] = last
        return last
    }

    public func object(_ name: UInt32) -> Object? { objects[name]?.object }
    public func count(_ name: UInt32) -> UInt32 { objects[name]?.count ?? 0 }

    /// Holds a name once more. False for one that is not known.
    public func retain(_ name: UInt32) -> Bool {
        guard objects[name] != nil else { return false }
        objects[name]!.count += 1
        return true
    }

    /// Lets go of a name once, which ends with the last time, and says whether it was known.
    public func release(_ name: UInt32) -> Bool {
        guard let entry = objects[name] else { return false }
        if entry.count > 1 {
            objects[name]!.count -= 1
        } else {
            objects[name] = nil
            names[ObjectIdentifier(entry.object)] = nil
        }
        return true
    }
}
