import HIToolboxPrivate
import Testing

// Expectations recorded from the system's HIToolbox on macOS 27.0.1 (arm64)
// through GetThemeMetric, GetThemeMenu*, CopyThemeIdentifier,
// HIThemeGetTextColorForThemeBrush and HIThemeGetUIFontType.

@Test func metricsCoverEveryThemeMetric() {
    #expect(ThemeMetrics.metric(0) == 15)        // scroll bar width
    #expect(ThemeMetrics.metric(1) == 11)        // small scroll bar width
    #expect(ThemeMetrics.metric(13) == -1)       // disclosure triangle's tick offset
    #expect(ThemeMetrics.metric(63) == 18)       // menu excess text height
    #expect(ThemeMetrics.metric(64) == 9)
    #expect(ThemeMetrics.metric(65) == 3)
    #expect(ThemeMetrics.metric(67) == 22)
    #expect(ThemeMetrics.metric(69) == 6)
    #expect(ThemeMetrics.metric(140) == 18)
    #expect(ThemeMetrics.metric(141) == 25)
}

@Test func unknownMetricStoresZero() {
    #expect(ThemeMetrics.metric(-1) == nil)
    #expect(ThemeMetrics.metric(142) == nil)
    #expect(ThemeMetrics.metric(Int(UInt32.max)) == nil)
}

@Test func menuSpacing() {
    #expect(ThemeMetrics.menuSeparatorHeight == 11)
    #expect(ThemeMetrics.menuTitleExtra(isSquished: false) == 20)
    #expect(ThemeMetrics.menuTitleExtra(isSquished: true) == 15)
}

@Test func menuItemExtraFollowsTheLowBits() {
    #expect(ThemeMetrics.menuItemExtra(0)! == (6, 10))
    #expect(ThemeMetrics.menuItemExtra(1)! == (6, 28))
    #expect(ThemeMetrics.menuItemExtra(2)! == (2, 10))
    #expect(ThemeMetrics.menuItemExtra(3)! == (2, 10))
    #expect(ThemeMetrics.menuItemExtra(4)! == (6, 28))
    #expect(ThemeMetrics.menuItemExtra(5) == nil)
    #expect(ThemeMetrics.menuItemExtra(0xFF) == nil)
    #expect(ThemeMetrics.menuItemExtra(0x8001)! == (6, 28))   // with an icon
    #expect(ThemeMetrics.menuItemExtra(0x0100)! == (6, 10))   // at the top
    #expect(ThemeMetrics.menuItemExtra(0x21)! == (6, 28))
    #expect(ThemeMetrics.menuItemExtra(0x11)! == (6, 24))
    #expect(ThemeMetrics.menuItemExtra(0x41)! == (6, 24))
    #expect(ThemeMetrics.menuItemExtra(0x84)! == (6, 24))
    #expect(ThemeMetrics.menuItemExtra(0x13)! == (2, 10))
}

@Test func identifierIsBlueAqua() {
    #expect(ThemeMetrics.identifier == "com.apple.theme.appearance.aqua.blue")
}

@Test func textColorForBrushPairsActiveAndInactive() {
    for brush: Int16 in 1 ... 6 {
        let active = ThemeMetrics.textColor(forBrush: brush, isActive: true)
        let inactive = ThemeMetrics.textColor(forBrush: brush, isActive: false)
        let expected = (brush + 1) / 2 * 2 - 1
        #expect(active.stored == expected && active.status == .noError)
        #expect(inactive.stored == expected + 1 && inactive.status == .noError)
    }
    #expect(ThemeMetrics.textColor(forBrush: 48, isActive: false).stored == 47)
    #expect(ThemeMetrics.textColor(forBrush: 48, isActive: true).stored == 47)
}

@Test func textColorForBrushStoresZeroForRealBrushes() {
    for brush: Int16 in [-5, -1, 7, 47, 49, 59] {
        let answer = ThemeMetrics.textColor(forBrush: brush, isActive: true)
        #expect(answer.stored == 0 && answer.status == .noAppropriateBrush)
    }
    for brush: Int16 in [-12, -6, 0, 60, 65] {
        let answer = ThemeMetrics.textColor(forBrush: brush, isActive: false)
        #expect(answer.stored == nil && answer.status == .noAppropriateBrush)
    }
}

@Test func uiFontTypeCoversEveryThemeFont() {
    let expected: [UInt16: Int32] = [
        0: 2, 1: 4, 2: 5, 3: 8, 4: 3, 5: 9, 6: 10, 7: 19, 8: 20,
        100: 11, 101: 12, 102: 13, 103: 14, 104: 15, 105: 16, 106: 17, 107: 18, 108: 21, 109: 6,
        1000: 1000, 1001: 1001, 1002: 1002, 1004: 12, 1005: 1005, 1006: 1006,
    ]
    for font in UInt16.min ... UInt16.max {
        #expect(ThemeMetrics.uiFontType(font) == expected[font] ?? -1)
    }
}
