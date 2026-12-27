// The subscripts of NSDictionary and NSMutableDictionary with a Swift value
// as the key: it is bridged to the object that the dictionary has. Programs
// call them by Objective-C messages, whose names are what the compiler gives
// a program built against the SDK.

extension NSDictionary {
    /// The value of a key; nil when the dictionary has none.
    @objc open subscript(key: Any) -> Any? {
        @objc(__swift_objectForKeyedSubscript:)
        get { object(forKey: key) }
    }
}

extension NSMutableDictionary {
    /// The value of a key. Setting nil removes the key.
    ///
    /// The key is copied, as `setObject(_:forKey:)` copies one, so an object
    /// that can't be copied stops the program.
    @objc open override subscript(key: Any) -> Any? {
        @objc(__swift_objectForKeyedSubscript:)
        get { object(forKey: key) }
        @objc(__swift_setObject:forKeyedSubscript:)
        set {
            guard let newValue else { return removeObject(forKey: key) }
            setObject(newValue, forKey: key as AnyObject as! NSCopying)
        }
    }
}
