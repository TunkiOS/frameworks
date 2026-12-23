/// The types of records a local node has, by the names OpenDirectory gives them.
public enum RecordTypes {
    public static let users = "dsRecTypeStandard:Users"
    public static let groups = "dsRecTypeStandard:Groups"

    /// Every type a local node knows, in the order of their names. Only users and groups have records here.
    public static let all = [
        "AFPUserAliases", "Aliases", "Automount", "AutomountMap", "ComputerGroups", "ComputerLists", "Computers", "Config", "Ethernets",
        "Groups", "Hosts", "Mounts", "NetGroups", "Networks", "People", "PresetComputerGroups", "PresetComputerLists", "PresetComputers",
        "PresetGroups", "PresetUsers", "Protocols", "RPC", "Services", "SharePoints", "Users",
    ].map { "dsRecTypeStandard:" + $0 }
}

/// The attributes of records, by the names OpenDirectory gives them.
public enum Attributes {
    private static let prefix = "dsAttrTypeStandard:"

    /// Names that ask for a number of attributes at once.
    public static let every = "dsAttributesAll"
    public static let everyStandard = "dsAttributesStandardAll"

    public static let nodeLocation = prefix + "AppleMetaNodeLocation"
    public static let generatedUID = prefix + "GeneratedUID"
    public static let recordName = prefix + "RecordName"
    public static let recordType = prefix + "RecordType"
    public static let uniqueID = prefix + "UniqueID"
    public static let primaryGroupID = prefix + "PrimaryGroupID"
    public static let realName = prefix + "RealName"
    public static let homeDirectory = prefix + "NFSHomeDirectory"
    public static let shell = prefix + "UserShell"
    public static let password = prefix + "Password"
    public static let memberNames = prefix + "GroupMembership"
    public static let memberUIDs = prefix + "GroupMembers"

    /// What a record is found with, whatever was asked for.
    static let always: Set<String> = [nodeLocation, generatedUID, recordName, recordType]

    private static let ofUsers = """
        AddressLine1 AdminLimits AltSecurityIdentities AuthenticationAuthority AuthenticationHint Birthday Building Change City Comment \
        Company CopyTimestamp Country Department EMailAddress EMailContacts Expire FAXNumber FirstName GeneratedUID HomeDirectory \
        HomeDirectoryQuota HomeDirectorySoftQuota HomePhoneNumber IMHandle JPEGPhoto JobTitle Keywords LastName MCXFlags MCXSettings \
        MailAttribute MapCoordinates MapGUID MapURI MobileNumber NFSHomeDirectory NamePrefix NameSuffix NickName OrganizationInfo \
        OrganizationName OriginalAuthenticationAuthority OriginalHomeDirectory OriginalNFSHomeDirectory OriginalNodeName PagerNumber \
        Password PasswordPolicyOptions PhoneContacts PhoneNumber Picture PostalAddress PostalAddressContacts PostalCode PrimaryGroupID \
        PrintServiceUserData RealName RecordName Relationships SMBAccountFlags SMBGroupRID SMBHome SMBHomeDrive SMBKickoffTime \
        SMBLogoffTime SMBLogonTime SMBPasswordLastSet SMBPrimaryGroupSID SMBProfilePath SMBRID SMBSID SMBScriptPath SMBUserWorkstations \
        ServicesLocator State Street URL UniqueID UserCertificate UserPKCS12Data UserSMIMECertificate UserShell WeblogURI XMLPlist
        """.split(separator: " ").map { prefix + $0 }

    private static let ofGroups = """
        Comment ContactGUID EMailAddress GeneratedUID GroupMembers GroupMembership GroupServices HomeDirectory HomeLocOwner JPEGPhoto \
        Keywords MCXFlags MCXSettings NestedGroups OwnerGUID Password Picture PrimaryGroupID RealName RecordName SMBGroupRID SMBRID \
        SMBSID ServicesLocator TimeToLive URL XMLPlist
        """.split(separator: " ").map { prefix + $0 }

    /// The attributes a type of record can have, or those of every type for nil. A type that isn't known has none.
    public static func known(for type: String?) -> [String]? {
        switch type {
        case nil: Set(ofUsers + ofGroups).sorted()
        case RecordTypes.users: ofUsers
        case RecordTypes.groups: ofGroups
        case let type? where RecordTypes.all.contains(type): [generatedUID, realName, recordName]
        default: nil
        }
    }
}
