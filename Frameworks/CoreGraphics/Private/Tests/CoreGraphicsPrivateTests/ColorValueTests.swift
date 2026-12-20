import Testing
@testable import CoreGraphicsPrivate

@Test func colorComponentRanges() throws {
    let srgb = try #require(ColorSpaceDescriptor(named: "kCGColorSpaceSRGB"))
    let value = try #require(ColorValue(space: srgb, components: [-0.2, 1.2, 0.4, 1.5]))
    #expect(value.components == [0, 1, 0.4, 1])
    #expect(value.withAlpha(-0.3).alpha == -0.3)
    #expect(ColorValue(space: srgb, components: [1]) == nil)
    #expect(ColorValue(space: srgb, components: [0, 0, 0, 1], contentHeadroom: 2) == nil)
}

@Test func colorHeadroomAndConversion() throws {
    let extended = try #require(ColorSpaceDescriptor(named: "kCGColorSpaceExtendedSRGB"))
    let value = try #require(ColorValue(space: extended, components: [-0.2, 1.2, 0.4, 0.5], contentHeadroom: 3))
    #expect(value.components == [-0.2, 1.2, 0.4, 0.5])
    #expect(value.withAlpha(0.25).contentHeadroom == 3)
    let gray = try #require(ColorSpaceDescriptor(named: "kCGColorSpaceGenericGray"))
    let rgb = try #require(ColorValue(space: gray, components: [0.75, 0.5])?.converted(to: extended))
    #expect(rgb.components == [0.75, 0.75, 0.75, 0.5])
    let indexed = try #require(ColorValue(space: ColorSpaceDescriptor(model: 5), components: [1, 0.5], indexedCount: 2))
    let rgba = try #require(indexed.rgba(indexedTable: [0, 255], base: gray))
    #expect(rgba.0 == 1 && rgba.1 == 1 && rgba.2 == 1 && rgba.3 == 0.5)
}
