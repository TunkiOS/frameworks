import MediaAccessibilityPrivate
import Testing

@Suite struct CaptionSettingsTests {
    @Test func startsWithTheDefaultProfile() {
        let settings = CaptionSettings()
        #expect(settings.activeProfileID == CaptionProfile.defaultID)
        #expect(settings.style(domain: 1) == .transparentBackground)
        #expect(settings.display(domain: 0) == .forcedOnly)
        #expect(settings.display(domain: 1) == .forcedOnly)
        #expect(settings.languages(domain: 1).isEmpty)
    }

    @Test func systemDomainUsesEveryValueAsItIs() {
        let settings = CaptionSettings()
        settings.setActiveProfile(id: "MACaptionProfile-OutlineText")
        let style = settings.style(domain: 0)
        #expect(style.relativeSize == .init(1, prefersContent: false))
        #expect(style.edge == .init(.none, prefersContent: false))
        #expect(style.windowOpacity.value == 0.5)
        #expect(!style.font(style: 0).prefersContent)
    }

    @Test(arguments: [1, 2, 3, -1]) func everyOtherDomainIsTheUsers(domain: Int) {
        let settings = CaptionSettings()
        settings.setActiveProfile(id: "MACaptionProfile-LargeText")
        #expect(settings.style(domain: domain) == .largeText)
    }

    @Test func scopesNestAndEnd() {
        let settings = CaptionSettings()
        settings.withProfile(id: "MACaptionProfile-Classic") {
            #expect(settings.activeProfileID == "MACaptionProfile-Classic")
            settings.withProfile(id: "no.such") {
                #expect(settings.activeProfileID == "no.such")
                #expect(settings.style(domain: 1).isCustomized)
                #expect(!settings.style(domain: 0).isCustomized)
            }
            #expect(settings.style(domain: 1) == .classic)
        }
        #expect(settings.activeProfileID == CaptionProfile.defaultID)
    }

    @Test func scopeEndsWhenTheBodyThrows() {
        struct Stop: Error {}
        let settings = CaptionSettings()
        #expect(throws: Stop.self) { try settings.withProfile(id: "MACaptionProfile-Classic") { throw Stop() } }
        #expect(settings.activeProfileID == CaptionProfile.defaultID)
    }

    @Test func settingAProfileOutlastsAScope() {
        let settings = CaptionSettings()
        settings.withProfile(id: "MACaptionProfile-Classic") { settings.setActiveProfile(id: "MACaptionProfile-LargeText") }
        #expect(settings.activeProfileID == "MACaptionProfile-LargeText")
    }

    @Test func displayIsKeptForEachDomain() {
        let settings = CaptionSettings()
        settings.setDisplay(.alwaysOn, domain: 1)
        #expect(settings.display(domain: 1) == .alwaysOn)
        #expect(settings.display(domain: 2) == .alwaysOn)
        #expect(settings.display(domain: 0) == .forcedOnly)
        settings.setDisplay(.automatic, domain: 0)
        #expect(settings.display(domain: 0) == .automatic)
    }

    @Test func latestLanguageComesFirst() {
        let settings = CaptionSettings()
        #expect(settings.addLanguage("en", domain: 1))
        #expect(settings.addLanguage("es-419", domain: 1))
        #expect(settings.languages(domain: 1) == ["es-419", "en"])
        #expect(settings.addLanguage("en", domain: 1))
        #expect(settings.languages(domain: 1) == ["en", "es-419"])
        #expect(settings.languages(domain: 0).isEmpty)
    }

    @Test(arguments: ["", "e", "-en", "en-", "en--US", "en_US", "en US", "123", "abcdefghi", "en-abcdefghi", "fr\u{e9}"])
    func rejectsWhatIsNoTag(text: String) {
        let settings = CaptionSettings()
        #expect(!settings.addLanguage(text, domain: 1))
        #expect(settings.languages(domain: 1).isEmpty)
    }

    @Test(arguments: ["en", "EN", "zh-Hant-TW", "es-419", "de-CH-1996", "sr-Latn", "yue"])
    func acceptsTags(text: String) {
        #expect(CaptionSettings.isLanguageTag(text))
    }
}
