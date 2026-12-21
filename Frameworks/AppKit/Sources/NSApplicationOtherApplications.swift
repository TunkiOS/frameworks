#if os(macOS)
import AppKitPrivate
import Foundation

/// The icon set for the application, if one was.
private nonisolated(unsafe) var setIcon: NSImage?

/// The side of the icon used when none was set, in points.
private let blankIconSide: CGFloat = 128

@objc(NSApplicationOtherApplications) @implementation
extension NSApplication {
    /// Hides the other applications; there are none this application controls.
    @objc(hideOtherApplications:) func hideOtherApplications(_ sender: Any?) {}
    /// Shows the hidden applications; there are none this application controls.
    @objc(unhideAllApplications:) func unhideAllApplications(_ sender: Any?) {}
    /// Keeps the window a mouse-down would bring forward where it is; windows are not reordered on clicks here.
    @objc func preventWindowOrdering() {}

    /// The icon: a copy of the one set, else the icon file the bundle names, else a blank one; setting nil goes back
    /// to those. The dock service is given the picture.
    /// QUIRK: an application with no icon of its own reports a 128 by 128 point image with no name, and an icon set is
    /// kept as a copy; observed with NSApplication.shared.applicationIconImage in a command-line program on macOS
    /// 27.0.1, pinned by ControllerTests and DockTileTests.
    @objc var applicationIconImage: NSImage! {
        get { setIcon ?? Self.bundleIcon() }
        set {
            var rect = NSRect(origin: .zero, size: newValue?.size ?? .zero)
            let picture = newValue?.cgImage(forProposedRect: &rect, context: nil, hints: nil)
            setIcon = newValue.map { source in
                picture.map { NSImage(cgImage: $0, size: source.size) } ?? NSImage(size: source.size)
            }
            DockTileSinks.current.setPicture(picture)
        }
    }

    /// The icon file the bundle names, or a blank image.
    @nonobjc private static func bundleIcon() -> NSImage {
        let bundle = Bundle.main
        if let name = bundle.object(forInfoDictionaryKey: "CFBundleIconFile") as? String {
            let file = (name as NSString).pathExtension.isEmpty ? name + ".icns" : name
            if let path = bundle.path(forResource: file, ofType: nil), let icon = NSImage(contentsOfFile: path) { return icon }
        }
        return NSImage(size: NSSize(width: blankIconSide, height: blankIconSide))
    }
}
#endif
