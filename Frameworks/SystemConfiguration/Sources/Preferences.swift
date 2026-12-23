import Foundation
import SystemConfigurationPrivate

/// A program's copy of a file of preferences: the object behind an `SCPreferencesRef`.
final class Preferences: ConfigurationObject {
    override class var type: CFTypeID { ObjectType.preferences }

    private let name: String, identifier: String?
    private let lock = NSRecursiveLock()
    private var loaded: PreferenceTree?, signature = Data(count: 40)
    private var lent: [String: (value: StoreValue, object: AnyObject)] = [:]
    // Nobody can change the files through this library, so that there is nothing to call the program for.
    private var context: ProgramContext?
    let schedule = Schedule()

    init(name: String, identifier: String?) {
        (self.name, self.identifier) = (name, identifier)
        super.init()
        load()
    }

    static func path(for identifier: String?) -> String {
        let identifier = identifier ?? "preferences.plist"
        return identifier.hasPrefix("/") ? identifier : "/Library/Preferences/SystemConfiguration/\(identifier)"
    }
    private var path: String { Self.path(for: identifier) }

    @discardableResult private func load() -> PreferenceTree {
        var information = stat()
        let isThere = stat(path, &information) == 0
        // Which file it is, and which state of it.
        let marks = isThere ? [Int(information.st_dev), Int(information.st_ino), information.st_mtimespec.tv_sec, information.st_mtimespec.tv_nsec, Int(information.st_size)] : [0, 0, 0, 0, 0]
        signature = marks.withUnsafeBytes { Data($0) }
        let tree: PreferenceTree
        if identifier == nil {
            tree = NetworkReader.preferences(NetworkReader.interfaces())
        } else {
            if !isThere { lastStatus = Status.noConfigurationFile.rawValue }
            tree = PreferenceTree(NSDictionary(contentsOfFile: path).map(StoreDictionary.init) ?? [:])
        }
        loaded = tree
        return tree
    }

    /// Forgets the program's changes, and reads the file again.
    func synchronize() { lock.withLock { _ = load() } }

    func read<Result>(_ body: (PreferenceTree) throws -> Result) rethrows -> Result { try lock.withLock { try body(loaded ?? load()) } }
    func change<Result>(_ body: (inout PreferenceTree) throws -> Result) rethrows -> Result {
        try lock.withLock {
            // What fails leaves everything as it was.
            var tree = loaded ?? load()
            let result = try body(&tree)
            loaded = tree
            return result
        }
    }

    /// An object that these preferences keep, until another one is given out under the same name.
    func lend(_ value: StoreValue, as name: String) -> Unmanaged<AnyObject>? {
        lock.withLock {
            if let lent = lent[name], lent.value == value { return borrowed(lent.object) }
            let object = value.object
            lent[name] = (value, object)
            return borrowed(object)
        }
    }

    func lendSignature() -> Unmanaged<AnyObject>? { lock.withLock { lend(.object(signature as NSData), as: "signature") } }
    func setContext(_ context: ProgramContext?) { lock.withLock { self.context = context } }
    func changeSchedule(_ body: (Schedule) throws -> Void) throws { try lock.withLock { try body(schedule) } }

    override var description: String { "<SCPreferences \(Unmanaged.passUnretained(self).toOpaque())> {name = \(name), path = \(path)}" }
}

func preferences(_ reference: AnyObject?) throws -> Preferences {
    guard let preferences = reference as? Preferences else { throw Failure(.noPreferencesSession) }
    return preferences
}
private func string(_ object: AnyObject?) throws -> String {
    guard let string = object as? String else { throw Failure(.invalidArgument) }
    return string
}

@_cdecl("SCPreferencesCreate")
public func preferencesCreate(_ allocator: CFAllocator?, _ name: CFString?, _ identifier: CFString?) -> Unmanaged<AnyObject>? {
    owned(attempt {
        guard let name else { throw Failure(.invalidArgument) }
        return Preferences(name: name as String, identifier: identifier as String?)
    })
}

// An authorization would allow changes to be written, which this library doesn't do.
@_cdecl("SCPreferencesCreateWithAuthorization")
public func preferencesCreate(_ allocator: CFAllocator?, _ name: CFString?, _ identifier: CFString?, _ authorization: OpaquePointer?) -> Unmanaged<AnyObject>? {
    preferencesCreate(allocator, name, identifier)
}

@_cdecl("SCPreferencesSynchronize") public func preferencesSynchronize(_ reference: AnyObject?) { _ = succeeds { try preferences(reference).synchronize() } }
@_cdecl("SCPreferencesGetSignature") public func preferencesSignature(_ reference: AnyObject?) -> Unmanaged<AnyObject>? { attempt { try preferences(reference).lendSignature() } ?? nil }

// MARK: The file, which only the system can change

private func refuse(_ reference: AnyObject?, _ status: Status) -> Bool {
    succeeds {
        _ = try preferences(reference)
        throw Failure(status)
    }
}
@_cdecl("SCPreferencesLock") public func preferencesLock(_ reference: AnyObject?, _ wait: Bool) -> Bool { refuse(reference, .accessError) }
@_cdecl("SCPreferencesUnlock") public func preferencesUnlock(_ reference: AnyObject?) -> Bool { refuse(reference, .needsLock) }
@_cdecl("SCPreferencesCommitChanges") public func preferencesCommit(_ reference: AnyObject?) -> Bool { refuse(reference, .accessError) }
@_cdecl("SCPreferencesApplyChanges") public func preferencesApply(_ reference: AnyObject?) -> Bool { refuse(reference, .accessError) }

// MARK: Values

@_cdecl("SCPreferencesCopyKeyList")
public func preferencesCopyKeys(_ reference: AnyObject?) -> Unmanaged<AnyObject>? { owned(attempt { try preferences(reference).read { $0.root.keys.sorted() as NSArray } }) }

@_cdecl("SCPreferencesGetValue")
public func preferencesValue(_ reference: AnyObject?, _ key: AnyObject?) -> Unmanaged<AnyObject>? {
    attempt {
        let preferences = try preferences(reference), key = try string(key)
        guard let value = preferences.read({ $0.root[key] }) else { throw Failure(.noKey) }
        return preferences.lend(value, as: "value " + key)
    } ?? nil
}

private func put(_ reference: AnyObject?, _ key: AnyObject?, _ value: AnyObject?, isNew: Bool) -> Bool {
    succeeds {
        let key = try string(key)
        guard let value else { throw Failure(.invalidArgument) }
        try preferences(reference).change {
            if isNew, $0.root[key] != nil { throw Failure(.keyExists) }
            $0.root[key] = StoreValue(value)
        }
    }
}
@_cdecl("SCPreferencesAddValue") public func preferencesAdd(_ reference: AnyObject?, _ key: AnyObject?, _ value: AnyObject?) -> Bool { put(reference, key, value, isNew: true) }
@_cdecl("SCPreferencesSetValue") public func preferencesSet(_ reference: AnyObject?, _ key: AnyObject?, _ value: AnyObject?) -> Bool { put(reference, key, value, isNew: false) }

@_cdecl("SCPreferencesRemoveValue")
public func preferencesRemove(_ reference: AnyObject?, _ key: AnyObject?) -> Bool {
    succeeds {
        let key = try string(key)
        try preferences(reference).change { if $0.root.removeValue(forKey: key) == nil { throw Failure(.noKey) } }
    }
}

// MARK: Notifications

@_cdecl("SCPreferencesSetCallback")
public func preferencesSetCallback(_ reference: AnyObject?, _ callback: UnsafeRawPointer?, _ context: UnsafeRawPointer?) -> Bool {
    succeeds {
        let preferences = try preferences(reference)
        preferences.setContext(nil)
        if callback != nil { preferences.setContext(ProgramContext(context)) }
    }
}

@_cdecl("SCPreferencesScheduleWithRunLoop")
public func preferencesSchedule(_ reference: AnyObject?, _ loop: CFRunLoop, _ mode: CFString) -> Bool { succeeds { try preferences(reference).changeSchedule { try $0.add(loop, mode) } } }
@_cdecl("SCPreferencesUnscheduleFromRunLoop")
public func preferencesUnschedule(_ reference: AnyObject?, _ loop: CFRunLoop, _ mode: CFString) -> Bool { succeeds { try preferences(reference).changeSchedule { try $0.remove(loop, mode) } } }
@_cdecl("SCPreferencesSetDispatchQueue")
public func preferencesSetQueue(_ reference: AnyObject?, _ queue: DispatchQueue?) -> Bool { succeeds { try preferences(reference).changeSchedule { try $0.use(queue) } } }

// MARK: Paths

@_cdecl("SCPreferencesPathGetValue")
public func pathValue(_ reference: AnyObject?, _ path: AnyObject?) -> Unmanaged<AnyObject>? {
    attempt {
        let preferences = try preferences(reference), path = try string(path)
        return preferences.lend(.dictionary(try preferences.read { try $0.value(at: path) }), as: "path " + path)
    } ?? nil
}

@_cdecl("SCPreferencesPathGetLink")
public func pathLink(_ reference: AnyObject?, _ path: AnyObject?) -> Unmanaged<AnyObject>? {
    attempt {
        let preferences = try preferences(reference), path = try string(path)
        return preferences.lend(.string(try preferences.read { try $0.link(at: path) }), as: "link " + path)
    } ?? nil
}

@_cdecl("SCPreferencesPathSetValue")
public func pathSetValue(_ reference: AnyObject?, _ path: AnyObject?, _ value: AnyObject?) -> Bool {
    succeeds {
        let path = try string(path)
        guard let value = value as? NSDictionary else { throw Failure(.invalidArgument) }
        try preferences(reference).change { try $0.set(StoreDictionary(value), at: path) }
    }
}

@_cdecl("SCPreferencesPathSetLink")
public func pathSetLink(_ reference: AnyObject?, _ path: AnyObject?, _ link: AnyObject?) -> Bool {
    succeeds {
        let path = try string(path), link = try string(link)
        try preferences(reference).change { try $0.setLink(link, at: path) }
    }
}

@_cdecl("SCPreferencesPathRemoveValue")
public func pathRemove(_ reference: AnyObject?, _ path: AnyObject?) -> Bool {
    succeeds {
        let path = try string(path)
        try preferences(reference).change { try $0.remove(at: path) }
    }
}

@_cdecl("SCPreferencesPathCreateUniqueChild")
public func pathCreateChild(_ reference: AnyObject?, _ path: AnyObject?) -> Unmanaged<AnyObject>? {
    owned(attempt {
        let path = try string(path)
        return try preferences(reference).change { try $0.addChild(UUID().uuidString, at: path) } as NSString
    })
}

// MARK: Names of the machine

@_cdecl("SCPreferencesSetComputerName")
public func preferencesSetComputerName(_ reference: AnyObject?, _ name: CFString?, _ encoding: UInt32) -> Bool {
    succeeds { try preferences(reference).change { try $0.setComputerName(name as String?, encoding: encoding) } }
}

@_cdecl("SCPreferencesSetLocalHostName")
public func preferencesSetLocalHostName(_ reference: AnyObject?, _ name: CFString?) -> Bool {
    succeeds { try preferences(reference).change { try $0.setLocalHostName(name as String?) } }
}
