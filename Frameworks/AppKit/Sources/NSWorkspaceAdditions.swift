#if os(macOS)
import AppKitPrivate
import CoreServices
import Foundation
import UniformTypeIdentifiers

/// The key a screen's desktop picture is kept under: its name.
private func desktopKey(_ screen: NSScreen) -> String { screen.localizedName }

@objc(NSDesktopImages) @implementation
extension NSWorkspace {
    /// Keeps the picture of the screen; the file must be readable.
    @objc(setDesktopImageURL:forScreen:options:error:)
    func setDesktopImageURL(_ url: URL, for screen: NSScreen, options: [NSWorkspace.DesktopImageOptionKey: Any]) throws {
        guard url.isFileURL, FileManager.default.isReadableFile(atPath: url.path) else {
            throw NSError(domain: NSCocoaErrorDomain, code: NSFileReadNoSuchFileError, userInfo: [NSURLErrorKey: url])
        }
        var plain: [String: Any] = [:]
        for (key, value) in options { plain[key.rawValue] = value }
        WorkspaceSettings.setDesktopPicture(url, options: plain, forScreen: desktopKey(screen))
    }

    /// The picture of the screen, the system's default one until set.
    /// QUIRK: the default is DefaultDesktop.heic with no options, as on macOS 27.0.1; pinned by WorkspaceTests.
    @objc(desktopImageURLForScreen:) func desktopImageURL(for screen: NSScreen) -> URL? {
        WorkspaceSettings.desktopPicture(forScreen: desktopKey(screen)).url
    }

    /// The options the picture of the screen was set with.
    @objc(desktopImageOptionsForScreen:) func desktopImageOptions(for screen: NSScreen) -> [NSWorkspace.DesktopImageOptionKey: Any]? {
        var options: [NSWorkspace.DesktopImageOptionKey: Any] = [:]
        for (key, value) in WorkspaceSettings.desktopPicture(forScreen: desktopKey(screen)).options {
            options[NSWorkspace.DesktopImageOptionKey(rawValue: key)] = value
        }
        return options
    }
}

@objc @implementation
extension NSWorkspace.Authorization {
}

@objc(NSWorkspaceAuthorization) @implementation
extension NSWorkspace {
    /// There is no administrator to ask here: the request is refused as not supported.
    @objc(requestAuthorizationOfType:completionHandler:)
    func requestAuthorization(to type: NSWorkspace.AuthorizationType, completionHandler: @escaping (NSWorkspace.Authorization?, (any Error)?) -> Void) {
        completionHandler(nil, NSError(domain: NSCocoaErrorDomain, code: NSFeatureUnsupportedError))
    }
}

@objc(NSWorkspaceAccessibilityDisplay) @implementation
extension NSWorkspace {
    /// The platform's setting.
    @objc var accessibilityDisplayShouldIncreaseContrast: Bool { WorkspaceSettings.accessibilityDisplay.increaseContrast }
    /// The platform's setting.
    @objc var accessibilityDisplayShouldDifferentiateWithoutColor: Bool { WorkspaceSettings.accessibilityDisplay.differentiateWithoutColor }
    /// The platform's setting.
    @objc var accessibilityDisplayShouldReduceTransparency: Bool { WorkspaceSettings.accessibilityDisplay.reduceTransparency }
    /// The platform's setting.
    @objc var accessibilityDisplayShouldReduceMotion: Bool { WorkspaceSettings.accessibilityDisplay.reduceMotion }
    /// The platform's setting.
    @objc var accessibilityDisplayShouldInvertColors: Bool { WorkspaceSettings.accessibilityDisplay.invertColors }
}

@objc(NSWorkspaceAccessibility) @implementation
extension NSWorkspace {
    /// The platform's setting.
    @objc(voiceOverEnabled) var isVoiceOverEnabled: Bool {
        @objc(isVoiceOverEnabled) get { WorkspaceSettings.accessibilityDisplay.voiceOverEnabled }
    }
    /// The platform's setting.
    @objc(switchControlEnabled) var isSwitchControlEnabled: Bool {
        @objc(isSwitchControlEnabled) get { WorkspaceSettings.accessibilityDisplay.switchControlEnabled }
    }
}

/// The configuration of the older launch options and dictionary.
private func openConfiguration(_ options: NSWorkspace.LaunchOptions, _ dictionary: [NSWorkspace.LaunchConfigurationKey: Any]) -> NSWorkspace.OpenConfiguration {
    let configuration = NSWorkspace.OpenConfiguration()
    configuration.activates = !options.contains(.withoutActivation)
    configuration.hides = options.contains(.andHide)
    configuration.hidesOthers = options.contains(.andHideOthers)
    configuration.createsNewApplicationInstance = options.contains(.newInstance)
    configuration.addsToRecentItems = !options.contains(.withoutAddingToRecents)
    configuration.isForPrinting = options.contains(.andPrint)
    if let arguments = dictionary[.arguments] as? [String] { configuration.arguments = arguments }
    if let environment = dictionary[.environment] as? [String: String] { configuration.environment = environment }
    if let architecture = dictionary[.architecture] as? NSNumber { configuration.architecture = cpu_type_t(architecture.int32Value) }
    if let event = dictionary[.appleEvent] as? NSAppleEventDescriptor { configuration.appleEvent = event }
    return configuration
}

/// The description of a running application the older methods give.
private func applicationDescription(_ application: NSRunningApplication) -> [String: Any] {
    var entry: [String: Any] = [
        "NSApplicationProcessIdentifier": NSNumber(value: application.processIdentifier),
        "NSApplicationProcessSerialNumberHigh": NSNumber(value: 0),
        "NSApplicationProcessSerialNumberLow": NSNumber(value: 0),
        "NSWorkspaceApplicationKey": application,
    ]
    if let name = application.localizedName { entry["NSApplicationName"] = name }
    if let path = application.bundleURL?.path { entry["NSApplicationPath"] = path }
    if let identifier = application.bundleIdentifier { entry["NSApplicationBundleIdentifier"] = identifier }
    return entry
}

@objc(NSDeprecated) @implementation
extension NSWorkspace {
    /// Opens the file with its default application; NO when it is not there.
    @objc(openFile:) func openFile(_ fullPath: String) -> Bool {
        guard FileManager.default.fileExists(atPath: fullPath) else { return false }
        return open(URL(fileURLWithPath: fullPath))
    }

    /// Opens the file with the application named, or its default one.
    @objc(openFile:withApplication:) func openFile(_ fullPath: String, withApplication appName: String?) -> Bool {
        openFile(fullPath, withApplication: appName, andDeactivate: true)
    }

    /// Opens the file with the application named, activating it when the flag is set.
    @objc(openFile:withApplication:andDeactivate:) func openFile(_ fullPath: String, withApplication appName: String?, andDeactivate flag: Bool) -> Bool {
        guard FileManager.default.fileExists(atPath: fullPath) else { return false }
        let file = URL(fileURLWithPath: fullPath)
        guard let appName else { return open(file) }
        guard let application = self.fullPath(forApplication: appName) else { return false }
        var options: NSWorkspace.LaunchOptions = []
        if !flag { options.insert(.withoutActivation) }
        return (try? open([file], withApplicationAt: URL(fileURLWithPath: application), options: options, configuration: [:])) != nil
    }

    /// Launches the application of the name or path.
    @objc(launchApplication:) func launchApplication(_ appName: String) -> Bool {
        launchApplication(appName, showIcon: true, autolaunch: false)
    }

    /// Launches the application at the URL and answers its newest process.
    @objc(launchApplicationAtURL:options:configuration:error:)
    func launchApplication(at url: URL, options: NSWorkspace.LaunchOptions = [], configuration: [NSWorkspace.LaunchConfigurationKey: Any]) throws -> NSRunningApplication {
        try open([], withApplicationAt: url, options: options, configuration: configuration)
    }

    /// Opens the URL with its default application and answers that application's process.
    @objc(openURL:options:configuration:error:)
    func open(_ url: URL, options: NSWorkspace.LaunchOptions = [], configuration: [NSWorkspace.LaunchConfigurationKey: Any]) throws -> NSRunningApplication {
        guard let application = urlForApplication(toOpen: url) else {
            throw NSError(domain: NSCocoaErrorDomain, code: NSFileNoSuchFileError, userInfo: [NSURLErrorKey: url])
        }
        return try open([url], withApplicationAt: application, options: options, configuration: configuration)
    }

    /// Opens the URLs with the application and answers its newest process.
    @objc(openURLs:withApplicationAtURL:options:configuration:error:)
    func open(_ urls: [URL], withApplicationAt applicationURL: URL, options: NSWorkspace.LaunchOptions = [], configuration: [NSWorkspace.LaunchConfigurationKey: Any]) throws -> NSRunningApplication {
        var answer: NSRunningApplication?
        var failure: (any Error)?
        open(urls, withApplicationAt: applicationURL, configuration: openConfiguration(options, configuration)) { application, error in
            answer = application
            failure = error
        }
        if let failure { throw failure }
        if let answer { return answer }
        throw NSError(domain: NSCocoaErrorDomain, code: NSFileNoSuchFileError, userInfo: [NSURLErrorKey: applicationURL])
    }

    /// Launches the application of the name or path; the flags are not used.
    @objc(launchApplication:showIcon:autolaunch:) func launchApplication(_ appName: String, showIcon: Bool, autolaunch: Bool) -> Bool {
        guard let path = fullPath(forApplication: appName) else { return false }
        return (try? launchApplication(at: URL(fileURLWithPath: path), options: [], configuration: [:])) != nil
    }

    /// The path of the application: a path as given, else the first
    /// "Name.app" of the application folders.
    @objc(fullPathForApplication:) func fullPath(forApplication appName: String) -> String? {
        ApplicationSearch.path(forApplication: appName) { FileManager.default.fileExists(atPath: $0) }
    }

    /// The path of the application of the bundle identifier.
    @objc(absolutePathForAppBundleWithIdentifier:) func absolutePathForApplication(withBundleIdentifier bundleIdentifier: String) -> String? {
        urlForApplication(withBundleIdentifier: bundleIdentifier)?.path
    }

    /// Launches the application of the bundle identifier; its process identifier is the launch identifier.
    @objc(launchAppWithBundleIdentifier:options:additionalEventParamDescriptor:launchIdentifier:)
    func launchApplication(withBundleIdentifier bundleIdentifier: String, options: NSWorkspace.LaunchOptions = [],
                           additionalEventParamDescriptor descriptor: NSAppleEventDescriptor?,
                           launchIdentifier identifier: AutoreleasingUnsafeMutablePointer<NSNumber?>?) -> Bool {
        guard let url = urlForApplication(withBundleIdentifier: bundleIdentifier),
              let running = try? launchApplication(at: url, options: options, configuration: [:]) else { return false }
        identifier?.pointee = NSNumber(value: running.processIdentifier)
        return true
    }

    /// Opens the URLs with the application of the bundle identifier, or each with its default one.
    @objc(openURLs:withAppBundleIdentifier:options:additionalEventParamDescriptor:launchIdentifiers:)
    func open(_ urls: [URL], withAppBundleIdentifier bundleIdentifier: String?, options: NSWorkspace.LaunchOptions = [],
              additionalEventParamDescriptor descriptor: NSAppleEventDescriptor?,
              launchIdentifiers identifiers: AutoreleasingUnsafeMutablePointer<NSArray?>?) -> Bool {
        var launched: [NSNumber] = []
        if let bundleIdentifier {
            guard let application = urlForApplication(withBundleIdentifier: bundleIdentifier),
                  let running = try? open(urls, withApplicationAt: application, options: options, configuration: [:]) else { return false }
            launched.append(NSNumber(value: running.processIdentifier))
        } else {
            for url in urls {
                guard let running = try? open(url, options: options, configuration: [:]) else { return false }
                launched.append(NSNumber(value: running.processIdentifier))
            }
        }
        identifiers?.pointee = launched as NSArray
        return true
    }

    /// Opens the file with its default application.
    @objc(openTempFile:) func openTempFile(_ fullPath: String) -> Bool { openFile(fullPath) }

    /// Applications are found when asked for.
    @objc func findApplications() {}

    /// Defaults are read when used.
    @objc func noteUserDefaultsChanged() {}

    /// Nothing is animated.
    @objc(slideImage:from:to:) func slideImage(_ image: NSImage, from fromPoint: NSPoint, to toPoint: NSPoint) {}

    /// The system mounts volumes.
    @objc func checkForRemovableMedia() {}

    /// Changes are seen without being told.
    @objc func noteFileSystemChanged() {}

    /// Changes are not tracked.
    @objc func fileSystemChanged() -> Bool { false }

    /// Changes are not tracked.
    @objc func userDefaultsChanged() -> Bool { false }

    /// The removable volumes mounted, as nothing new is mounted here.
    @objc func mountNewRemovableMedia() -> [Any]? { mountedRemovableMedia() }

    /// The frontmost application, described as the older methods describe one.
    @objc func activeApplication() -> [AnyHashable: Any]? {
        frontmostApplication.map(applicationDescription)
    }

    /// The paths of every volume mounted.
    /// QUIRK: every volume is listed, local or not, as on macOS 27.0.1; pinned by WorkspaceTests.
    @objc func mountedLocalVolumePaths() -> [Any]? {
        (FileManager.default.mountedVolumeURLs(includingResourceValuesForKeys: nil, options: []) ?? []).map(\.path)
    }

    /// The paths of the removable volumes mounted.
    @objc func mountedRemovableMedia() -> [Any]? {
        let keys: [URLResourceKey] = [.volumeIsRemovableKey, .volumeIsEjectableKey]
        return (FileManager.default.mountedVolumeURLs(includingResourceValuesForKeys: keys, options: [.skipHiddenVolumes]) ?? []).filter { url in
            let values = try? url.resourceValues(forKeys: Set(keys))
            return values?.volumeIsRemovable == true || values?.volumeIsEjectable == true
        }.map(\.path)
    }

    /// The regular applications running, described as the older methods describe one.
    @objc func launchedApplications() -> [Any]? {
        runningApplications.filter { $0.activationPolicy == .regular }.map(applicationDescription)
    }

    /// Opens the file with its default application; the image is not animated.
    @objc(openFile:fromImage:at:inView:) func openFile(_ fullPath: String, from image: NSImage?, at point: NSPoint, in view: NSView?) -> Bool {
        openFile(fullPath)
    }

    /// Carries the operation out on each file of the source folder, the tag
    /// 0 when every file was done and -1 when one was not.
    /// QUIRK: a copy over an existing file fails with tag -1, and compressing, decompressing, encrypting and
    /// decrypting are not done, as on macOS 27.0.1; pinned by WorkspaceTests.
    @objc(performFileOperation:source:destination:files:tag:)
    func performFileOperation(_ operation: NSWorkspace.FileOperationName, source: String, destination: String, files: [Any], tag: UnsafeMutablePointer<Int>?) -> Bool {
        let done = carryOut(operation.rawValue, source: source, destination: destination, names: files.compactMap { $0 as? String })
        tag?.pointee = done ? 0 : -1
        return done
    }

    @nonobjc private final func carryOut(_ operation: String, source: String, destination: String, names: [String]) -> Bool {
        let manager = FileManager.default
        let from = URL(fileURLWithPath: source)
        let to = URL(fileURLWithPath: destination)
        guard !names.isEmpty, let kind = WorkspaceFileOperation(rawValue: operation) else { return false }
        for name in names {
            let item = from.appendingPathComponent(name)
            do {
                switch kind {
                case .move: try manager.moveItem(at: item, to: to.appendingPathComponent(name))
                case .copy: try manager.copyItem(at: item, to: to.appendingPathComponent(name))
                case .link: try manager.linkItem(at: item, to: to.appendingPathComponent(name))
                case .destroy: try manager.removeItem(at: item)
                case .recycle: try manager.trashItem(at: item, resultingItemURL: nil)
                case .duplicate:
                    let copyName = WorkspaceFileOperation.duplicateName(of: name) { manager.fileExists(atPath: from.appendingPathComponent($0).path) }
                    try manager.copyItem(at: item, to: from.appendingPathComponent(copyName))
                }
            } catch {
                return false
            }
        }
        return true
    }

    /// The application that opens the file and the file's extension; for a
    /// file of no extension, two single quotes, and for a folder, nothing.
    /// QUIRK: the extension is given for a file that is not there, and a folder is opened by Finder, as on
    /// macOS 27.0.1; pinned by WorkspaceTests.
    @objc(getInfoForFile:application:type:)
    func getInfoForFile(_ fullPath: String, application appName: AutoreleasingUnsafeMutablePointer<NSString?>?,
                        type: AutoreleasingUnsafeMutablePointer<NSString?>?) -> Bool {
        var isFolder: ObjCBool = false
        let exists = FileManager.default.fileExists(atPath: fullPath, isDirectory: &isFolder)
        let pathExtension = (fullPath as NSString).pathExtension
        guard exists else {
            appName?.pointee = nil
            type?.pointee = pathExtension as NSString
            return false
        }
        let url = URL(fileURLWithPath: fullPath)
        appName?.pointee = urlForApplication(toOpen: url)?.path as NSString?
        if isFolder.boolValue && !isFilePackage(atPath: fullPath) {
            type?.pointee = pathExtension as NSString
        } else {
            type?.pointee = (pathExtension.isEmpty ? "''" : pathExtension) as NSString
        }
        return true
    }

    /// The icon of the type: an identifier, an extension or a four-character code in single quotes.
    @objc(iconForFileType:) func icon(forFileType fileType: String) -> NSImage {
        icon(for: contentType(named: fileType) ?? .data)
    }

    @nonobjc private final func contentType(named name: String) -> UTType? {
        if name.count == 6, name.hasPrefix("'"), name.hasSuffix("'") {
            return UTType(tag: String(name.dropFirst().dropLast()), tagClass: UTTagClass(rawValue: "com.apple.ostype"), conformingTo: nil)
        }
        if name.contains("."), let type = UTType(name) { return type }
        return UTType(filenameExtension: name)
    }

    /// The type identifier of the file: its content type.
    @objc(typeOfFile:error:) func type(ofFile absoluteFilePath: String) throws -> String {
        let url = URL(fileURLWithPath: absoluteFilePath)
        guard FileManager.default.fileExists(atPath: absoluteFilePath) else {
            throw NSError(domain: NSCocoaErrorDomain, code: NSFileReadNoSuchFileError, userInfo: [NSFilePathErrorKey: absoluteFilePath])
        }
        let type = try url.resourceValues(forKeys: [.contentTypeKey]).contentType
        return (type ?? .data).identifier
    }

    /// The description of the type for the user, nil for a type not known.
    @objc(localizedDescriptionForType:) func localizedDescription(forType typeName: String) -> String? {
        guard let type = UTType(typeName), !type.isDynamic else { return nil }
        return type.localizedDescription
    }

    /// The extension files of the type usually have.
    @objc(preferredFilenameExtensionForType:) func preferredFilenameExtension(forType typeName: String) -> String? {
        UTType(typeName)?.preferredFilenameExtension
    }

    /// Whether some type of the extension is a kind of the type; case does not matter.
    @objc(filenameExtension:isValidForType:) func filenameExtension(_ filenameExtension: String, isValidForType typeName: String) -> Bool {
        guard let type = UTType(typeName) else { return false }
        return UTType.types(tag: filenameExtension.lowercased(), tagClass: .filenameExtension, conformingTo: nil).contains { $0.conforms(to: type) }
    }

    /// Whether the first type is a kind of the second; an unknown type conforms only to itself.
    @objc(type:conformsToType:) func type(_ firstTypeName: String, conformsToType secondTypeName: String) -> Bool {
        if firstTypeName == secondTypeName { return true }
        guard let first = UTType(firstTypeName), let second = UTType(secondTypeName), !first.isDynamic else { return false }
        return first.conforms(to: second)
    }
}
#endif
