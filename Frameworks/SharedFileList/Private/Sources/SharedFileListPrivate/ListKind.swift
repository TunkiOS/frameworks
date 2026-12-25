/// What a shared file list is for, read from the name it is made with.
public enum ListKind: Sendable, Equatable {
    /// The applications opened lately.
    case recentApplications
    /// The documents opened lately.
    case recentDocuments
    /// The servers connected to lately.
    case recentServers
    /// The places kept in the Finder's sidebar.
    case favoriteItems
    /// The volumes shown in the Finder's sidebar.
    case favoriteVolumes
    /// What opens when this user logs in.
    case sessionLoginItems
    /// What opens when any user logs in.
    case globalLoginItems
    /// A list under a name that is none of the known ones.
    case other

    /// The kind a list's name means. A name that is not one of the system's still names a list.
    public init(name: String) {
        self = Self.names.first { $0.name == name }?.kind ?? .other
    }

    /// The name the system has for this kind, and nothing for a kind with no name of its own.
    public var name: String? { Self.names.first { $0.kind == self }?.name }

    /// The most items a list of this kind keeps when nobody has said otherwise: ten for the lists of what was
    /// used lately, and no bound for the others.
    public var defaultLimit: Int? {
        switch self {
        case .recentApplications, .recentDocuments, .recentServers: 10
        default: nil
        }
    }

    private static let names: [(kind: ListKind, name: String)] = [
        (.recentApplications, "com.apple.LSSharedFileList.RecentApplications"),
        (.recentDocuments, "com.apple.LSSharedFileList.RecentDocuments"),
        (.recentServers, "com.apple.LSSharedFileList.RecentServers"),
        (.favoriteItems, "com.apple.LSSharedFileList.FavoriteItems"),
        (.favoriteVolumes, "com.apple.LSSharedFileList.FavoriteVolumes"),
        (.sessionLoginItems, "com.apple.LSSharedFileList.SessionLoginItems"),
        (.globalLoginItems, "com.apple.LSSharedFileList.GlobalLoginItems"),
    ]
}

/// The names of the properties a list or an item has.
public enum PropertyName {
    /// A list's bound on how many items it keeps.
    public static let maximumAmount = "com.apple.LSSharedFileList.MaxAmount"
    /// Whether an item is left out of what the user is shown.
    public static let itemHidden = "com.apple.LSSharedFileList.ItemIsHidden"
    /// Whether a login item is hidden once it has opened.
    public static let loginItemHidden = "com.apple.loginitem.HideOnLaunch"
}

/// The status numbers the functions answer with.
public enum Status: Int32, Sendable {
    /// Nothing went wrong.
    case done = 0
    /// An argument made no sense: an item that is not in the list, say.
    case badArgument = -50
}
