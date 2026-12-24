/// Takes the private names out of a path: which components stay depends on where in the file system they are.
///
/// The rules are those that Apple's CrashReporterSupport showed for chosen paths on macOS 27.0. A folder that wasn't tried is
/// treated as one that holds private names.
public func sanitizedPath(_ path: String) -> String {
    guard !path.isEmpty else { return "" }
    let isAbsolute = path.hasPrefix("/")
    var components = path.split(separator: "/", omittingEmptySubsequences: false).map(String.init)
    if isAbsolute { components.removeFirst() }

    var place = isAbsolute ? Place.root : .hidden
    var output: [String] = []
    var endsInStar = false
    for (index, component) in components.enumerated() {
        let keeps: Bool
        if place != .open, isBundle(component) {
            (keeps, place) = (true, .open)
        } else {
            (keeps, place) = place.step(component)
        }
        if keeps {
            output.append(component)
            endsInStar = false
        } else if index == components.count - 1, let dot = component.lastIndex(of: "."), dot != component.startIndex {
            output.append("*" + component[dot...])
            endsInStar = false
        } else if !endsInStar {
            output.append("*")
            endsInStar = true
        }
    }
    return (isAbsolute ? "/" : "") + output.joined(separator: "/")
}

/// Whether a folder of this name is a bundle whose contents a program brings along.
private func isBundle(_ name: String) -> Bool {
    [".app", ".framework", ".bundle", ".plugin"].contains { name.hasSuffix($0) && name.count > $0.count }
}

/// Where in the file system the next component is, which says whether its name may stay.
private enum Place: Equatable {
    /// The first component of an absolute path.
    case root
    /// Below a folder whose whole contents keep their names.
    case open
    /// Below a folder in which this many levels keep their names.
    case named(Int)
    /// Below a folder whose contents are private.
    case hidden
    case users, home, library, audio, applications, optional

    private static let openRoots: Set = ["System", "usr", "bin", "sbin", "dev", "AppleInternal", "Developer"]
    private static let homeFolders: Set = ["Documents", "Desktop", "Downloads", "Movies", "Music", "Pictures", "Public", "Sites"]
    private static let openLibraryFolders: Set = [
        "Developer", "Frameworks", "Internet Plug-Ins", "Java", "Python", "Fonts", "Extensions", "QuickLook", "Screen Savers", "PreferencePanes",
        "Spelling", "LaunchAgents", "LaunchDaemons",
    ]
    private static let namedLibraryFolders: Set = ["Application Support", "Logs", "Mobile Documents", "Containers"]

    /// Whether a component here keeps its name, and where the component after it is.
    func step(_ name: String) -> (keeps: Bool, next: Place) {
        switch self {
        case .open: return (true, .open)
        case .hidden: return (false, .hidden)
        case .named(let levels): return (true, levels > 1 ? .named(levels - 1) : .hidden)
        case .root:
            if Self.openRoots.contains(name) { return (true, .open) }
            switch name {
            case "private": return (true, .root)
            case "etc", "var": return (true, .named(1))
            case "opt": return (true, .optional)
            case "Applications": return (true, .applications)
            case "Library": return (true, .library)
            case "Users": return (true, .users)
            default: return (true, .hidden)
            }
        case .users: return (name == "Shared", .home)
        case .home:
            if name == "Library" { return (true, .library) }
            return (Self.homeFolders.contains(name), .hidden)
        case .library:
            if Self.openLibraryFolders.contains(name) { return (true, .open) }
            if Self.namedLibraryFolders.contains(name) { return (true, .named(1)) }
            return (true, name == "Audio" ? .audio : .hidden)
        case .audio: return (true, name == "Plug-Ins" ? .open : .hidden)
        case .applications: return (true, name == "Utilities" ? .named(1) : .hidden)
        case .optional: return (true, name == "local" ? .named(1) : .hidden)
        }
    }
}
