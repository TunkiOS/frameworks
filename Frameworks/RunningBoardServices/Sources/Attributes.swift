import Foundation
import RunningBoardServicesPrivate

@objc @implementation
extension RBSAttribute {
    override init() {
        Making.require("RBSAttribute")
        super.init()
    }

    @objc(copyWithZone:)
    func copy(with zone: NSZone?) -> Any { self }
}

@objc @implementation
extension RBSDomainAttribute {
    @objc(attributeWithDomain:name:)
    class func attribute(domain: String?, name: String?) -> Self { attribute(domain: domain, name: name, sourceEnvironment: nil) }
    @objc(attributeWithDomain:name:sourceEnvironment:)
    class func attribute(domain: String?, name: String?, sourceEnvironment: String?) -> Self {
        Making.isAllowed = true
        let attribute = RBSDomainAttribute()
        Making.isAllowed = false
        (attribute.domain, attribute.name, attribute.sourceEnvironment) = (domain, name, sourceEnvironment)
        return unsafeDowncast(attribute, to: self)
    }

    @objc var domain: String?
    @objc var name: String?
    @objc var sourceEnvironment: String?
    var fullyQualifiedName: String? {
        guard let domain else { return nil }
        guard let name else { raise(.invalidArgumentException, "*** -[NSString stringByAppendingPathExtension:]: nil argument") }
        // QUIRK: the name is joined as a path extension is, so that an empty name leaves the domain alone, and an empty domain
        // gives nil. Seen in what Apple's RBSDomainAttribute returns on macOS 27.0; Tests/main.m
        // pins it.
        return (domain as NSString).appendingPathExtension(name)
    }

    public override var description: String { attributeSummary(type: "RBSDomainAttribute", domain: domain, name: name, sourceEnvironment: sourceEnvironment) }
    public override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? RBSDomainAttribute else { return false }
        return other.domain == domain && other.name == name && other.sourceEnvironment == sourceEnvironment
    }
    // QUIRK: the hash is the exclusive or of the hashes of the three strings. Seen by calling `hash` on Apple's
    // RBSDomainAttribute on macOS 27.0; Tests/main.m pins it.
    public override var hash: Int { [domain, name, sourceEnvironment].reduce(0) { $0 ^ (($1 as NSString?)?.hash ?? 0) } }
}
