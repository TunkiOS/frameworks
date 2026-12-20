import Foundation

// Remembered networks: the current profile class and the first generation's
// wireless and 802.1X profiles.

@objc @implementation
extension CWNetworkProfile {
    public required override init() { super.init() }

    fileprivate var nameBytes: NSData? = nil
    fileprivate var securityValue = 0

    var ssid: String? {
        guard let nameBytes else { return nil }
        return String(data: nameBytes as Data, encoding: .utf8)
    }
    var ssidData: Data? { nameBytes as Data? }
    var security: CWSecurity { CWSecurity(rawValue: securityValue) ?? .unknown }

    class func networkProfile() -> Self { Self() }

    @objc(initWithNetworkProfile:)
    init(networkProfile: CWNetworkProfile) {
        super.init()
        nameBytes = networkProfile.nameBytes
        securityValue = networkProfile.securityValue
    }

    @objc(networkProfileWithNetworkProfile:)
    class func networkProfile(with networkProfile: CWNetworkProfile) -> Self {
        let made = Self()
        made.nameBytes = networkProfile.nameBytes
        made.securityValue = networkProfile.securityValue
        return made
    }

    @objc(isEqualToNetworkProfile:)
    func isEqual(to networkProfile: CWNetworkProfile) -> Bool {
        securityValue == networkProfile.securityValue && (nameBytes as Data?) == (networkProfile.nameBytes as Data?)
    }

    public override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? CWNetworkProfile else { return false }
        return isEqual(to: other)
    }

    public override var hash: Int { (nameBytes as Data?).hashValue ^ securityValue }

    @objc(copyWithZone:)
    func copy(with zone: NSZone?) -> Any { CWNetworkProfile(networkProfile: self) }

    @objc(mutableCopyWithZone:)
    func mutableCopy(with zone: NSZone?) -> Any { CWMutableNetworkProfile(networkProfile: self) }

    class var supportsSecureCoding: Bool { true }

    @objc(encodeWithCoder:)
    func encode(with coder: NSCoder) {
        if let nameBytes { coder.encode(nameBytes, forKey: "ssidData") }
        coder.encode(securityValue, forKey: "security")
    }

    @objc(initWithCoder:)
    required public init?(coder: NSCoder) {
        super.init()
        nameBytes = coder.decodeObject(of: NSData.self, forKey: "ssidData")
        securityValue = coder.decodeInteger(forKey: "security")
    }
}

extension CWNetworkProfile {
    /// Replaces the stored name; used by the mutable subclass in this file's pair.
    @nonobjc fileprivate func storeName(_ data: Data?) { nameBytes = data as NSData? }
    @nonobjc fileprivate func storeSecurity(_ value: Int) { securityValue = value }
    @nonobjc convenience init(name: String, security: CWSecurity) {
        self.init()
        nameBytes = Data(name.utf8) as NSData
        securityValue = security.rawValue
    }
}

@objc @implementation
extension CWMutableNetworkProfile {
    public required override init() { super.init() }

    @objc(initWithCoder:)
    required public init?(coder: NSCoder) { super.init(coder: coder) }

    @objc(initWithNetworkProfile:)
    public override init(networkProfile: CWNetworkProfile) { super.init(networkProfile: networkProfile) }

    public override var ssidData: Data? {
        get { super.ssidData }
        set { storeName(newValue) }
    }

    public override var security: CWSecurity {
        get { super.security }
        set { storeSecurity(newValue.rawValue) }
    }
}

@objc @implementation
extension CWWirelessProfile {
    public required override init() { super.init() }

    fileprivate var networkName: NSString? = nil
    fileprivate var modeValue: NSNumber? = nil
    fileprivate var secret: NSString? = nil
    fileprivate var enterprise: CW8021XProfile? = nil

    var ssid: String? {
        get { networkName as String? }
        set { networkName = newValue as NSString? }
    }
    var securityMode: NSNumber? {
        get { modeValue }
        set { modeValue = newValue?.copy() as? NSNumber }
    }
    var passphrase: String? {
        get { secret as String? }
        set { secret = newValue as NSString? }
    }
    var user8021XProfile: CW8021XProfile? {
        get { enterprise }
        set { enterprise = newValue?.copy() as? CW8021XProfile }
    }

    class func profile() -> Self { Self() }

    @objc(isEqualToProfile:)
    func isEqual(to profile: CWWirelessProfile) -> Bool {
        networkName == profile.networkName && modeValue == profile.modeValue && secret == profile.secret
            && (enterprise == nil && profile.enterprise == nil || enterprise?.isEqual(to: profile.enterprise ?? CW8021XProfile()) == true)
    }

    public override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? CWWirelessProfile else { return false }
        return isEqual(to: other)
    }

    public override var hash: Int { (networkName?.hash ?? 0) ^ (modeValue?.hash ?? 0) }

    @objc(copyWithZone:)
    func copy(with zone: NSZone?) -> Any {
        let copy = CWWirelessProfile()
        copy.networkName = networkName
        copy.modeValue = modeValue
        copy.secret = secret
        copy.enterprise = enterprise
        return copy
    }

    class var supportsSecureCoding: Bool { true }

    @objc(encodeWithCoder:)
    func encode(with coder: NSCoder) {
        if let networkName { coder.encode(networkName, forKey: "ssid") }
        if let modeValue { coder.encode(modeValue, forKey: "securityMode") }
        if let secret { coder.encode(secret, forKey: "passphrase") }
        if let enterprise { coder.encode(enterprise, forKey: "user8021XProfile") }
    }

    @objc(initWithCoder:)
    required public init?(coder: NSCoder) {
        super.init()
        networkName = coder.decodeObject(of: NSString.self, forKey: "ssid")
        modeValue = coder.decodeObject(of: NSNumber.self, forKey: "securityMode")
        secret = coder.decodeObject(of: NSString.self, forKey: "passphrase")
        enterprise = coder.decodeObject(of: CW8021XProfile.self, forKey: "user8021XProfile")
    }
}

@objc @implementation
extension CW8021XProfile {
    public required override init() { super.init() }

    fileprivate var displayName: NSString? = nil
    fileprivate var networkName: NSString? = nil
    fileprivate var account: NSString? = nil
    fileprivate var secret: NSString? = nil
    fileprivate var asks = false

    var userDefinedName: String? {
        get { displayName as String? }
        set { displayName = newValue as NSString? }
    }
    var ssid: String? {
        get { networkName as String? }
        set { networkName = newValue as NSString? }
    }
    var username: String? {
        get { account as String? }
        set { account = newValue as NSString? }
    }
    var password: String? {
        get { secret as String? }
        set { secret = newValue as NSString? }
    }
    var alwaysPromptForPassword: Bool {
        get { asks }
        set { asks = newValue }
    }

    class func profile() -> Self { Self() }

    class func allUser8021XProfiles() -> [CW8021XProfile] { [] }

    @objc(isEqualToProfile:)
    func isEqual(to profile: CW8021XProfile) -> Bool {
        displayName == profile.displayName && networkName == profile.networkName && account == profile.account
            && secret == profile.secret && asks == profile.asks
    }

    public override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? CW8021XProfile else { return false }
        return isEqual(to: other)
    }

    public override var hash: Int { (networkName?.hash ?? 0) ^ (account?.hash ?? 0) }

    @objc(copyWithZone:)
    func copy(with zone: NSZone?) -> Any {
        let copy = CW8021XProfile()
        copy.displayName = displayName
        copy.networkName = networkName
        copy.account = account
        copy.secret = secret
        copy.asks = asks
        return copy
    }

    class var supportsSecureCoding: Bool { true }

    @objc(encodeWithCoder:)
    func encode(with coder: NSCoder) {
        if let displayName { coder.encode(displayName, forKey: "userDefinedName") }
        if let networkName { coder.encode(networkName, forKey: "ssid") }
        if let account { coder.encode(account, forKey: "username") }
        if let secret { coder.encode(secret, forKey: "password") }
        coder.encode(asks, forKey: "alwaysPromptForPassword")
    }

    @objc(initWithCoder:)
    required public init?(coder: NSCoder) {
        super.init()
        displayName = coder.decodeObject(of: NSString.self, forKey: "userDefinedName")
        networkName = coder.decodeObject(of: NSString.self, forKey: "ssid")
        account = coder.decodeObject(of: NSString.self, forKey: "username")
        secret = coder.decodeObject(of: NSString.self, forKey: "password")
        asks = coder.decodeBool(forKey: "alwaysPromptForPassword")
    }
}
