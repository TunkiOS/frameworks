import Foundation

// An interface's configuration. This implementation keeps the settings in
// the object only: the platform has no store for remembered networks, so a
// configuration read from an interface is empty and committing one is
// refused.

@objc @implementation
extension CWConfiguration {
    public required override init() { super.init() }

    fileprivate var profiles = NSOrderedSet()
    fileprivate var joinNeedsAdmin = false
    fileprivate var powerNeedsAdmin = false
    fileprivate var ibssNeedsAdmin = false
    fileprivate var remembers = true
    fileprivate var logoutDisconnects = false
    fileprivate var legacyRemembered = NSSet()
    fileprivate var legacyPreferred = NSArray()

    var networkProfiles: NSOrderedSet { profiles }
    var requireAdministratorForAssociation: Bool { joinNeedsAdmin }
    var requireAdministratorForPower: Bool { powerNeedsAdmin }
    var requireAdministratorForIBSSMode: Bool { ibssNeedsAdmin }
    var rememberJoinedNetworks: Bool { remembers }

    class func configuration() -> Self { Self() }

    @objc(initWithConfiguration:)
    init(configuration: CWConfiguration) {
        super.init()
        copySettings(from: configuration)
    }

    fileprivate func copySettings(from configuration: CWConfiguration) {
        profiles = configuration.profiles
        joinNeedsAdmin = configuration.joinNeedsAdmin
        powerNeedsAdmin = configuration.powerNeedsAdmin
        ibssNeedsAdmin = configuration.ibssNeedsAdmin
        remembers = configuration.remembers
        logoutDisconnects = configuration.logoutDisconnects
        legacyRemembered = configuration.legacyRemembered
        legacyPreferred = configuration.legacyPreferred
    }

    @objc(configurationWithConfiguration:)
    class func configuration(with configuration: CWConfiguration) -> Self {
        let made = Self()
        made.copySettings(from: configuration)
        return made
    }

    @objc(isEqualToConfiguration:)
    func isEqual(to configuration: CWConfiguration) -> Bool {
        profiles == configuration.profiles && joinNeedsAdmin == configuration.joinNeedsAdmin
            && powerNeedsAdmin == configuration.powerNeedsAdmin && ibssNeedsAdmin == configuration.ibssNeedsAdmin
            && remembers == configuration.remembers && logoutDisconnects == configuration.logoutDisconnects
            && legacyRemembered == configuration.legacyRemembered && legacyPreferred == configuration.legacyPreferred
    }

    public override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? CWConfiguration else { return false }
        return isEqual(to: other)
    }

    public override var hash: Int { profiles.hash ^ (remembers ? 1 : 0) }

    // First generation.
    var rememberedNetworks: Set<CWWirelessProfile> { legacyRemembered as? Set<CWWirelessProfile> ?? [] }
    var preferredNetworks: [CWWirelessProfile] { legacyPreferred as? [CWWirelessProfile] ?? [] }
    var alwaysRememberNetworks: Bool { remembers }
    var disconnectOnLogout: Bool { logoutDisconnects }
    var requireAdminForNetworkChange: Bool { joinNeedsAdmin }
    var requireAdminForPowerChange: Bool { powerNeedsAdmin }
    var requireAdminForIBSSCreation: Bool { ibssNeedsAdmin }

    @objc(copyWithZone:)
    func copy(with zone: NSZone?) -> Any { CWConfiguration(configuration: self) }

    @objc(mutableCopyWithZone:)
    func mutableCopy(with zone: NSZone?) -> Any { CWMutableConfiguration(configuration: self) }

    class var supportsSecureCoding: Bool { true }

    @objc(encodeWithCoder:)
    func encode(with coder: NSCoder) {
        coder.encode(profiles, forKey: "networkProfiles")
        coder.encode(joinNeedsAdmin, forKey: "requireAdministratorForAssociation")
        coder.encode(powerNeedsAdmin, forKey: "requireAdministratorForPower")
        coder.encode(ibssNeedsAdmin, forKey: "requireAdministratorForIBSSMode")
        coder.encode(remembers, forKey: "rememberJoinedNetworks")
        coder.encode(logoutDisconnects, forKey: "disconnectOnLogout")
    }

    @objc(initWithCoder:)
    required public init?(coder: NSCoder) {
        super.init()
        profiles = coder.decodeObject(of: [NSOrderedSet.self, CWNetworkProfile.self], forKey: "networkProfiles") as? NSOrderedSet ?? NSOrderedSet()
        joinNeedsAdmin = coder.decodeBool(forKey: "requireAdministratorForAssociation")
        powerNeedsAdmin = coder.decodeBool(forKey: "requireAdministratorForPower")
        ibssNeedsAdmin = coder.decodeBool(forKey: "requireAdministratorForIBSSMode")
        remembers = coder.decodeBool(forKey: "rememberJoinedNetworks")
        logoutDisconnects = coder.decodeBool(forKey: "disconnectOnLogout")
    }
}

extension CWConfiguration {
    @nonobjc fileprivate func store(profiles value: NSOrderedSet) { profiles = value }
    @nonobjc fileprivate func store(joinNeedsAdmin value: Bool) { joinNeedsAdmin = value }
    @nonobjc fileprivate func store(powerNeedsAdmin value: Bool) { powerNeedsAdmin = value }
    @nonobjc fileprivate func store(ibssNeedsAdmin value: Bool) { ibssNeedsAdmin = value }
    @nonobjc fileprivate func store(remembers value: Bool) { remembers = value }
    @nonobjc fileprivate func store(logoutDisconnects value: Bool) { logoutDisconnects = value }
    @nonobjc fileprivate func store(remembered value: NSSet) { legacyRemembered = value }
    @nonobjc fileprivate func store(preferred value: NSArray) { legacyPreferred = value }
}

@objc @implementation
extension CWMutableConfiguration {
    public required override init() { super.init() }

    @objc(initWithCoder:)
    required public init?(coder: NSCoder) { super.init(coder: coder) }

    @objc(initWithConfiguration:)
    public override init(configuration: CWConfiguration) { super.init(configuration: configuration) }

    public override var networkProfiles: NSOrderedSet {
        get { super.networkProfiles }
        set { store(profiles: newValue.copy() as? NSOrderedSet ?? NSOrderedSet()) }
    }
    public override var requireAdministratorForAssociation: Bool {
        get { super.requireAdministratorForAssociation }
        set { store(joinNeedsAdmin: newValue) }
    }
    public override var requireAdministratorForPower: Bool {
        get { super.requireAdministratorForPower }
        set { store(powerNeedsAdmin: newValue) }
    }
    public override var requireAdministratorForIBSSMode: Bool {
        get { super.requireAdministratorForIBSSMode }
        set { store(ibssNeedsAdmin: newValue) }
    }
    public override var rememberJoinedNetworks: Bool {
        get { super.rememberJoinedNetworks }
        set { store(remembers: newValue) }
    }

    // First generation.
    public override var rememberedNetworks: Set<CWWirelessProfile> {
        get { super.rememberedNetworks }
        set { store(remembered: newValue as NSSet) }
    }
    public override var preferredNetworks: [CWWirelessProfile] {
        get { super.preferredNetworks }
        set { store(preferred: newValue as NSArray) }
    }
    public override var alwaysRememberNetworks: Bool {
        get { super.alwaysRememberNetworks }
        set { store(remembers: newValue) }
    }
    public override var disconnectOnLogout: Bool {
        get { super.disconnectOnLogout }
        set { store(logoutDisconnects: newValue) }
    }
    public override var requireAdminForNetworkChange: Bool {
        get { super.requireAdminForNetworkChange }
        set { store(joinNeedsAdmin: newValue) }
    }
    public override var requireAdminForPowerChange: Bool {
        get { super.requireAdminForPowerChange }
        set { store(powerNeedsAdmin: newValue) }
    }
    public override var requireAdminForIBSSCreation: Bool {
        get { super.requireAdminForIBSSCreation }
        set { store(ibssNeedsAdmin: newValue) }
    }
}
