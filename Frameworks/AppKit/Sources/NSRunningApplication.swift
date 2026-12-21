#if os(macOS)
import Darwin
import Foundation

/// What is known of a process: read through libproc when it is asked for.
enum ProcessTable {
    /// Every process identifier of the system.
    static func allProcesses() -> [pid_t] {
        let count = proc_listallpids(nil, 0)
        guard count > 0 else { return [] }
        var pids = [pid_t](repeating: 0, count: Int(count) * 2)
        let filled = pids.withUnsafeMutableBytes { proc_listallpids($0.baseAddress, Int32($0.count)) }
        return Array(pids.prefix(Int(max(filled, 0)))).filter { $0 > 0 }
    }

    /// The path of the program a process runs.
    static func executablePath(of pid: pid_t) -> String? {
        var buffer = [CChar](repeating: 0, count: 4 * Int(MAXPATHLEN))
        let length = proc_pidpath(pid, &buffer, UInt32(buffer.count))
        guard length > 0 else { return nil }
        return String(decoding: buffer.prefix(Int(length)).map { UInt8(bitPattern: $0) }, as: UTF8.self)
    }

    /// When a process started, and its owner.
    static func info(of pid: pid_t) -> (start: Date, uid: uid_t)? {
        var info = proc_bsdinfo()
        let size = Int32(MemoryLayout<proc_bsdinfo>.size)
        guard proc_pidinfo(pid, PROC_PIDTBSDINFO, 0, &info, size) == size else { return nil }
        let start = Date(timeIntervalSince1970: TimeInterval(info.pbi_start_tvsec) + TimeInterval(info.pbi_start_tvusec) / 1_000_000)
        return (start, info.pbi_uid)
    }

    /// Whether a process is still there.
    static func isAlive(_ pid: pid_t) -> Bool { kill(pid, 0) == 0 || errno == EPERM }

    /// The application bundle a program lies in: the outermost .app folder of its path.
    static func bundleURL(forExecutable path: String) -> URL? {
        let parts = path.split(separator: "/", omittingEmptySubsequences: false)
        guard let index = parts.firstIndex(where: { $0.hasSuffix(".app") }) else { return nil }
        return URL(fileURLWithPath: parts[...index].joined(separator: "/"), isDirectory: true)
    }
}

private final class RunningApplicationState {
    var pid: pid_t = 0
    var executableURL: URL?
    var bundleURL: URL?
    var bundle: Bundle?
    var launchDate: Date?
}

@objc @implementation
extension NSRunningApplication {
    @nonobjc private var running = RunningApplicationState()

    /// The running application of a process, nil when there is none.
    @nonobjc static func make(pid: pid_t) -> NSRunningApplication? {
        guard pid > 0, ProcessTable.isAlive(pid) else { return nil }
        let application = NSRunningApplication()
        let state = application.running
        state.pid = pid
        let path = pid == getpid() ? Bundle.main.executablePath ?? ProcessTable.executablePath(of: pid) : ProcessTable.executablePath(of: pid)
        state.executableURL = path.map { URL(fileURLWithPath: $0) }
        state.bundleURL = path.flatMap(ProcessTable.bundleURL(forExecutable:))
        state.bundle = pid == getpid() ? Bundle.main : state.bundleURL.flatMap(Bundle.init(url:))
        state.launchDate = ProcessTable.info(of: pid)?.start
        return application
    }

    @nonobjc private final var isCurrent: Bool { running.pid == getpid() }

    /// Whether the process has ended.
    @objc(terminated) var isTerminated: Bool {
        @objc(isTerminated) get { !ProcessTable.isAlive(running.pid) }
    }

    /// Whether the application has finished launching: this one once its run loop runs, any other always.
    @objc(finishedLaunching) var isFinishedLaunching: Bool {
        @objc(isFinishedLaunching) get { isCurrent ? NSApplication.shared.isRunning : true }
    }

    /// Whether the application is hidden; known only for this process.
    @objc(hidden) var isHidden: Bool {
        @objc(isHidden) get { isCurrent && NSApplication.shared.isHidden }
    }

    /// Whether the application is active; known only for this process.
    @objc(active) var isActive: Bool {
        @objc(isActive) get { isCurrent && NSApplication.shared.isActive }
    }

    /// Whether the application owns the menu bar: this one when it is active.
    @objc var ownsMenuBar: Bool { isActive }

    /// This process's policy, or for another application, regular when its bundle has no LSUIElement or LSBackgroundOnly.
    @objc var activationPolicy: NSApplication.ActivationPolicy {
        if isCurrent { return NSApplication.shared.activationPolicy() }
        guard let info = running.bundle?.infoDictionary else { return .prohibited }
        func flag(_ key: String) -> Bool { (info[key] as? NSNumber)?.boolValue ?? (info[key] as? String).map { $0 == "1" || $0.lowercased() == "yes" } ?? false }
        if flag("LSBackgroundOnly") { return .prohibited }
        return flag("LSUIElement") ? .accessory : .regular
    }

    /// The bundle's display name, else its name, else the program's name.
    @objc var localizedName: String? {
        let info = running.bundle?.localizedInfoDictionary ?? [:]
        let base = running.bundle?.infoDictionary ?? [:]
        for key in ["CFBundleDisplayName", "CFBundleName"] {
            if let name = (info[key] ?? base[key]) as? String, !name.isEmpty { return name }
        }
        return running.bundleURL?.deletingPathExtension().lastPathComponent ?? running.executableURL?.lastPathComponent
    }

    /// The bundle's identifier.
    @objc var bundleIdentifier: String? { running.bundle?.bundleIdentifier }

    /// The bundle's location.
    @objc var bundleURL: URL? { running.bundleURL ?? (isCurrent ? Bundle.main.bundleURL : nil) }

    /// The program's location.
    @objc var executableURL: URL? { running.executableURL }

    /// The process identifier.
    @objc var processIdentifier: pid_t { running.pid }

    /// When the process started.
    @objc var launchDate: Date? { running.launchDate }

    /// The application's icon: this application's, or for another the workspace's icon of its bundle.
    @objc var icon: NSImage? {
        if isCurrent { return NSApplication.shared.applicationIconImage }
        return running.bundleURL.map { NSWorkspace.shared.icon(forFile: $0.path) }
    }

    /// The architecture of this process, or for another, the machine's.
    @objc var executableArchitecture: Int {
        #if arch(arm64)
        return Int(CPU_TYPE_ARM64)
        #else
        return Int(CPU_TYPE_X86_64)
        #endif
    }

    /// Hides this application.
    @objc func hide() -> Bool {
        guard isCurrent else { return false }
        NSApplication.shared.hide(nil)
        return true
    }

    /// Shows this application.
    @objc func unhide() -> Bool {
        guard isCurrent else { return false }
        NSApplication.shared.unhide(nil)
        return true
    }

    /// Activates this application.
    @objc(activateFromApplication:options:) func activate(from application: NSRunningApplication, options: NSApplication.ActivationOptions = []) -> Bool {
        activate(options: options)
    }

    /// Activates this application.
    @objc(activateWithOptions:) func activate(options: NSApplication.ActivationOptions = []) -> Bool {
        guard isCurrent else { return false }
        NSApplication.shared.activate(ignoringOtherApps: true)
        return true
    }

    /// Sends the process SIGTERM.
    @objc func terminate() -> Bool { kill(running.pid, SIGTERM) == 0 }

    /// Sends the process SIGKILL.
    @objc func forceTerminate() -> Bool { kill(running.pid, SIGKILL) == 0 }

    /// The user's running processes whose bundle has the identifier.
    @objc(runningApplicationsWithBundleIdentifier:) class func runningApplications(withBundleIdentifier bundleIdentifier: String) -> [NSRunningApplication] {
        NSWorkspace.shared.runningApplications.filter { $0.bundleIdentifier == bundleIdentifier }
    }

    /// This process.
    @objc(currentApplication) class var current: NSRunningApplication { make(pid: getpid())! }

    /// There are no automatically terminable applications to end.
    @objc class func terminateAutomaticallyTerminableApplications() {}
}

/// The entry NSRunningApplicationFactory.m uses.
extension NSRunningApplication {
    @objc(_appKitRunningApplicationWithProcessIdentifier:) class func _appKitRunningApplication(processIdentifier pid: pid_t) -> NSRunningApplication? {
        make(pid: pid)
    }
}
#endif
