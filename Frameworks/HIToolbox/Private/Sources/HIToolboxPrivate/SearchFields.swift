// The search field's calls and data tags over GraphiteControls' search field,
// and when the text of a field is accepted. HISearchField.h and HITextViews.h
// say what each does.

import GraphiteCore
import GraphiteControls
import GraphiteEvents
import GraphiteText

/// The events of a search field and of a field whose text is accepted. Each
/// goes to the field alone.
public enum TextFieldEvent {
    /// kEventTextAccepted
    public static let accepted = EventType(eventClass: "txfd", kind: 1)
    /// kEventSearchFieldCancelClicked
    public static let cancelClicked = EventType(eventClass: "srfd", kind: 1)
    /// kEventSearchFieldSearchClicked
    public static let searchClicked = EventType(eventClass: "srfd", kind: 2)

    /// The event a click on a part of a search field sends, if any.
    public static func clicked(part: Int16) -> EventType? {
        switch ControlPart(rawValue: part) {
        case .searchFieldCancel: return cancelClicked
        case .searchFieldMenu: return searchClicked
        default: return nil
        }
    }
}

public extension ControlModel {

    var isSearchField: Bool { custom == nil && control.kind == .searchField }

    /// Whether the field tells when its text is accepted: a combo box or a
    /// search field. The classic edit text control doesn't.
    var tellsAcceptedText: Bool { isSearchField || isComboBox }

    /// Whether a key accepts the text: Return, or Enter.
    func acceptsText(on character: UInt8) -> Bool {
        tellsAcceptedText && takesKeys && (character == 0x0D || character == 0x03)
    }

    /// The text counts as accepted as it is now.
    func noteAcceptedText() {
        acceptedText = tellsAcceptedText ? control.text : []
        hasTypedText = false
    }

    /// Whether the text changed since it was last accepted, or since the
    /// field got the focus.
    var hasUnacceptedText: Bool { tellsAcceptedText ? control.text != acceptedText : hasTypedText }

    /// Where the menu of a search field opens, for a window whose content
    /// starts at `origin`: below the field, from its left.
    func searchMenuCorner(origin: Point) -> Point {
        Point(v: control.bounds.bottom &+ origin.v, h: control.bounds.left &+ origin.h)
    }
}
