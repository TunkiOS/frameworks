#if os(macOS)
import CoreServices
import Foundation
import UniformTypeIdentifiers

nonisolated(unsafe) private var sharedWorkspaceObject: NSWorkspace?

/// Turns a Launch Services status into an error, nil for success.
private func launchError(_ status: OSStatus, _ url: URL? = nil) -> NSError? {
    guard status != noErr else { return nil }
    var info: [String: Any] = [:]
    if let url { info[NSURLErrorKey] = url }
    return NSError(domain: NSOSStatusErrorDomain, code: Int(status), userInfo: info)
}

private final class WorkspaceState {
    let notificationCenter = NotificationCenter()
}

@objc @implementation
extension NSWorkspace {
    @nonobjc private var workspace = WorkspaceState()

    /// The shared workspace, made on first use.
    @objc(sharedWorkspace) class var shared: NSWorkspace {
        if let sharedWorkspaceObject { return sharedWorkspaceObject }
        let made = NSWorkspace()
        sharedWorkspaceObject = made
        return made
    }

    /// The workspace's own notification center.
    @objc var notificationCenter: NotificationCenter { workspace.notificationCenter }

    // MARK: Opening

    /// Opens the URL with its default application.
    @objc(openURL:) func open(_ url: URL) -> Bool { LSOpenCFURLRef(url as CFURL, nil) == noErr }

    /// Opens the URL with its default application, then calls the handler.
    @objc(openURL:configuration:completionHandler:)
    func open(_ url: URL, configuration: NSWorkspace.OpenConfiguration, completionHandler: ((NSRunningApplication?, (any Error)?) -> Void)? = nil) {
        guard let application = urlForApplication(toOpen: url) else {
            completionHandler?(nil, NSError(domain: NSCocoaErrorDomain, code: NSFileNoSuchFileError, userInfo: [NSURLErrorKey: url]))
            return
        }
        open([url], withApplicationAt: application, configuration: configuration, completionHandler: completionHandler)
    }

    /// Launches the application with the URLs, then calls the handler with the running application.
    @objc(openURLs:withApplicationAtURL:configuration:completionHandler:)
    func open(_ urls: [URL], withApplicationAt applicationURL: URL, configuration: NSWorkspace.OpenConfiguration,
              completionHandler: ((NSRunningApplication?, (any Error)?) -> Void)? = nil) {
        let error = launch(applicationURL, urls: urls, configuration: configuration)
        completionHandler?(error == nil ? running(at: applicationURL) : nil, error)
    }

    /// Launches the application, then calls the handler with the running application.
    @objc(openApplicationAtURL:configuration:completionHandler:)
    func openApplication(at applicationURL: URL, configuration: NSWorkspace.OpenConfiguration,
                         completionHandler: ((NSRunningApplication?, (any Error)?) -> Void)? = nil) {
        open([], withApplicationAt: applicationURL, configuration: configuration, completionHandler: completionHandler)
    }

    /// Asks Launch Services to open the URLs with the application.
    @nonobjc private final func launch(_ applicationURL: URL, urls: [URL], configuration: NSWorkspace.OpenConfiguration) -> NSError? {
        var flags = LSLaunchFlags.defaults
        if !configuration.activates { flags.insert(.dontSwitch) }
        if configuration.hides { flags.insert(.andHide) }
        if configuration.hidesOthers { flags.insert(.andHideOthers) }
        if configuration.createsNewApplicationInstance { flags.insert(.newInstance) }
        if !configuration.addsToRecentItems { flags.insert(.dontAddToRecents) }
        if configuration.isForPrinting { flags.insert(.andPrint) }
        let items = urls.isEmpty ? nil : urls as CFArray
        var spec = LSLaunchURLSpec(appURL: Unmanaged.passUnretained(applicationURL as CFURL), itemURLs: items.map(Unmanaged.passUnretained),
                                   passThruParams: nil, launchFlags: flags, asyncRefCon: nil)
        return launchError(LSOpenFromURLSpec(&spec, nil), applicationURL)
    }

    /// The newest running process of the application at the URL.
    @nonobjc private final func running(at applicationURL: URL) -> NSRunningApplication? {
        let path = applicationURL.standardizedFileURL.path
        return runningApplications.filter { $0.bundleURL?.standardizedFileURL.path == path }
            .max { ($0.launchDate ?? .distantPast) < ($1.launchDate ?? .distantPast) }
    }

    /// Shows the file in Finder.
    @objc(selectFile:inFileViewerRootedAtPath:) func selectFile(_ fullPath: String?, inFileViewerRootedAtPath rootFullPath: String) -> Bool {
        let target = fullPath ?? rootFullPath
        guard FileManager.default.fileExists(atPath: target) else { return false }
        activateFileViewerSelecting([URL(fileURLWithPath: target)])
        return true
    }

    /// Shows the files in Finder, by opening Finder with them selected.
    @objc(activateFileViewerSelectingURLs:) func activateFileViewerSelecting(_ fileURLs: [URL]) {
        guard !fileURLs.isEmpty, let finder = urlForApplication(withBundleIdentifier: "com.apple.finder") else { return }
        let configuration = NSWorkspace.OpenConfiguration()
        _ = launch(finder, urls: fileURLs, configuration: configuration)
    }

    /// There is no search window to show.
    @objc(showSearchResultsForQueryString:) func showSearchResults(forQueryString queryString: String) -> Bool { false }

    /// Changes are seen without being told.
    @objc(noteFileSystemChanged:) func noteFileSystemChanged(_ path: String) {}

    /// Whether the path is a package, as its resource values say.
    @objc(isFilePackageAtPath:) func isFilePackage(atPath fullPath: String) -> Bool {
        (try? URL(fileURLWithPath: fullPath).resourceValues(forKeys: [.isPackageKey]))?.isPackage ?? false
    }

    // MARK: Icons

    /// The file's icon: its type's icon at 32 points.
    @objc(iconForFile:) func icon(forFile fullPath: String) -> NSImage {
        let type = (try? URL(fileURLWithPath: fullPath).resourceValues(forKeys: [.contentTypeKey]))?.contentType ?? .data
        return icon(for: type)
    }

    /// The icon of one file, or of several, a stack of documents.
    @objc(iconForFiles:) func icon(forFiles fullPaths: [String]) -> NSImage? {
        guard let first = fullPaths.first else { return nil }
        return fullPaths.count == 1 ? icon(forFile: first) : icon(for: .item)
    }

    /// A type's icon: a blank 32-point image named for the type, as there are no icon files to read here.
    @objc(iconForContentType:) func icon(for contentType: UTType) -> NSImage {
        let image = NSImage(size: NSSize(width: 32, height: 32))
        image.accessibilityDescription = contentType.localizedDescription
        return image
    }

    /// Icons cannot be written here.
    @objc(setIcon:forFile:options:) func setIcon(_ image: NSImage?, forFile fullPath: String, options: NSWorkspace.IconCreationOptions = []) -> Bool { false }

    /// The Finder's label names.
    @objc var fileLabels: [String] { ["None", "Gray", "Green", "Purple", "Blue", "Yellow", "Red", "Orange"] }

    /// The Finder's label colours.
    @objc var fileLabelColors: [NSColor] {
        [NSColor.clear, NSColor.systemGray, NSColor.systemGreen, NSColor.systemPurple, NSColor.systemBlue,
         NSColor.systemYellow, NSColor.systemRed, NSColor.systemOrange]
    }

    // MARK: Files

    /// Moves each file to the trash; the handler is called on the main queue afterwards.
    @objc(recycleURLs:completionHandler:)
    func recycle(_ URLs: [URL], completionHandler handler: (([URL: URL], (any Error)?) -> Void)? = nil) {
        var moved: [URL: URL] = [:]
        var failure: Error?
        for url in URLs {
            do {
                var result: NSURL?
                try FileManager.default.trashItem(at: url, resultingItemURL: &result)
                if let result { moved[url] = result as URL }
            } catch {
                failure = failure ?? error
            }
        }
        if let handler { DispatchQueue.main.async { handler(moved, failure) } }
    }

    /// Copies each file next to itself as "name copy"; the handler is called on the main queue afterwards.
    @objc(duplicateURLs:completionHandler:)
    func duplicate(_ URLs: [URL], completionHandler handler: (([URL: URL], (any Error)?) -> Void)? = nil) {
        var copies: [URL: URL] = [:]
        var failure: Error?
        for url in URLs {
            let target = Self.copyLocation(for: url)
            do {
                try FileManager.default.copyItem(at: url, to: target)
                copies[url] = target
            } catch {
                failure = failure ?? error
            }
        }
        if let handler { DispatchQueue.main.async { handler(copies, failure) } }
    }

    /// "name copy.ext", then "name copy 2.ext" and on, the first that is free.
    @nonobjc private static func copyLocation(for url: URL) -> URL {
        let folder = url.deletingLastPathComponent()
        let stem = url.deletingPathExtension().lastPathComponent
        let suffix = url.pathExtension.isEmpty ? "" : "." + url.pathExtension
        var number = 1
        while true {
            let name = number == 1 ? "\(stem) copy\(suffix)" : "\(stem) copy \(number)\(suffix)"
            let candidate = folder.appendingPathComponent(name)
            if !FileManager.default.fileExists(atPath: candidate.path) { return candidate }
            number += 1
        }
    }

    /// The volume's flags and file system name from statfs and its resource values.
    @objc(getFileSystemInfoForPath:isRemovable:isWritable:isUnmountable:description:type:)
    func getFileSystemInfo(forPath fullPath: String, isRemovable removableFlag: UnsafeMutablePointer<ObjCBool>?,
                           isWritable writableFlag: UnsafeMutablePointer<ObjCBool>?, isUnmountable unmountableFlag: UnsafeMutablePointer<ObjCBool>?,
                           description: AutoreleasingUnsafeMutablePointer<NSString?>?, type fileSystemType: AutoreleasingUnsafeMutablePointer<NSString?>?) -> Bool {
        var info = statfs()
        guard statfs(fullPath, &info) == 0 else { return false }
        let values = try? URL(fileURLWithPath: fullPath).resourceValues(forKeys: [.volumeIsRemovableKey, .volumeIsEjectableKey, .volumeLocalizedFormatDescriptionKey])
        removableFlag?.pointee = ObjCBool(values?.volumeIsRemovable ?? false)
        writableFlag?.pointee = ObjCBool(info.f_flags & UInt32(MNT_RDONLY) == 0)
        unmountableFlag?.pointee = ObjCBool(info.f_flags & UInt32(MNT_ROOTFS) == 0)
        let typeName = withUnsafeBytes(of: info.f_fstypename) { String(decoding: $0.prefix { $0 != 0 }, as: UTF8.self) }
        description?.pointee = (values?.volumeLocalizedFormatDescription ?? typeName) as NSString
        fileSystemType?.pointee = typeName as NSString
        return true
    }

    /// Unmounts the volume at the path.
    @objc(unmountAndEjectDeviceAtPath:) func unmountAndEjectDevice(atPath path: String) -> Bool {
        (try? unmountAndEjectDevice(at: URL(fileURLWithPath: path))) != nil
    }

    /// Unmounts the volume with unmount(2).
    @objc(unmountAndEjectDeviceAtURL:error:) func unmountAndEjectDevice(at url: URL) throws {
        guard unmount(url.path, 0) == 0 else { throw NSError(domain: NSPOSIXErrorDomain, code: Int(errno), userInfo: [NSURLErrorKey: url]) }
    }

    /// No more time is given.
    @objc(extendPowerOffBy:) func extendPowerOff(by requested: Int) -> Int { 0 }

    /// Only this application's windows are known, so nothing is hidden.
    @objc func hideOtherApplications() {}

    // MARK: Applications

    /// The first application Launch Services knows with the bundle identifier.
    @objc(URLForApplicationWithBundleIdentifier:) func urlForApplication(withBundleIdentifier bundleIdentifier: String) -> URL? {
        urlsForApplications(withBundleIdentifier: bundleIdentifier).first
    }

    /// The applications Launch Services knows with the bundle identifier.
    @objc(URLsForApplicationsWithBundleIdentifier:) func urlsForApplications(withBundleIdentifier bundleIdentifier: String) -> [URL] {
        (LSCopyApplicationURLsForBundleIdentifier(bundleIdentifier as CFString, nil)?.takeRetainedValue() as? [URL]) ?? []
    }

    /// The default application for the URL.
    @objc(URLForApplicationToOpenURL:) func urlForApplication(toOpen url: URL) -> URL? {
        LSCopyDefaultApplicationURLForURL(url as CFURL, .all, nil)?.takeRetainedValue() as URL?
    }

    /// The applications that can open the URL.
    @objc(URLsForApplicationsToOpenURL:) func urlsForApplications(toOpen url: URL) -> [URL] {
        (LSCopyApplicationURLsForURL(url as CFURL, .all)?.takeRetainedValue() as? [URL]) ?? []
    }

    /// Makes the application the default for the type of the file.
    @objc(setDefaultApplicationAtURL:toOpenContentTypeOfFileAtURL:completionHandler:)
    func setDefaultApplication(at applicationURL: URL, toOpenContentTypeOfFileAt url: URL, completion completionHandler: (((any Error)?) -> Void)? = nil) {
        guard let type = (try? url.resourceValues(forKeys: [.contentTypeKey]))?.contentType else {
            completionHandler?(NSError(domain: NSCocoaErrorDomain, code: NSFileReadNoSuchFileError, userInfo: [NSURLErrorKey: url]))
            return
        }
        setDefaultApplication(at: applicationURL, toOpen: type, completion: completionHandler)
    }

    /// Makes the application the default for the scheme.
    @objc(setDefaultApplicationAtURL:toOpenURLsWithScheme:completionHandler:)
    func setDefaultApplication(at applicationURL: URL, toOpenURLsWithScheme urlScheme: String, completion completionHandler: (((any Error)?) -> Void)? = nil) {
        guard let identifier = Bundle(url: applicationURL)?.bundleIdentifier else {
            completionHandler?(NSError(domain: NSCocoaErrorDomain, code: NSFileReadNoSuchFileError, userInfo: [NSURLErrorKey: applicationURL]))
            return
        }
        completionHandler?(launchError(LSSetDefaultHandlerForURLScheme(urlScheme as CFString, identifier as CFString), applicationURL))
    }

    /// One file cannot have its own application here; its type's default is set instead.
    @objc(setDefaultApplicationAtURL:toOpenFileAtURL:completionHandler:)
    func setDefaultApplication(at applicationURL: URL, toOpenFileAt url: URL, completion completionHandler: (((any Error)?) -> Void)? = nil) {
        setDefaultApplication(at: applicationURL, toOpenContentTypeOfFileAt: url, completion: completionHandler)
    }

    /// The default application for the type.
    @objc(URLForApplicationToOpenContentType:) func urlForApplication(toOpen contentType: UTType) -> URL? {
        LSCopyDefaultApplicationURLForContentType(contentType.identifier as CFString, .all, nil)?.takeRetainedValue() as URL?
    }

    /// The applications that can open the type.
    @objc(URLsForApplicationsToOpenContentType:) func urlsForApplications(toOpen contentType: UTType) -> [URL] {
        (LSCopyAllRoleHandlersForContentType(contentType.identifier as CFString, .all)?.takeRetainedValue() as? [String] ?? [])
            .compactMap(urlForApplication(withBundleIdentifier:))
    }

    /// Makes the application the default for the type.
    @objc(setDefaultApplicationAtURL:toOpenContentType:completionHandler:)
    func setDefaultApplication(at applicationURL: URL, toOpen contentType: UTType, completion completionHandler: (((any Error)?) -> Void)? = nil) {
        guard let identifier = Bundle(url: applicationURL)?.bundleIdentifier else {
            completionHandler?(NSError(domain: NSCocoaErrorDomain, code: NSFileReadNoSuchFileError, userInfo: [NSURLErrorKey: applicationURL]))
            return
        }
        completionHandler?(launchError(LSSetDefaultRoleHandlerForContentType(contentType.identifier as CFString, .all, identifier as CFString), applicationURL))
    }

    /// This application when it is active; others' activity is not known here.
    @objc var frontmostApplication: NSRunningApplication? {
        NSApplication.shared.isActive ? NSRunningApplication.current : nil
    }

    /// The application that owns the menu bar, as far as is known.
    @objc var menuBarOwningApplication: NSRunningApplication? { frontmostApplication }
}

@objc(NSWorkspaceRunningApplications) @implementation
extension NSWorkspace {
    /// The user's processes that run a program inside an application bundle, and this one.
    @objc var runningApplications: [NSRunningApplication] {
        let user = getuid()
        var applications: [NSRunningApplication] = []
        for pid in ProcessTable.allProcesses() {
            guard pid == getpid() || ProcessTable.info(of: pid)?.uid == user,
                  pid == getpid() || ProcessTable.executablePath(of: pid).flatMap(ProcessTable.bundleURL(forExecutable:)) != nil,
                  let application = NSRunningApplication.make(pid: pid) else { continue }
            applications.append(application)
        }
        return applications.sorted { ($0.launchDate ?? .distantPast) < ($1.launchDate ?? .distantPast) }
    }
}

private final class OpenConfigurationState {
    var promptsUserIfNeeded = true
    var addsToRecentItems = true
    var activates = true
    var hides = false
    var hidesOthers = false
    var forPrinting = false
    var createsNewApplicationInstance = false
    var allowsRunningApplicationSubstitution = true
    var arguments: [String] = []
    var environment: [String: String] = [:]
    var appleEvent: NSAppleEventDescriptor?
    var architecture: cpu_type_t = -1
    var requiresUniversalLinks = false
}

@objc @implementation
extension NSWorkspace.OpenConfiguration {
    @nonobjc private var options = OpenConfigurationState()

    /// Whether the user may be asked.
    @objc var promptsUserIfNeeded: Bool {
        get { options.promptsUserIfNeeded }
        set { options.promptsUserIfNeeded = newValue }
    }

    /// Whether what is opened goes in the recent items.
    @objc var addsToRecentItems: Bool {
        get { options.addsToRecentItems }
        set { options.addsToRecentItems = newValue }
    }

    /// Whether the application is made active.
    @objc var activates: Bool {
        get { options.activates }
        set { options.activates = newValue }
    }

    /// Whether the application is hidden.
    @objc var hides: Bool {
        get { options.hides }
        set { options.hides = newValue }
    }

    /// Whether the others are hidden.
    @objc var hidesOthers: Bool {
        get { options.hidesOthers }
        set { options.hidesOthers = newValue }
    }

    /// Whether the files are printed.
    @objc(forPrinting) var isForPrinting: Bool {
        @objc(isForPrinting) get { options.forPrinting }
        @objc(setForPrinting:) set { options.forPrinting = newValue }
    }

    /// Whether a new copy is launched.
    @objc var createsNewApplicationInstance: Bool {
        get { options.createsNewApplicationInstance }
        set { options.createsNewApplicationInstance = newValue }
    }

    /// Whether another running version may be used.
    @objc var allowsRunningApplicationSubstitution: Bool {
        get { options.allowsRunningApplicationSubstitution }
        set { options.allowsRunningApplicationSubstitution = newValue }
    }

    /// The launch arguments.
    @objc var arguments: [String] {
        get { options.arguments }
        set { options.arguments = newValue }
    }

    /// The launch environment.
    @objc var environment: [String: String] {
        get { options.environment }
        set { options.environment = newValue }
    }

    /// The Apple event sent.
    @objc var appleEvent: NSAppleEventDescriptor? {
        get { options.appleEvent }
        set { options.appleEvent = newValue }
    }

    /// The architecture, CPU_TYPE_ANY (-1) for the application's choice.
    @objc var architecture: cpu_type_t {
        get { options.architecture }
        set { options.architecture = newValue }
    }

    /// Whether http URLs need a claiming application.
    @objc var requiresUniversalLinks: Bool {
        get { options.requiresUniversalLinks }
        set { options.requiresUniversalLinks = newValue }
    }

    /// A configuration with the same settings.
    @objc(copyWithZone:) func copy(with zone: NSZone? = nil) -> Any {
        let copy = NSWorkspace.OpenConfiguration()
        for key in ["promptsUserIfNeeded", "addsToRecentItems", "activates", "hides", "hidesOthers", "forPrinting",
                    "createsNewApplicationInstance", "allowsRunningApplicationSubstitution", "arguments", "environment",
                    "appleEvent", "architecture", "requiresUniversalLinks"] {
            copy.setValue(value(forKey: key), forKey: key)
        }
        return copy
    }
}
#endif
