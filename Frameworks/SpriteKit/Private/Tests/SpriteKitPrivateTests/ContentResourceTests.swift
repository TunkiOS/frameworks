import Foundation
import SpriteCore
import Testing
@testable import SpriteKitPrivate

// Lookups as the system's SpriteKit makes them, observed on macOS 27 on a display of scale 2.

/// A new folder holding the files, with the given contents or empty.
private func folder(_ files: [String: Data]) throws -> URL {
    let root = FileManager.default.temporaryDirectory.appendingPathComponent("ContentResourceTests-" + UUID().uuidString)
    for (name, data) in files {
        let url = root.appendingPathComponent(name)
        try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        try data.write(to: url)
    }
    return root
}

@Test func findsImagesAtTheDisplayScale() throws {
    let root = try folder(["hero.png": Data(), "hero@2x.png": Data(), "photo.jpg": Data(), "Levels/tile.png": Data()])
    defer { try? FileManager.default.removeItem(at: root) }
    let finder = ResourceFinder(directories: [root], scale: 2)
    #expect(finder.image(named: "hero")?.url.lastPathComponent == "hero@2x.png" && finder.image(named: "hero")?.scale == 2)
    #expect(finder.image(named: "hero.png")?.url.lastPathComponent == "hero@2x.png")
    #expect(ResourceFinder(directories: [root], scale: 1).image(named: "hero")?.url.lastPathComponent == "hero.png")
    #expect(finder.image(named: "photo")?.url.lastPathComponent == "photo.jpg")
    #expect(finder.image(named: "Levels/tile") != nil && finder.image(named: "tile") == nil && finder.image(named: "HERO") == nil)
    #expect(ResourceFinder.scale(ofFileName: "hero@3x.png") == 3 && ResourceFinder.scale(ofFileName: "hero.png") == 1)
}

@Test func sharesImagesByFile() {
    final class Count: @unchecked Sendable { var value = 0 }
    let count = Count()
    let key = "ContentResourceTests-" + UUID().uuidString
    let first = SharedImages.image(forKey: key) { count.value += 1; return PixelBuffer(width: 3, height: 3) }
    let second = SharedImages.image(forKey: key) { count.value += 1; return PixelBuffer(width: 7, height: 7) }
    // Nothing is read until the pixels are needed, then once for both.
    #expect(!first.isLoaded && count.value == 0)
    #expect(second.pixels?.width == 3 && first.isLoaded && count.value == 1)
    let texture = TextureStore.shared.texture(of: first)
    #expect(texture != nil && texture == TextureStore.shared.texture(of: second) && texture?.size == [3, 3])
    #expect(TextureStore.shared.texture(of: DeferredImage { nil }) == nil)
}

@Test func findsAtlasEntries() throws {
    let description: [String: Any] = ["format": "APPL", "version": 1, "images": [
        ["path": "a.1.png", "size": "{8, 15}", "subimages": [
            ["name": "ee.png", "textureRect": "{{1, 8}, {6, 6}}", "textureRotated": false, "spriteOffset": "{0, 0}", "spriteSourceSize": "{6, 6}"],
            ["name": "dd.png", "textureRect": "{{1, 1}, {5, 5}}", "textureRotated": false, "spriteOffset": "{0, 0}", "spriteSourceSize": "{5, 5}"]]],
        ["path": "a.1@2x.png", "size": "{12, 12}", "subimages": [
            ["name": "dd@2x.png", "textureRect": "{{1, 1}, {10, 10}}", "textureRotated": false, "spriteOffset": "{0, 0}", "spriteSourceSize": "{10, 10}"],
            ["name": "turned.png", "textureRect": "{{1, 1}, {2, 4}}", "textureRotated": true, "spriteOffset": "{0, 0}", "spriteSourceSize": "{4, 2}"]]],
    ]]
    let plist = try PropertyListSerialization.data(fromPropertyList: description, format: .xml, options: 0)
    let root = try folder(["a.atlasc/a.plist": plist])
    defer { try? FileManager.default.removeItem(at: root) }
    let atlas = try #require(CompiledAtlas(folder: root.appendingPathComponent("a.atlasc")))
    #expect(atlas.textureNames == ["dd.png", "dd@2x.png", "ee.png", "turned.png"])
    #expect(atlas.entry(named: "dd", scale: 2)?.fileName == "dd@2x.png")
    #expect(atlas.entry(named: "dd", scale: 1)?.fileName == "dd.png")
    // A listed name is taken as it is, unless the lookup asks for the display's variant.
    #expect(atlas.entry(named: "dd.png", scale: 2)?.fileName == "dd.png")
    #expect(atlas.entry(named: "dd.png", scale: 2, exact: false)?.fileName == "dd@2x.png")
    #expect(atlas.entry(named: "ee", scale: 2)?.fileName == "ee.png" && atlas.entry(named: "ee@2x", scale: 2) == nil)
    let ee = try #require(atlas.entry(named: "ee", scale: 2))
    #expect(ee.frame == Rect(x: 1, y: 8, width: 6, height: 6) && !ee.isTransformed && ee.page.lastPathComponent == "a.1.png")
    #expect(atlas.entry(named: "turned", scale: 2)?.isTransformed == true)
    #expect(atlas.entry(named: "missing", scale: 2) == nil)
    #expect(CompiledAtlas(folder: root.appendingPathComponent("none.atlasc")) == nil)
}

@Test func matchesTextureNames() {
    let names = ["k1", "k2.png", "k3@2x.png", "k4@3x.png", "k4.png"]
    #expect(TextureNames.match("k1", in: names, scale: 2) == "k1")
    #expect(TextureNames.match("k2", in: names, scale: 2) == "k2.png")
    #expect(TextureNames.match("k3", in: names, scale: 1) == "k3@2x.png" && TextureNames.match("k3.png", in: names, scale: 1) == "k3@2x.png")
    #expect(TextureNames.match("k4", in: names, scale: 2) == "k4.png" && TextureNames.match("k4", in: names, scale: 3) == "k4@3x.png")
    #expect(TextureNames.match("k4@3x", in: names, scale: 1) == "k4@3x.png" && TextureNames.match("k2@2x", in: names, scale: 2) == nil)
    #expect(TextureNames.match("k5", in: names, scale: 2) == nil)
}
