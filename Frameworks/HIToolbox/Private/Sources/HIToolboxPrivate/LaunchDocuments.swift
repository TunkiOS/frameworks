// The files a program is started with, which it is told of with the open
// documents Apple event in place of the open application one.

/// Where the files an application is started with are named. Nothing gives
/// them to a program here the way the Finder does on a Mac, so whatever
/// starts the program names them in its environment. The variable and its
/// form are this library's own.
public enum LaunchDocuments {
    /// The environment variable that names the files: paths with a colon
    /// between them.
    public static let variable = "CARBON_OPEN_DOCUMENTS"

    /// The paths a setting of the variable names, in order, each a whole
    /// path: one that doesn't start at the root is under the working
    /// directory. Nothing between two colons is no path.
    public static func paths(setting: String?, workingDirectory: String) -> [String] {
        guard let setting else { return [] }
        let base = workingDirectory.hasSuffix("/") ? workingDirectory : workingDirectory + "/"
        return setting.split(separator: ":").map { $0.hasPrefix("/") ? String($0) : base + $0 }
    }
}
