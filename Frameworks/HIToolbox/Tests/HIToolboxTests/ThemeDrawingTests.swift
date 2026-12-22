import HIToolbox
import HIToolboxHeaders
import Testing

// HITheme's drawing calls through the C interface, where no context is
// needed: the answers the system gives for missing arguments and unknown
// brushes, observed with a bitmap context on macOS 27.0.1.

private let parameterError: OSStatus = -50
// themeInvalidBrushErr, themeBadTextColorErr and resNotFound.
private let invalidBrush: OSStatus = -30560
private let badTextColor: OSStatus = -30563
private let resourceNotFound: OSStatus = -192

@Test func settingColorsWithoutContextDoesNothing() {
    #expect(HIThemeSetFill(ThemeBrush(kThemeBrushBlack), nil, nil, HIThemeOrientation(kHIThemeOrientationNormal)) == 0)
    #expect(HIThemeSetStroke(ThemeBrush(kThemeBrushBlack), nil, nil, HIThemeOrientation(kHIThemeOrientationNormal)) == 0)
    #expect(HIThemeSetTextFill(ThemeTextColor(kThemeTextColorBlack), nil, nil, HIThemeOrientation(kHIThemeOrientationNormal)) == 0)
}

@Test func unknownBrushesAreRefused() {
    #expect(HIThemeSetFill(0, nil, nil, HIThemeOrientation(kHIThemeOrientationNormal)) == invalidBrush)
    #expect(HIThemeSetStroke(1000, nil, nil, HIThemeOrientation(kHIThemeOrientationNormal)) == invalidBrush)
    #expect(HIThemeSetTextFill(1000, nil, nil, HIThemeOrientation(kHIThemeOrientationNormal)) == badTextColor)
    var color: Unmanaged<CGColor>?
    #expect(HIThemeBrushCreateCGColor(0, &color) == parameterError)
    #expect(HIThemeBrushCreateCGColor(1000, &color) == resourceNotFound)
    #expect(color == nil)
}

@Test func focusRectWithoutContextDoesNothing() {
    var rect = HIRect()
    rect.size.width = 10
    rect.size.height = 10
    #expect(HIThemeDrawFocusRect(&rect, true, nil, HIThemeOrientation(kHIThemeOrientationNormal)) == 0)
    #expect(HIThemeDrawFocusRect(nil, true, nil, HIThemeOrientation(kHIThemeOrientationNormal)) == parameterError)
    #expect(HIThemeBeginFocus(nil, HIThemeFocusRing(kHIThemeFocusRingOnly), nil) == parameterError)
    #expect(HIThemeEndFocus(nil) == parameterError)
}

@Test func drawingWithoutContextIsRefused() {
    var rect = HIRect()
    rect.size.width = 60
    rect.size.height = 20
    var button = HIThemeButtonDrawInfo()
    button.kind = ThemeButtonKind(kThemePushButton)
    #expect(HIThemeDrawButton(&rect, &button, nil, HIThemeOrientation(kHIThemeOrientationNormal), nil) == parameterError)
    #expect(HIThemeDrawButton(&rect, nil, nil, HIThemeOrientation(kHIThemeOrientationNormal), nil) == parameterError)
    var placard = HIThemePlacardDrawInfo()
    #expect(HIThemeDrawPlacard(&rect, &placard, nil, HIThemeOrientation(kHIThemeOrientationNormal)) == parameterError)
}
