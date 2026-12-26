// How a view's text is laid out and the image it shows, for the HIView
// calls: they are the Control Manager's font style and content underneath.

import GraphiteCore
import GraphiteControls

public extension ControlModel {

    // QUIRK: Mac OS X 10.5.8 (PowerPC) took a layout of the text, even one
    // there isn't (99), for push buttons, check boxes, static text and group
    // boxes, and answered errDataNotSupported for edit text, scroll bars, user
    // panes, image views, scroll views and a program's own views. Observed
    // through the HIViewSetText calls (HIViewControls-macos-10.5.8-ppc.txt in
    // Graphite's ReferenceTests); pinned by ViewContentTests. Radio buttons
    // and the group boxes with a button go with those, which is our choice.
    /// Whether HIViewSetTextHorizontalFlush and the calls like it are for it.
    var hasTextLayout: Bool {
        guard custom == nil else { return false }
        switch control.kind {
        case .button, .checkBox, .radioButton, .staticText, .groupBox, .secondaryGroupBox, .checkGroupBox, .popUpGroupBox: return true
        default: return false
        }
    }

    /// HIViewSetTextHorizontalFlush: left (0), center (1), right (2) or the
    /// view's own (3). Any other leaves it. False for a view without text to
    /// lay out.
    func setTextFlush(_ flush: UInt32) -> Bool {
        guard hasTextLayout else { return false }
        switch flush {
        case 0: control.fontStyle.justification = -2 // teFlushLeft
        case 1: control.fontStyle.justification = 1 // teCenter
        case 2: control.fontStyle.justification = -1 // teFlushRight
        case 3:
            control.fontStyle.flags.remove(.justification)
            return true
        default: return true
        }
        control.fontStyle.flags.insert(.justification)
        return true
    }

    /// HIViewSetTextFont for no font: the view's own. False for a view
    /// without text to lay out.
    func resetTextFont() -> Bool {
        guard hasTextLayout else { return false }
        control.fontStyle.flags.subtract([.font, .themeFont, .face, .size, .addsSize, .addsToMetaFont])
        return true
    }

    /// Whether a view without a best size of its own is none at all, not the
    /// size it has.
    // QUIRK: Mac OS X 10.5.8 (PowerPC) gave a width and height of 0, where the
    // view is, for user panes, group boxes and a program's view that doesn't
    // say. Observed through HIViewGetOptimalBounds (HIView- and
    // HIViewControls-macos-10.5.8-ppc.txt in Graphite's ReferenceTests);
    // pinned by ViewContentTests.
    var hasNoOptimalSize: Bool {
        if custom != nil { return true }
        switch control.kind {
        case .userPane, .groupBox, .secondaryGroupBox, .checkGroupBox, .popUpGroupBox: return true
        default: return false
        }
    }
}

public extension ControlContent {

    /// The Core Foundation object the content is, which the view and those
    /// who copy it own: an image (134), a resource's name (135) or a file's
    /// URL (136). 0 for the others.
    var object: UInt { (134 ... 136).contains(type) ? address : 0 }

    /// Whether the record holds all of it: a type and creator (137) is two
    /// numbers, and there is room for one.
    var isWhole: Bool { type != 137 }
}
