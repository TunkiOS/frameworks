// Codable values in keyed archives, NSCoder's decoding of the classes asked for
// and its methods that throw, and archives whose contents are checked.

/// What a property list is made of.
private let propertyListClasses: [AnyClass] = [NSArray.self, NSDictionary.self, NSString.self, NSNumber.self, NSData.self, NSDate.self]

/// Classes as the Objective-C methods take them.
func classSet(of classes: [AnyClass]) -> Set<AnyHashable> {
    NSSet(array: classes) as! Set<AnyHashable>
}

// MARK: - Codable values

@available(macOS 10.11, iOS 9.0, watchOS 2.0, tvOS 9.0, *)
extension NSKeyedArchiver {
    /// Encodes a value as the property list it encodes itself to.
    @nonobjc
    public func encodeEncodable<T: Encodable>(_ value: T, forKey key: String) throws {
        let encoder = PropertyListEncoder()
        encoder.outputFormat = .binary
        var writer = _BPlistEncodingFormat.Writer()
        let data = try writer.serializePlist(encoder.encodeToTopLevelContainerBPlist(value))
        encode(try PropertyListSerialization.propertyList(from: data, options: [], format: nil), forKey: key)
    }
}

@available(macOS 10.11, iOS 9.0, watchOS 2.0, tvOS 9.0, *)
extension NSKeyedUnarchiver {
    /// Decodes a value encoded with encodeEncodable; nil when there is none.
    /// If it can't be made of what is there, decoding fails as the decoding
    /// failure policy says.
    @nonobjc
    public func decodeDecodable<T: Decodable>(_ type: T.Type, forKey key: String) -> T? {
        try? decodeObject(of: propertyListClasses, forKey: key).map { try value(type, from: $0) }
    }

    /// The same, and throws the error too, also one from before.
    ///
    /// QUIRK: an error of the archive is cleared once it is thrown, one of the
    /// value's own decoding is not. Seen by calling it on macOS 27.0.1; pinned
    /// by Tests/KeyedCoding.swift.
    @nonobjc
    public func decodeTopLevelDecodable<T: Decodable>(_ type: T.Type, forKey key: String) throws -> T? {
        try decodeTopLevelObject(of: propertyListClasses, forKey: key).map { try value(type, from: $0) }
    }

    /// The value that a property list is of.
    private func value<T: Decodable>(_ type: T.Type, from list: Any) throws -> T {
        do {
            let data = try PropertyListSerialization.data(fromPropertyList: list, format: .binary, options: 0)
            return try PropertyListDecoder().decode(type, from: data)
        } catch {
            failWithError(error)
            throw error
        }
    }
}

// MARK: - Objects of the classes asked for

/// NSCoder's methods that the SDK gives no Swift names. Those with an error
/// report one that decoding has failed with before, too, and clear it.
@objc private protocol ObjectDecoder {
    @objc(decodeObjectOfClass:forKey:)
    func object(of cls: AnyClass, forKey key: String) -> Any?
    @objc(decodeTopLevelObjectAndReturnError:)
    func nextObject(error: NSErrorPointer) -> Any?
    @objc(decodeTopLevelObjectForKey:error:)
    func object(forKey key: String, error: NSErrorPointer) -> Any?
    @objc(decodeTopLevelObjectOfClass:forKey:error:)
    func object(of cls: AnyClass, forKey key: String, error: NSErrorPointer) -> Any?
    @objc(decodeTopLevelObjectOfClasses:forKey:error:)
    func object(of classes: NSSet?, forKey key: String, error: NSErrorPointer) -> Any?
}

// The classes go to the coder: under secure coding they are the ones that it
// decodes.
@available(macOS 10.10, iOS 8.0, watchOS 2.0, tvOS 9.0, *)
extension NSCoder {
    private var decoder: any ObjectDecoder { unsafeBitCast(self, to: (any ObjectDecoder).self) }

    /// Decodes an object of the class, or nil if the object isn't one.
    public func decodeObject<DecodedObjectType>(of cls: DecodedObjectType.Type, forKey key: String) -> DecodedObjectType?
    where DecodedObjectType: NSObject, DecodedObjectType: NSCoding {
        decoder.object(of: cls, forKey: key) as? DecodedObjectType
    }

    /// Decodes an object of one of the classes.
    ///
    /// QUIRK: without secure coding an object of any class is given, and with
    /// it still a string or a number. Seen by calling it on macOS 27.0.1;
    /// pinned by Tests/KeyedCoding.swift.
    @nonobjc
    public func decodeObject(of classes: [AnyClass]?, forKey key: String) -> Any? {
        __decodeObject(ofClasses: classes.map(classSet), forKey: key)
    }
}

// MARK: - Decoding that throws

@available(macOS 10.11, iOS 9.0, watchOS 2.0, tvOS 9.0, *)
extension NSCoder {
    /// Decodes with one of those methods, and throws the error it reports.
    ///
    /// QUIRK: an error whose code is that of a value not found isn't thrown, but
    /// gives nil, whatever its domain and also when it is one from before. Seen
    /// by calling them on macOS 27.0.1; pinned by Tests/KeyedCoding.swift.
    private func decoding(_ decode: (any ObjectDecoder, NSErrorPointer) -> Any?) throws -> Any? {
        var error: NSError?
        let object = decode(decoder, &error)
        if object == nil, let error, error.code != CocoaError.Code.coderValueNotFound.rawValue { throw error }
        return object
    }

    /// Decodes the next object, and throws if that fails or decoding has failed
    /// before.
    @nonobjc
    public func decodeTopLevelObject() throws -> Any? {
        try decoding { $0.nextObject(error: $1) }
    }

    /// Decodes the object of a key, and throws if that fails or decoding has
    /// failed before.
    @nonobjc
    public func decodeTopLevelObject(forKey key: String) throws -> Any? {
        try decoding { $0.object(forKey: key, error: $1) }
    }

    /// Decodes an object of the class, and throws if that fails or decoding has
    /// failed before; nil if the object isn't one.
    public func decodeTopLevelObject<DecodedObjectType>(of cls: DecodedObjectType.Type, forKey key: String) throws -> DecodedObjectType?
    where DecodedObjectType: NSObject, DecodedObjectType: NSCoding {
        try decoding { $0.object(of: cls, forKey: key, error: $1) } as? DecodedObjectType
    }

    /// Decodes an object of one of the classes, and throws if that fails or
    /// decoding has failed before.
    @nonobjc
    public func decodeTopLevelObject(of classes: [AnyClass]?, forKey key: String) throws -> Any? {
        try decoding { $0.object(of: classes.map { NSSet(array: $0) }, forKey: key, error: $1) }
    }

    /// Decodes a dictionary whose keys and values are of the classes. One
    /// with others is a decoding failure.
    @available(macOS 11.0, iOS 14.0, watchOS 7.0, tvOS 14.0, *)
    @nonobjc
    public func decodeDictionary<DecodedKey, DecodedObject>(withKeyClass keyClass: DecodedKey.Type, objectClass: DecodedObject.Type, forKey key: String) -> [DecodedKey: DecodedObject]?
    where DecodedKey: NSObject, DecodedKey: NSCopying, DecodedKey: NSSecureCoding, DecodedObject: NSObject, DecodedObject: NSSecureCoding {
        decodeDictionary(withKeysOfClasses: [keyClass], objectsOfClasses: [objectClass], forKey: key) as? [DecodedKey: DecodedObject]
    }

    /// Decodes a dictionary whose keys and values are each of one of the
    /// classes for them. One with others is a decoding failure.
    @available(macOS 11.0, iOS 14.0, watchOS 7.0, tvOS 14.0, *)
    @nonobjc
    public func decodeDictionary(withKeysOfClasses keyClasses: [AnyClass], objectsOfClasses objectClasses: [AnyClass], forKey key: String) -> [AnyHashable: Any]? {
        guard let dictionary = __decodeObject(ofClasses: classSet(of: [NSDictionary.self] + keyClasses + objectClasses), forKey: key) as? NSDictionary else { return nil }
        guard dictionary.allKeys.allSatisfy({ isObject($0, of: keyClasses) }),
              dictionary.allValues.allSatisfy({ isObject($0, of: objectClasses) }) else {
            failWithError(CocoaError(.coderReadCorrupt, userInfo: [NSDebugDescriptionErrorKey: "The dictionary for \(key) has keys or values of other classes."]))
            return nil
        }
        return dictionary as? [AnyHashable: Any]
    }
}

/// Whether an object is of one of the classes.
private func isObject(_ object: Any, of classes: [AnyClass]) -> Bool {
    let object = object as AnyObject
    return classes.contains { object.isKind(of: $0) }
}

// MARK: - Archives

@available(macOS 10.11, iOS 9.0, watchOS 2.0, tvOS 9.0, *)
extension NSKeyedUnarchiver {
    /// Decodes an archive's root object with a closure that names the classes
    /// it may have, and throws if that fails. Secure coding is on.
    private static func root<T>(of data: Data, _ decode: (NSKeyedUnarchiver) -> T?) throws -> T? {
        let unarchiver = try NSKeyedUnarchiver(forReadingFrom: data)
        defer { unarchiver.finishDecoding() }
        let object = decode(unarchiver)
        if let error = unarchiver.error { throw error }
        return object
    }

    /// Decodes an archive's root object, which must be of the class; nil for a
    /// string or a number when another class is asked for.
    @nonobjc
    public static func unarchivedObject<DecodedObjectType>(ofClass cls: DecodedObjectType.Type, from data: Data) throws -> DecodedObjectType?
    where DecodedObjectType: NSObject, DecodedObjectType: NSCoding {
        try root(of: data) { $0.decodeObject(of: cls, forKey: NSKeyedArchiveRootObjectKey) }
    }

    /// Decodes an archive's root object, which must be of one of the classes, or
    /// a string or a number.
    @nonobjc
    public static func unarchivedObject(ofClasses classes: [AnyClass], from data: Data) throws -> Any? {
        try root(of: data) { $0.decodeObject(of: classes, forKey: NSKeyedArchiveRootObjectKey) }
    }
}

@available(macOS 11.0, iOS 14.0, watchOS 7.0, tvOS 14.0, *)
extension NSKeyedUnarchiver {
    /// Decodes an archive of an array of objects of the class; nil if some
    /// aren't.
    @nonobjc
    public static func unarchivedArrayOfObjects<DecodedObject>(ofClass cls: DecodedObject.Type, from data: Data) throws -> [DecodedObject]?
    where DecodedObject: NSObject, DecodedObject: NSSecureCoding {
        try root(of: data) { $0.decodeArrayOfObjects(ofClass: cls, forKey: NSKeyedArchiveRootObjectKey) }
    }

    /// Decodes an archive of an array of objects, each of one of the classes.
    @nonobjc
    public static func unarchivedArrayOfObjects(ofClasses classes: [AnyClass], from data: Data) throws -> [Any]? {
        try root(of: data) { $0.decodeArrayOfObjects(ofClasses: classes, forKey: NSKeyedArchiveRootObjectKey) }
    }

    /// Decodes an archive of a dictionary whose keys and values are of the
    /// classes.
    @nonobjc
    public static func unarchivedDictionary<DecodedKey, DecodedObject>(ofKeyClass keyClass: DecodedKey.Type, objectClass: DecodedObject.Type, from data: Data) throws -> [DecodedKey: DecodedObject]?
    where DecodedKey: NSObject, DecodedKey: NSCopying, DecodedKey: NSSecureCoding, DecodedObject: NSObject, DecodedObject: NSSecureCoding {
        try root(of: data) {
            $0.decodeDictionary(withKeyClass: keyClass, objectClass: objectClass, forKey: NSKeyedArchiveRootObjectKey)
        }
    }

    /// Decodes an archive of a dictionary whose keys and values are each of
    /// one of the classes for them.
    @nonobjc
    public static func unarchivedDictionary(keysOfClasses keyClasses: [AnyClass], objectsOfClasses objectClasses: [AnyClass], from data: Data) throws -> [AnyHashable: Any]? {
        try root(of: data) {
            $0.decodeDictionary(withKeysOfClasses: keyClasses, objectsOfClasses: objectClasses, forKey: NSKeyedArchiveRootObjectKey)
        }
    }
}
