/// The nodes of the directory.
public enum Nodes {
    public static let local = "/Local/Default"
    public static let search = "/Search"
    public static let contacts = "/Contacts"
    public static let configure = "/Configure"

    /// The nodes a session names.
    public static let listed = [contacts, local, search]

    /// Whether there is a node of this name. /Local is the folder the local node is in.
    public static func isKnown(_ name: String) -> Bool { listed.contains(name) || name == configure || name == "/Local" }

    /// The node an ODNodeType stands for.
    public static func name(type: UInt32) -> String? {
        switch type {
        case 0x2200: local
        // The type for the network's node finds the search node too.
        case 0x2201, 0x2205: search
        case 0x2202: configure
        case 0x2204: contacts
        default: nil
        }
    }

    /// Whether the system's users and groups are found in a node.
    public static func hasRecords(_ name: String) -> Bool { name == local || name == search }
}

/// What is suggested for a computer's account in a directory.
public enum TrustAccount {
    /// The first part of the computer's name, of at most the 15 characters such names can have.
    public static func name(host: String) -> String { String(host.prefix { $0 != "." }.prefix(15)) }

    /// Letters and digits at random.
    public static func password(length: Int) -> String {
        let characters = Array("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789")
        return String((0..<max(length, 0)).map { _ in characters.randomElement()! })
    }
}
