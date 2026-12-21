#if os(macOS)
import AppKitPrivate
import Foundation
import ObjectiveC

/// What an alert keeps besides its window.
private final class AlertState {
    var messageText = ""
    var informativeText = ""
    var icon: NSImage?
    var buttons: [NSButton] = []
    var implicitButton: NSButton?
    var style: NSAlert.Style = .warning
    var showsHelp = false
    var helpAnchor: NSHelpManager.AnchorName?
    weak var delegate: NSAlertDelegate?
    var accessoryView: NSView?
    var showsSuppressionButton = false
    var suppressionButton: NSButton?
    var helpButton: NSButton?
    var window: NSPanel?
    var messageField: NSTextField?
    var informativeField: NSTextField?
    var iconView: NSImageView?
    var buttonStack: NSStackView?
    /// Made by the older factory: the buttons answer as the alert panel functions do.
    var panelAnswers = false
    /// The handler of the sheet shown, if any.
    var sheetHandler: ((NSApplication.ModalResponse) -> Void)?
}

/// The sizes of an alert's panel, in points.
private enum AlertMetrics {
    static let width: CGFloat = 260
    static let margin: CGFloat = 20
    static let gap: CGFloat = 16
    static let iconSide: CGFloat = 64
    static let buttonHeight: CGFloat = 28
    static let buttonSpacing: CGFloat = 6
    static let stackInset: CGFloat = 16
}

@objc @implementation
extension NSAlert {
    @nonobjc private var state = AlertState()

    /// An alert of the error's description, recovery suggestion and options.
    /// QUIRK: the alert is critical, as the system's was on macOS 27.0.1; pinned by AlertTests.
    @nonobjc static func make(error: Error) -> NSAlert {
        let alert = NSAlert()
        let error = error as NSError
        alert.messageText = error.localizedDescription
        alert.informativeText = error.localizedRecoverySuggestion ?? ""
        for option in error.localizedRecoveryOptions ?? [] { alert.addButton(withTitle: option) }
        alert.alertStyle = .critical
        return alert
    }

    /// The headline.
    @objc var messageText: String {
        get { state.messageText }
        set { state.messageText = newValue }
    }

    /// The text under the headline.
    @objc var informativeText: String {
        get { state.informativeText }
        set { state.informativeText = newValue }
    }

    /// The picture, the application's icon until one is set; nil sets it back.
    @objc var icon: NSImage! {
        get { state.icon ?? NSApplication.shared.applicationIconImage ?? NSImage.imageNamed(NSImage.Name("NSApplicationIcon")) ?? NSImage(size: NSSize(width: 128, height: 128)) }
        set { state.icon = newValue }
    }

    /// Adds a button whose answer counts on from NSAlertFirstButtonReturn.
    /// The first answers Return, one titled Cancel answers Escape and one
    /// titled Don't Save answers Command-D.
    /// QUIRK: these key equivalents are those the system's buttons had on macOS 27.0.1; pinned by AlertTests.
    @objc(addButtonWithTitle:) func addButton(withTitle title: String) -> NSButton {
        let button = NSButton.button(title: title, target: self, action: #selector(_appKitAlertButtonPressed(_:)))
        button.tag = NSApplication.ModalResponse.alertFirstButtonReturn.rawValue + state.buttons.count
        if state.buttons.isEmpty {
            button.keyEquivalent = "\r"
        } else if title == "Cancel" {
            button.keyEquivalent = "\u{1b}"
        } else if title == "Don't Save" || title == "Don\u{2019}t Save" {
            button.keyEquivalent = "d"
            button.keyEquivalentModifierMask = NSEvent.ModifierFlags.command
        }
        state.buttons.append(button)
        return button
    }

    /// The buttons added, or the OK button the alert shows when none were.
    /// QUIRK: with none added there is one OK button whose answer is 0, as on macOS 27.0.1; pinned by AlertTests.
    @objc var buttons: [NSButton] {
        if !state.buttons.isEmpty { return state.buttons }
        if let implicit = state.implicitButton { return [implicit] }
        let button = NSButton.button(title: "OK", target: self, action: #selector(_appKitAlertButtonPressed(_:)))
        button.tag = 0
        button.keyEquivalent = "\r"
        state.implicitButton = button
        return [button]
    }

    /// The kind of message.
    @objc var alertStyle: NSAlert.Style {
        get { state.style }
        set { state.style = newValue }
    }

    /// Whether the help button shows.
    @objc var showsHelp: Bool {
        get { state.showsHelp }
        set { state.showsHelp = newValue }
    }

    /// The anchor the help button opens.
    @objc var helpAnchor: NSHelpManager.AnchorName? {
        get { state.helpAnchor }
        set { state.helpAnchor = newValue }
    }

    /// The object asked to show help.
    @objc weak var delegate: NSAlertDelegate? {
        get { state.delegate }
        set { state.delegate = newValue }
    }

    /// The caller's view above the buttons.
    @objc var accessoryView: NSView? {
        get { state.accessoryView }
        set { state.accessoryView = newValue }
    }

    /// Whether the check box shows.
    @objc var showsSuppressionButton: Bool {
        get { state.showsSuppressionButton }
        set { state.showsSuppressionButton = newValue }
    }

    /// The check box, made the first time it is asked for, off.
    /// QUIRK: it exists whether or not it shows, as on macOS 27.0.1; pinned by AlertTests.
    @objc var suppressionButton: NSButton? {
        if let button = state.suppressionButton { return button }
        let button = NSButton.checkbox(title: "Do not show this message again", target: nil, action: nil)
        state.suppressionButton = button
        return button
    }

    /// The panel, made the first time.
    @objc var window: NSWindow { panel }

    @nonobjc private final var panel: NSPanel {
        if let window = state.window { return window }
        let window = NSPanel(contentRect: NSRect(x: 0, y: 0, width: AlertMetrics.width, height: 176),
                             styleMask: [.titled, .fullSizeContentView], backing: .buffered, defer: true)
        window.isReleasedWhenClosed = false
        window.titleVisibility = .hidden
        window.titlebarAppearsTransparent = true
        state.window = window
        return window
    }

    /// Places the icon, the texts, the accessory view, the check box and
    /// the buttons from the bottom of the panel up, and sizes the panel.
    /// With no informative text and no accessory view, the icon and the
    /// headline are centred; otherwise they sit at the left.
    @objc func layout() {
        let window = panel
        guard let content = window.contentView else { return }
        for view in content.subviews { view.removeFromSuperview() }
        let width = AlertMetrics.width
        let textWidth = width - 2 * AlertMetrics.margin
        let centred = state.informativeText.isEmpty && state.accessoryView == nil

        // The buttons: side by side when there are one or two, else one above the other.
        let buttons = self.buttons
        let stacked = buttons.count > 2
        let stack = NSStackView()
        stack.orientation = stacked ? .vertical : .horizontal
        stack.spacing = stacked ? AlertMetrics.buttonSpacing : 8
        let stackWidth = width - 2 * AlertMetrics.stackInset
        let stackHeight = stacked
            ? CGFloat(buttons.count) * AlertMetrics.buttonHeight + CGFloat(buttons.count - 1) * AlertMetrics.buttonSpacing
            : AlertMetrics.buttonHeight
        stack.frame = NSRect(x: AlertMetrics.stackInset, y: AlertMetrics.stackInset, width: stackWidth, height: stackHeight)
        let across = stacked ? stackWidth : (stackWidth - CGFloat(buttons.count - 1) * 8) / CGFloat(buttons.count)
        for (index, button) in buttons.enumerated() {
            button.removeFromSuperview()
            stack.addSubview(button)
            if stacked {
                // The first button is the topmost; the second, often Cancel, the lowest.
                let row = index == 0 ? buttons.count - 1 : (index == 1 ? 0 : buttons.count - index)
                button.frame = NSRect(x: 0, y: CGFloat(row) * (AlertMetrics.buttonHeight + AlertMetrics.buttonSpacing), width: across, height: AlertMetrics.buttonHeight)
            } else {
                // The first button is the rightmost.
                let column = buttons.count - 1 - index
                button.frame = NSRect(x: CGFloat(column) * (across + 8), y: 0, width: across, height: AlertMetrics.buttonHeight)
            }
        }
        state.buttonStack = stack

        var top = stack.frame.maxY
        var placed: [NSView] = []
        if let accessory = state.accessoryView {
            let size = accessory.frame.size
            accessory.setFrameOrigin(NSPoint(x: ((width - size.width) / 2).rounded(), y: top + AlertMetrics.gap))
            top = accessory.frame.maxY
            placed.append(accessory)
        }
        if state.showsSuppressionButton, let check = suppressionButton {
            let size = check.fittingSize
            check.frame = NSRect(x: AlertMetrics.margin + 2, y: top + AlertMetrics.gap, width: max(size.width, 16), height: 16)
            top = check.frame.maxY
            placed.append(check)
        }
        let informative = NSTextField.wrappingLabel(string: state.informativeText)
        informative.font = NSFont.systemFont(ofSize: 13)
        informative.alignment = centred ? NSTextAlignment.center : NSTextAlignment.natural
        if state.informativeText.isEmpty {
            informative.isHidden = true
            informative.frame = NSRect(x: AlertMetrics.margin, y: 172, width: 4, height: 16)
        } else {
            let height = textHeight(state.informativeText, font: informative.font, width: textWidth)
            informative.frame = NSRect(x: AlertMetrics.margin, y: top + AlertMetrics.gap, width: textWidth, height: height)
            top = informative.frame.maxY
        }
        let message = NSTextField.wrappingLabel(string: state.messageText)
        message.font = NSFont.boldSystemFont(ofSize: 13)
        message.alignment = centred ? NSTextAlignment.center : NSTextAlignment.natural
        let messageHeight = textHeight(state.messageText, font: message.font, width: textWidth)
        message.frame = NSRect(x: AlertMetrics.margin, y: top + (state.informativeText.isEmpty ? AlertMetrics.gap : 10), width: textWidth, height: messageHeight)
        top = message.frame.maxY
        let iconView = NSImageView.imageView(image: icon)
        let iconX = centred ? ((width - AlertMetrics.iconSide) / 2).rounded() : AlertMetrics.margin
        iconView.frame = NSRect(x: iconX, y: top + AlertMetrics.gap, width: AlertMetrics.iconSide, height: AlertMetrics.iconSide)
        top = iconView.frame.maxY

        content.addSubview(iconView)
        content.addSubview(message)
        content.addSubview(informative)
        for view in placed.reversed() { content.addSubview(view) }
        content.addSubview(stack)
        if state.showsHelp {
            let help = state.helpButton ?? NSButton.button(title: "?", target: self, action: #selector(_appKitAlertHelpPressed(_:)))
            help.frame = NSRect(x: width - AlertMetrics.margin - 21, y: top - 21, width: 21, height: 21)
            state.helpButton = help
            content.addSubview(help)
        }
        state.messageField = message
        state.informativeField = informative
        state.iconView = iconView

        var frame = window.frame
        let height = top + AlertMetrics.margin
        frame.origin.y += frame.height - height
        frame.size = NSSize(width: width, height: height)
        window.setFrame(frame, display: false)
    }

    @nonobjc private final func textHeight(_ text: String, font: NSFont?, width: CGFloat) -> CGFloat {
        guard !text.isEmpty else { return 16 }
        let attributes: [NSAttributedString.Key: Any] = font.map { [.font: $0] } ?? [:]
        let bounds = (text as NSString).boundingRect(with: NSSize(width: width, height: .greatestFiniteMagnitude),
                                                     options: [.usesLineFragmentOrigin], attributes: attributes)
        return max(16, bounds.height.rounded(.up))
    }

    /// Lays the alert out, runs its panel as the application's modal window
    /// and answers with the button pressed.
    @objc func runModal() -> NSApplication.ModalResponse {
        layout()
        let window = panel
        window.center()
        let response = NSApplication.shared.runModal(for: window)
        window.orderOut(nil)
        return response
    }

    /// Lays the alert out and shows it as a sheet of the window.
    @objc(beginSheetModalForWindow:completionHandler:)
    func beginSheetModal(for sheetWindow: NSWindow, completionHandler handler: ((NSApplication.ModalResponse) -> Void)? = nil) {
        layout()
        let window = panel
        state.sheetHandler = handler
        sheetWindow.beginSheet(window) { [weak self] response in
            window.orderOut(nil)
            let handler = self?.state.sheetHandler
            self?.state.sheetHandler = nil
            handler?(response)
        }
    }
}

extension NSAlert {
    /// The alert +alertWithError: answers.
    @objc(_appKitAlertWithError:) class func _appKitAlert(error: Error) -> NSAlert { make(error: error) }

    /// A button of the alert was pressed: the sheet or the modal run ends with its answer.
    @objc(buttonPressed:) func _appKitAlertButtonPressed(_ sender: Any?) {
        guard let button = sender as? NSButton else { return }
        let response = NSApplication.ModalResponse(rawValue: button.tag)
        let window = self.window
        if let parent = window.sheetParent {
            parent.endSheet(window, returnCode: response)
        } else if NSApplication.shared.modalWindow === window {
            NSApplication.shared.stopModal(withCode: response)
        } else {
            window.orderOut(nil)
        }
    }

    /// The help button was pressed: the delegate is asked first, then the help anchor is opened.
    @objc(_appKitAlertHelpPressed:) func _appKitAlertHelpPressed(_ sender: Any?) {
        if delegate?.alertShowHelp?(self) == true { return }
        if let anchor = helpAnchor { NSHelpManager.shared.openHelpAnchor(anchor, inBook: nil) }
    }

    /// The alert of the older factory and of the panel functions: a
    /// default button ("OK" when it has no title), then the other, then the
    /// alternate, answering 1, -1 and 0.
    /// QUIRK: this order and these answers are those of the system on macOS 27.0.1; pinned by AlertTests.
    @objc(_appKitPanelAlertWithTitle:message:defaultButton:alternateButton:otherButton:style:)
    class func _appKitPanelAlert(title: String?, message: String?, defaultButton: String?, alternateButton: String?, otherButton: String?, style: Int) -> NSAlert {
        let alert = NSAlert()
        alert.messageText = title ?? ""
        alert.informativeText = message ?? ""
        alert.alertStyle = NSAlert.Style(rawValue: UInt(style)) ?? .warning
        alert.addButton(withTitle: defaultButton ?? "OK").tag = 1
        if let otherButton { alert.addButton(withTitle: otherButton).tag = -1 }
        if let alternateButton { alert.addButton(withTitle: alternateButton).tag = 0 }
        return alert
    }

    /// Shows the alert as a sheet and sends the delegate the selector with
    /// the alert, the answer and the context, as -alertDidEnd:returnCode:contextInfo: has them.
    @objc(_appKitBeginSheetModalForWindow:modalDelegate:didEndSelector:contextInfo:)
    func _appKitBeginSheetModal(for window: NSWindow, modalDelegate delegate: Any?, didEnd didEndSelector: Selector?, contextInfo: UnsafeMutableRawPointer?) {
        beginSheetModal(for: window) { [self] response in
            guard let target = delegate as AnyObject?, let selector = didEndSelector, target.responds(to: selector) else { return }
            typealias DidEnd = @convention(c) (AnyObject, Selector, NSAlert, Int, UnsafeMutableRawPointer?) -> Void
            let method = unsafeBitCast(target.method(for: selector), to: DidEnd.self)
            method(target, selector, self, response.rawValue, contextInfo)
        }
    }
}
#endif
