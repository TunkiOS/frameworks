#if os(macOS)
import AppKitPrivate
import Foundation

extension NSImage {
    /// The system's image of the name, made at the size and with the
    /// template flag the system's has, and registered under the name so
    /// that later lookups give the same image. Nil for a name that is not
    /// the system's. The images have no pictures yet: they are blank.
    @nonobjc static func systemImage(named name: String) -> NSImage? {
        guard let entry = SystemImages.image(named: name) else { return nil }
        let image = NSImage(size: NSSize(width: entry.width, height: entry.height))
        image.isTemplate = entry.isTemplate
        _ = image.setName(NSImage.Name(name))
        return image
    }
}
#endif
