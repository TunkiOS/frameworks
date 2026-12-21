#if os(macOS)
import AppKitPrivate
import Foundation
import ObjectiveC

/// What kind of item each is, for the service table.
private func itemKinds(_ items: [Any]) -> [SharedItemKind] {
    items.map { item in
        switch item {
        case is NSString, is NSAttributedString: return .text
        case let url as URL where url.isFileURL: return .file(pathExtension: url.pathExtension)
        case is URL: return .webURL
        case is NSImage: return .image
        default: return .other
        }
    }
}

private final class SharingServiceState {
    weak var delegate: NSSharingServiceDelegate?
    var title = ""
    var image = NSImage(size: NSSize(width: 32, height: 32))
    var alternateImage: NSImage?
    var menuItemTitle: String?
    var recipients: [String]?
    var subject: String?
    var handler: (() -> Void)?
    var entry: SharingServiceEntry?
}

@objc @implementation
extension NSSharingService {
    @nonobjc private var service = SharingServiceState()

    /// A service that runs the block.
    @objc(initWithTitle:image:alternateImage:handler:)
    init(title: String, image: NSImage, alternateImage: NSImage?, handler block: @escaping () -> Void) {
        super.init()
        service.title = title
        service.image = image
        // QUIRK: without an alternate picture the main one stands in, as
        // the system's did on macOS 27.0.1; pinned by SharingTests.
        service.alternateImage = alternateImage ?? image
        service.handler = block
    }

    /// The system's service of a table entry.
    @nonobjc static func named(_ entry: SharingServiceEntry) -> NSSharingService {
        let made = NSSharingService(title: entry.title, image: NSImage(size: NSSize(width: 32, height: 32)), alternateImage: nil) {}
        made.service.handler = nil
        made.service.alternateImage = nil
        made.service.entry = entry
        return made
    }

    /// Told how sharing goes.
    @objc weak var delegate: NSSharingServiceDelegate? {
        get { service.delegate }
        set { service.delegate = newValue }
    }

    /// The title.
    @objc var title: String { service.title }

    /// The picture.
    @objc var image: NSImage { service.image }

    /// The alternate picture.
    @objc var alternateImage: NSImage? { service.alternateImage }

    /// The menu item's title, the title until set.
    @objc var menuItemTitle: String {
        get { service.menuItemTitle ?? service.title }
        set { service.menuItemTitle = newValue }
    }

    /// Who a message goes to.
    @objc var recipients: [String]? {
        get { service.recipients }
        set { service.recipients = newValue }
    }

    /// A message's subject.
    @objc var subject: String? {
        get { service.subject }
        set { service.subject = newValue }
    }

    /// Nothing is posted here, so there is no body.
    @objc var messageBody: String? { nil }

    /// Nothing is posted here, so there is no link.
    @objc var permanentLink: URL? { nil }

    /// Nothing is posted here, so there is no account.
    @objc var accountName: String? { nil }

    /// Nothing is posted here, so there are no attachments.
    @objc var attachmentFileURLs: [URL]? { nil }

    /// A block service shares any list of items, a named one those its
    /// table entry takes; nil never.
    @objc(canPerformWithItems:) func canPerform(withItems items: [Any]?) -> Bool {
        guard let items else { return false }
        if service.handler != nil { return true }
        return service.entry?.canShare(itemKinds(items)) ?? false
    }

    /// Tells the delegate, shares, and tells it the outcome. A block
    /// service runs its block; Mail starts a message through a mailto:
    /// address; the other named services have nothing to share through here.
    @objc(performWithItems:) func perform(withItems items: [Any]) {
        let delegate = service.delegate
        delegate?.sharingService?(self, willShareItems: items)
        if let handler = service.handler {
            handler()
            delegate?.sharingService?(self, didShareItems: items)
            return
        }
        if service.entry?.name == "com.apple.share.Mail.compose", canPerform(withItems: items) {
            let body = items.compactMap { item -> String? in
                switch item {
                case let text as String: return text
                case let text as NSAttributedString: return text.string
                case let url as URL: return url.absoluteString
                default: return nil
                }
            }.joined(separator: "\n")
            if let url = SharingServiceCatalog.mailtoURL(recipients: service.recipients ?? [], subject: service.subject, body: body),
               NSWorkspace.shared.open(url) {
                delegate?.sharingService?(self, didShareItems: items)
                return
            }
        }
        let error = NSError(domain: NSCocoaErrorDomain, code: NSFeatureUnsupportedError)
        delegate?.sharingService?(self, didFailToShareItems: items, error: error)
    }
}

/// The entries NSSharingServiceLookup.m uses.
extension NSSharingService {
    @objc(_appKitSharingServiceNamed:) class func _appKitService(named name: String) -> NSSharingService? {
        SharingServiceCatalog.entry(named: name).map(NSSharingService.named)
    }

    @objc(_appKitSharingServicesForItems:) class func _appKitServices(for items: [Any]) -> [NSSharingService] {
        SharingServiceCatalog.entries.map(NSSharingService.named).filter { $0.canPerform(withItems: items) }
    }
}

private final class SharingServicePickerState {
    weak var delegate: NSSharingServicePickerDelegate?
    var items: [Any] = []
}

@objc @implementation
extension NSSharingServicePicker {
    @nonobjc private var picker = SharingServicePickerState()

    /// A picker for the items.
    @objc(initWithItems:) init(items: [Any]) {
        super.init()
        picker.items = items
    }

    /// Picks the services and hears the choice.
    @objc weak var delegate: NSSharingServicePickerDelegate? {
        get { picker.delegate }
        set { picker.delegate = newValue }
    }

    /// Works out the services the delegate offers. There is no picker to
    /// show them in, so the delegate hears that none was chosen.
    @objc(showRelativeToRect:ofView:preferredEdge:) func show(relativeTo rect: NSRect, of view: NSView, preferredEdge: NSRectEdge) {
        let proposed = NSSharingService._appKitServices(for: picker.items)
        _ = picker.delegate?.sharingServicePicker?(self, sharingServicesForItems: picker.items, proposedSharingServices: proposed)
        picker.delegate?.sharingServicePicker?(self, didChoose: nil)
    }

    /// Nothing is shown, so there is nothing to close.
    @objc func close() {}

    /// A new "Share…" item each time.
    @objc var standardShareMenuItem: NSMenuItem {
        NSMenuItem(title: "Share\u{2026}", action: NSSelectorFromString("_performStandardShareMenuItem:"), keyEquivalent: "")
    }
}
#endif
