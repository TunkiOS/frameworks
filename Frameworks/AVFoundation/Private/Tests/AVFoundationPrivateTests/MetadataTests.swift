import MediaFiles
import Testing
@testable import AVFoundationPrivate

@Suite struct MetadataNameTests {
    @Test func identifiersAreWrittenAndRead() {
        #expect(MetadataName(space: "itsk", text: "©nam").identifier == "itsk/%A9nam")
        #expect(MetadataName(space: "itsk", text: "©nam").number == 0xA96E616D)
        #expect(MetadataName(space: "mdta", text: "a b/c").identifier == "mdta/a%20b%2Fc")
        #expect(MetadataName("mdta/a%20b%2Fc")?.text == "a b/c")
        #expect(MetadataName(space: "org.id3", text: "TIT2").identifier == "id3/TIT2")
        #expect(MetadataName("id3/%01") == MetadataName(space: "org.id3", key: [1]))
        #expect(MetadataName("common/title")?.space == "comn")
        #expect(MetadataName("nothing") == nil)
        #expect(MetadataName(space: "uiso", number: 0x7469746C).identifier == "uiso/titl")
    }
    @Test func namesHaveCommonMeanings() {
        #expect(MetadataName("itsk/%A9alb")?.common == "albumName")
        #expect(MetadataName("udta/%A9day")?.common == "creationDate")
        #expect(MetadataName("mdta/com.apple.quicktime.location.ISO6709")?.common == "location")
        #expect(MetadataName("common/make")?.common == "make")
        #expect(MetadataName("itsk/tmpo")?.common == nil)
    }
    @Test func placesAreNotShared() {
        #expect(MetadataName("mdta/com.apple.quicktime.make")?.isForSharing == true)
        #expect(MetadataName("mdta/com.apple.quicktime.location.ISO6709")?.isForSharing == false)
        #expect(MetadataName("common/title")?.isForSharing == false)
    }
    @Test func tagsGoBothWays() {
        let title = MetadataEntry(MediaTag(key: "©nam", keySpace: .iTunes, value: .text("A")))
        #expect(title.name.identifier == "itsk/%A9nam" && title.format == "com.apple.itunes")
        #expect(title.tag == MediaTag(key: "©nam", keySpace: .iTunes, value: .text("A")))
        #expect(MetadataEntry(MediaTag(key: "titl", keySpace: .quickTimeUserData, value: .text("A"))).name.space == "uiso")
        #expect(MetadataEntry(MediaTag(key: "©nam", keySpace: .quickTimeUserData, value: .text("A"))).name.space == "udta")
        let common = MetadataEntry(name: MetadataName("common/title")!, value: .text("B"))
        #expect(common.tag?.key == "title")
    }
}

@Suite struct LanguageTests {
    @Test func codesBecomeTags() {
        #expect(Languages.tag("eng") == "en" && Languages.tag("und") == nil && Languages.tag(nil) == nil && Languages.tag("fr-CA") == "fr-CA")
        #expect(Languages.code("de-AT") == "deu" && Languages.code("en") == "eng" && Languages.code("qqq") == "qqq" && Languages.code("x") == "und")
    }
    @Test func exactLanguagesComeFirst() {
        let tags = ["fr-CA", nil, "en", "fr"]
        #expect(Languages.matches("fr", among: tags) == [3, 0])
        #expect(Languages.matches("fr_CA", among: tags) == [0, 3])
        #expect(Languages.sorted(tags, preferring: ["en", "fr"]) == [2, 3, 0])
        #expect(Languages.sorted(tags, preferring: ["ja"]).isEmpty)
    }
}

@Suite struct FileKindTests {
    @Test func typesCanBePlayed() {
        #expect(FileKind.canPlay("video/mp4") && FileKind.canPlay("video/mp4; codecs=\"avc1.42E01E, mp4a.40.2\"") && FileKind.canPlay("audio/mpeg"))
        #expect(!FileKind.canPlay("video/webm") && !FileKind.canPlay("video/mp4; codecs=\"xyz1\"") && !FileKind.canPlay("text/plain") && !FileKind.canPlay(""))
    }
    @Test func presetsSayWhatToMake() throws {
        #expect(ExportPlan(preset: "AVAssetExportPresetNothing") == nil)
        let small = try #require(ExportPlan(preset: "AVAssetExportPreset640x480"))
        let wide = small.size(width: 1920, height: 1080), tall = small.size(width: 1080, height: 1920), little = small.size(width: 320, height: 240)
        #expect(wide.width == 640 && wide.height == 360)
        #expect(tall.width == 360 && tall.height == 640)
        #expect(little.width == 320 && little.height == 240)
        #expect(ExportPlan(preset: "AVAssetExportPresetAppleM4A")?.pictures == ExportPlan.Pictures.none)
        #expect(ExportPlan(preset: "AVAssetExportPresetPassthrough")?.pictures == .asTheyAre)
        #expect(ExportPlan(preset: "AVAssetExportPresetHEVC1920x1080WithAlpha")?.needsAlpha == true)
        #expect(ExportPlan.names.allSatisfy { ExportPlan(preset: $0) != nil })
    }
}
