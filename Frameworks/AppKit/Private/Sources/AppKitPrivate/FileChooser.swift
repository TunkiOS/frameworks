import Foundation

/// What a file panel asks the platform's file chooser.
public struct FileChooserRequest: Equatable, Sendable {
    /// What is chosen.
    public enum Kind: Equatable, Sendable {
        /// A place to save one file.
        case save
        /// Files to open.
        case openFiles
        /// Folders to open.
        case openFolders
    }

    /// What is chosen.
    public var kind: Kind
    /// The folder the chooser starts in, or for a save, the file it suggests.
    public var location: String?
    /// The filename extensions offered; empty for any file.
    public var extensions: [String]
    /// Whether more than one item may be chosen.
    public var allowsMultiple: Bool
    /// The text of the button that accepts.
    public var prompt: String
    /// The text shown above the files.
    public var message: String

    /// Makes a request.
    public init(kind: Kind, location: String?, extensions: [String], allowsMultiple: Bool, prompt: String = "", message: String = "") {
        self.kind = kind
        self.location = location
        self.extensions = extensions
        self.allowsMultiple = allowsMultiple
        self.prompt = prompt
        self.message = message
    }
}

/// The platform's file chooser, which a file panel asks instead of showing
/// itself. It answers on the main thread with the paths chosen, or nil
/// when the user cancelled.
public protocol FileChooser: AnyObject {
    /// Asks the user; `answer` is called once.
    func choose(_ request: FileChooserRequest, answer: @escaping ([String]?) -> Void)
}

/// Where the file chooser is installed. With none, every panel is cancelled.
public enum FileChoosers {
    nonisolated(unsafe) private static var installed: FileChooser?

    /// The chooser panels ask, nil when there is none.
    public static var current: FileChooser? {
        get { installed }
        set { installed = newValue }
    }
}

/// The rules a file panel follows for names, types and packages.
public enum FilePanelRules {
    /// The extension of the last component of a path, empty when it has none.
    public static func pathExtension(_ path: String) -> String {
        let name = path.split(separator: "/").last.map(String.init) ?? path
        guard let dot = name.lastIndex(of: "."), dot != name.startIndex else { return "" }
        return String(name[name.index(after: dot)...])
    }

    /// The path a save panel saves at: with the first allowed extension
    /// added when the name has none of the allowed ones (or, when other
    /// types are allowed, none at all).
    public static func savePath(_ path: String, allowedExtensions: [String], allowsOtherTypes: Bool) -> String {
        guard let required = allowedExtensions.first, !required.isEmpty else { return path }
        let current = pathExtension(path)
        if allowedExtensions.contains(where: { $0.caseInsensitiveCompare(current) == .orderedSame }) { return path }
        if allowsOtherTypes && !current.isEmpty { return path }
        return path + "." + required
    }

    /// The package a path lies in, by the packages' extensions, or the path itself.
    public static func package(of path: String, packageExtensions: Set<String>) -> String {
        guard !packageExtensions.isEmpty else { return path }
        let parts = path.split(separator: "/", omittingEmptySubsequences: false)
        for (index, part) in parts.enumerated() where packageExtensions.contains(pathExtension(String(part))) {
            return parts[...index].joined(separator: "/")
        }
        return path
    }

    /// The folder and the name of a path.
    public static func split(_ path: String) -> (directory: String, name: String) {
        guard let slash = path.lastIndex(of: "/") else { return (".", path) }
        let directory = slash == path.startIndex ? "/" : String(path[..<slash])
        return (directory, String(path[path.index(after: slash)...]))
    }

    /// What an open panel chooses: folders when it chooses only folders or
    /// only packages, files otherwise.
    public static func openKind(canChooseFiles: Bool, canChooseDirectories: Bool, onlyPackages: Bool) -> FileChooserRequest.Kind {
        (canChooseDirectories && !canChooseFiles) || onlyPackages ? .openFolders : .openFiles
    }

    /// The extensions a chooser filters by: none when folders are chosen,
    /// when a package may be chosen (so the files in it show) or when a type
    /// is named by identifier, which no file name matches.
    public static func filterExtensions(_ allowed: [String], kind: FileChooserRequest.Kind, packageExtensions: Set<String>) -> [String] {
        if kind == .openFolders || !packageExtensions.isDisjoint(with: allowed) { return [] }
        if allowed.contains(where: { $0.contains(".") && !$0.hasPrefix(".") }) { return [] }
        return allowed.map { $0.hasPrefix(".") ? String($0.dropFirst()) : $0 }
    }
}
