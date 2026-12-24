// The Appearance Manager's QuickDraw interface, as GraphiteAppearance's
// drawing needs it: what its constants mean, and the port settings
// GetThemeDrawingState saves and NormalizeThemeDrawingState sets.

import Graphite2D
import GraphiteAppearance
import GraphiteCore

public enum ClassicTheme {

    /// ThemeTabStyle: whether the tab is the front one, and its state.
    /// nil for a style past kThemeTabFrontUnavailable.
    public static func tab(style: UInt16) -> (isFront: Bool, state: ThemeDrawState)? {
        switch style {
        case 0: return (false, .active)
        case 1: return (false, .pressed)
        case 2: return (false, .inactive)
        case 3: return (true, .active)
        case 4: return (true, .inactive)
        case 5: return (false, .unavailable)
        case 6: return (true, .unavailable)
        default: return nil
        }
    }

    /// ThemeMenuState: kThemeMenuSelected highlights the title or item.
    public static func isSelected(menuState: UInt16) -> Bool { menuState == 1 }

    /// ThemeButtonValue: kThemeButtonOn and kThemeButtonMixed both draw the
    /// button set.
    public static func isOn(buttonValue: UInt16) -> Bool { buttonValue == 1 || buttonValue == 2 }

    /// ThemeTrackEnableState as a drawing state: kThemeTrackDisabled and
    /// kThemeTrackNothingToScroll draw unavailable, kThemeTrackInactive
    /// inactive.
    public static func trackState(enable: UInt8) -> ThemeDrawState {
        switch enable {
        case 1, 2: return .unavailable
        case 3: return .inactive
        default: return .active
        }
    }

    /// kThemeTrackNothingToScroll: a scroll bar whose arrows do nothing.
    public static func hasNothingToScroll(enable: UInt8) -> Bool { enable == 2 }
}

/// What GetThemeDrawingState saves of a port, and SetThemeDrawingState
/// puts back.
public struct ThemePortState: Hashable, Sendable {
    public var foreColor: RGBColor
    public var backColor: RGBColor
    public var penSize: Point
    public var penMode: Int16
    public var textFont: Int16
    public var textFace: Int16
    public var textSize: Int16
    public var textMode: Int16

    public init(foreColor: RGBColor, backColor: RGBColor, penSize: Point, penMode: Int16, textFont: Int16,
                textFace: Int16, textSize: Int16, textMode: Int16) {
        self.foreColor = foreColor
        self.backColor = backColor
        self.penSize = penSize
        self.penMode = penMode
        self.textFont = textFont
        self.textFace = textFace
        self.textSize = textSize
        self.textMode = textMode
    }

    /// patCopy and srcOr, the modes NormalizeThemeDrawingState sets.
    public static let patternCopy: Int16 = 8
    public static let sourceOr: Int16 = 1

    /// NormalizeThemeDrawingState's settings: a white background, a 1 by 1
    /// pen in patCopy, and srcOr text; the rest stays.
    public var normalized: ThemePortState {
        var state = self
        state.backColor = .white
        state.penSize = Point(v: 1, h: 1)
        state.penMode = Self.patternCopy
        state.textMode = Self.sourceOr
        return state
    }
}
