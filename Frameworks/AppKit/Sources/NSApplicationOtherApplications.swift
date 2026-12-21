#if os(macOS)
import Foundation

/// The icon set for the application, if one was.
private nonisolated(unsafe) var setIcon: NSImage?

/// The icon used when none was set.
/// QUIRK: an application with no icon of its own reports a 128 by 128 point image with no name. Observed with
/// NSApplication.shared.applicationIconImage in a command-line program on macOS 27.0.1; pinned by ControllerTests.
private nonisolated(unsafe) let blankIcon = NSImage(size: NSSize(width: 128, height: 128))

@objc(NSApplicationOtherApplications) @implementation
extension NSApplication {
    /// Hides the other applications; there are none this application controls.
    @objc(hideOtherApplications:) func hideOtherApplications(_ sender: Any?) {}
    /// Shows the hidden applications; there are none this application controls.
    @objc(unhideAllApplications:) func unhideAllApplications(_ sender: Any?) {}
    /// Keeps the window a mouse-down would bring forward where it is; windows are not reordered on clicks here.
    @objc func preventWindowOrdering() {}

    /// The icon: the one set, or a blank one; setting nil goes back to the blank one.
    @objc var applicationIconImage: NSImage! {
        get { setIcon ?? blankIcon }
        set { setIcon = newValue }
    }
}
#endif
