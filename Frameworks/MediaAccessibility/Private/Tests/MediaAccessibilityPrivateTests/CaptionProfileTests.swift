import MediaAccessibilityPrivate
import Testing

// The values are the ones macOS 27.0 answers inside MACaptionAppearanceExecuteBlockForProfileID for each profile.
@Suite struct CaptionProfileTests {
    @Test func systemProfilesAreListedInOrder() {
        #expect(CaptionProfile.builtIn.map(\.id) == [
            "MACaptionProfile-Classic", "MACaptionProfile-LargeText", "MACaptionProfile-OutlineText", "MACaptionProfile-Default",
        ])
        #expect(CaptionProfile.builtIn.map(\.name) == ["Classic", "Large Text", "Outline Text", "Transparent Background"])
        #expect(CaptionProfile.builtIn.allSatisfy { !$0.isCustomized && $0.faces.count == CaptionProfile.fontStyleCount })
    }

    @Test func startingStyle() {
        let style = CaptionProfile.transparentBackground
        #expect(style.foreground == .init(.white, prefersContent: true))
        #expect(style.background == .init(.black, prefersContent: false))
        #expect(style.window == .init(.black, prefersContent: true))
        #expect(style.foregroundOpacity == .init(1, prefersContent: true))
        #expect(style.backgroundOpacity == .init(0, prefersContent: false))
        #expect(style.windowOpacity == .init(0.5, prefersContent: false))
        #expect(style.cornerRadius == .init(8, prefersContent: false))
        #expect(style.relativeSize == .init(1, prefersContent: true))
        #expect(style.edge == .init(.none, prefersContent: true))
        #expect(style.strokeWidth == 0)
    }

    @Test func facesOfTheStartingStyle() {
        let names = (0..<8).map { CaptionProfile.transparentBackground.font(style: $0).face.name }
        #expect(names == [
            ".AppleSystemUIFontMedium", ".AppleSystemUIFontMonospaced-Regular", "IowanOldStyle-Bold", "Menlo-Bold",
            "TrebuchetMS-Bold", "AvenirNext-Medium", ".SavoyeLetPlainCC", "Copperplate-Bold",
        ])
        #expect(CaptionProfile.transparentBackground.font(style: 1).face.usage == "CTFontSystemUIMonospacedRegular")
        #expect(CaptionProfile.transparentBackground.font(style: 0).face.usage == nil)
        #expect(CaptionProfile.transparentBackground.font(style: 3).prefersContent)
    }

    @Test(arguments: [-1, 8, 100]) func unknownKindOfFontIsTheSystemFont(style: Int) {
        let font = CaptionProfile.transparentBackground.font(style: style)
        #expect(font.face == .system)
        #expect(!font.prefersContent)
    }

    @Test func classicIsMonospacedOnBlack() {
        let style = CaptionProfile.classic
        #expect((0..<8).allSatisfy { style.font(style: $0).face == .monospaced })
        #expect(style.backgroundOpacity == .init(1, prefersContent: true))
        #expect(style.background.prefersContent)
        #expect(style.windowOpacity == .init(0, prefersContent: false))
        #expect(style.cornerRadius.value == 0)
    }

    @Test func largeTextKeepsItsSize() {
        let style = CaptionProfile.largeText
        #expect(style.relativeSize == .init(1.5, prefersContent: false))
        #expect(style.cornerRadius.value == 10)
        #expect(style.font(style: 0).face == .system)
        #expect(style.font(style: 2).face.name == "IowanOldStyle-Bold")
        #expect(style.windowOpacity.value == 0.5)
    }

    @Test func outlineTextHasAnOutline() {
        let style = CaptionProfile.outlineText
        #expect(style.edge == .init(.uniform, prefersContent: true))
        #expect(style.strokeWidth == 3)
        #expect(style.font(style: 4).strokeWidth == 3)
        #expect(style.relativeSize == .init(1.5, prefersContent: true))
        #expect(style.windowOpacity.value == 0)
    }

    @Test func unknownProfile() {
        let style = CaptionProfile.named("no.such")
        #expect(style.id == "no.such")
        #expect(style.name == nil)
        #expect(style.isCustomized)
        #expect(style.backgroundOpacity == .init(1, prefersContent: false))
        #expect(style.windowOpacity == .init(1, prefersContent: false))
        #expect(style.cornerRadius.value == 0)
        #expect(style.edge == .init(.undefined, prefersContent: false))
        #expect(!style.foreground.prefersContent && !style.relativeSize.prefersContent)
        #expect(style.font(style: 0).face.name == ".AppleSystemUIFontMedium")
        #expect(!style.font(style: 0).prefersContent)
    }

    @Test func namedFindsTheSystemProfiles() {
        #expect(CaptionProfile.named("MACaptionProfile-Classic") == .classic)
        #expect(CaptionProfile.named(CaptionProfile.defaultID) == .transparentBackground)
    }

    @Test func withoutContentPreferenceKeepsTheValues() {
        let style = CaptionProfile.outlineText.withoutContentPreference
        #expect(style.edge == .init(.uniform, prefersContent: false))
        #expect(style.relativeSize == .init(1.5, prefersContent: false))
        #expect(!style.font(style: 2).prefersContent)
        #expect(!style.foreground.prefersContent && !style.window.prefersContent && !style.foregroundOpacity.prefersContent)
    }
}
