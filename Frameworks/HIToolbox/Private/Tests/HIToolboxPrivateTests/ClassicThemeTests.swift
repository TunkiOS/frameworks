import Testing
import Graphite2D
import GraphiteAppearance
import GraphiteCore
@testable import HIToolboxPrivate

@Suite struct ClassicThemeTests {

    @Test func tabStyles() throws {
        #expect(try #require(ClassicTheme.tab(style: 0)) == (false, .active))
        #expect(try #require(ClassicTheme.tab(style: 1)) == (false, .pressed))
        #expect(try #require(ClassicTheme.tab(style: 3)) == (true, .active))
        #expect(try #require(ClassicTheme.tab(style: 4)) == (true, .inactive))
        #expect(try #require(ClassicTheme.tab(style: 6)) == (true, .unavailable))
        #expect(ClassicTheme.tab(style: 7) == nil)
    }

    @Test func menuAndButtonValues() {
        #expect(ClassicTheme.isSelected(menuState: 1))
        #expect(!ClassicTheme.isSelected(menuState: 0) && !ClassicTheme.isSelected(menuState: 3))
        #expect(!ClassicTheme.isOn(buttonValue: 0))
        #expect(ClassicTheme.isOn(buttonValue: 1) && ClassicTheme.isOn(buttonValue: 2))
    }

    @Test func trackEnableStates() {
        #expect(ClassicTheme.trackState(enable: 0) == .active)
        #expect(ClassicTheme.trackState(enable: 1) == .unavailable)
        #expect(ClassicTheme.trackState(enable: 2) == .unavailable)
        #expect(ClassicTheme.trackState(enable: 3) == .inactive)
        #expect(ClassicTheme.hasNothingToScroll(enable: 2) && !ClassicTheme.hasNothingToScroll(enable: 1))
    }

    @Test func normalizingKeepsColorsAndFonts() {
        let state = ThemePortState(foreColor: RGBColor(red: 1, green: 2, blue: 3), backColor: .black,
                                   penSize: Point(v: 4, h: 5), penMode: 11, textFont: 3, textFace: 1, textSize: 12,
                                   textMode: 0)
        let normal = state.normalized
        #expect(normal.backColor == .white && normal.penSize == Point(v: 1, h: 1))
        #expect(normal.penMode == 8 && normal.textMode == 1)
        #expect(normal.foreColor == state.foreColor && normal.textFont == 3 && normal.textSize == 12)
    }
}
