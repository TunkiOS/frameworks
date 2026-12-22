#if os(macOS)
import Foundation
import ObjectiveC
import UniformTypeIdentifiers

nonisolated(unsafe) private var wrapperIconKey: UInt8 = 0

@objc(NSExtensions) @implementation
extension FileWrapper {
    /// The icon set, else the icon of the type of a wrapper read from disk.
    /// QUIRK: a wrapper made in memory has no icon, a file read from disk its type's icon, and setting an icon keeps a copy of it; observed on macOS 27.0.1, pinned by ImageServicesTests.
    @objc var icon: NSImage? {
        get {
            if let icon = objc_getAssociatedObject(self, &wrapperIconKey) as? NSImage { return icon }
            guard let name = filename else { return nil }
            if isDirectory { return NSWorkspace.shared.icon(for: .folder) }
            return NSWorkspace.shared.icon(forFileType: (name as NSString).pathExtension)
        }
        set {
            objc_setAssociatedObject(self, &wrapperIconKey, newValue?.copy(), .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        }
    }
}
#endif
