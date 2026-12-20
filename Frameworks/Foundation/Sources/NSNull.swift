import ObjectiveC

private let nullObject = class_createInstance(NSNull.self, 0) as! NSNull

@objc @implementation
extension NSNull {
    @objc(null) class func null() -> NSNull { nullObject }
    @objc class var supportsSecureCoding: Bool { true }
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any { self }
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {}
    @objc(initWithCoder:) public required convenience init?(coder: NSCoder) { self.init() }
    @objc public override func isEqual(_ object: Any?) -> Bool { object is NSNull }
    @objc public override var hash: Int { 1984 }
    @objc(description) private func nullDescription() -> AnyObject? {
        makeNSString("<null>").map { Unmanaged<AnyObject>.fromOpaque($0).takeUnretainedValue() }
    }
}
