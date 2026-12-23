import Testing
@testable import CoreVideoPrivate

private func wish(_ values: [String: AttributeValue]) -> BufferAttributes { BufferAttributes(values) }
private func code(_ name: PixelFormatCode) -> AttributeValue { .number(Double(name.number)) }
private func resolve(_ wishes: [String: AttributeValue]...) throws(AttributeError) -> [String: AttributeValue] {
    try BufferAttributes.resolve(wishes.map(wish), known: PixelFormat.standard).values
}

@Test func wishesAreJoined() throws {
    let all = AttributeValue.list(PixelFormat.standard.map { code($0.code) })
    #expect(try resolve() == ["PixelFormatType": all])
    #expect(try resolve(["Width": .number(10)], ["Height": .number(20)]) == ["Width": .number(10), "Height": .number(20), "PixelFormatType": all])
    #expect(try resolve(["BytesPerRowAlignment": .number(64)], ["BytesPerRowAlignment": .number(48)])["BytesPerRowAlignment"] == .number(192))
    #expect(try resolve(["ExtendedPixelsLeft": .number(3)], ["ExtendedPixelsLeft": .number(5)])["ExtendedPixelsLeft"] == .number(5))
    #expect(try resolve(["zork": .number(1)])["zork"] == nil)
    #expect(try resolve(["OpenGLCompatibility": .number(0)])["OpenGLCompatibility"] == nil)
    #expect(try resolve(["IOSurfaceProperties": .record([:])], ["IOSurfaceProperties": .record(["a": .number(1)])])["IOSurfaceProperties"]
        == .record(["a": .number(1)]))
}

@Test func formatsAreThoseThatAllWant() throws {
    let two = AttributeValue.list([code("420v"), code("BGRA")])
    #expect(try resolve(["PixelFormatType": two], ["PixelFormatType": .list([code("BGRA"), code("2vuy"), code("420v")])])["PixelFormatType"] == two)
    #expect(try resolve(["PixelFormatType": code("BGRA")])["PixelFormatType"] == .list([code("BGRA")]))
    #expect(try resolve(["CGImageCompatibility": .number(1)])["PixelFormatType"]
        == .list([code("L008"), code("L016"), code("BGRA"), .number(32), .number(24), code("L00f"), code("RGfA")]))
}

@Test func wishesThatContradict() {
    #expect(throws: AttributeError.conflict("Width")) { try resolve(["Width": .number(1)], ["Width": .number(2)]) }
    #expect(throws: AttributeError.conflict("PixelFormatType")) { try resolve(["PixelFormatType": code("BGRA")], ["PixelFormatType": code("420v")]) }
    #expect(throws: AttributeError.badValue("Width")) { try resolve(["Width": .other("wide")]) }
    #expect(throws: AttributeError.conflict("IOSurfaceProperties")) {
        try resolve(["IOSurfaceProperties": .record(["a": .number(1)])], ["IOSurfaceProperties": .record(["a": .number(2)])])
    }
}

@Test func surfacesAreMadeForOtherProcessors() {
    #expect(wish(["IOSurfaceProperties": .record([:])]).needSurface)
    #expect(wish(["MetalCompatibility": .number(1)]).needSurface)
    #expect(wish(["IOSurfaceCoreAnimationCompatibility": .number(1)]).needSurface)
    #expect(!wish(["MetalCompatibility": .number(0), "IOSurfaceOpenGLTextureCompatibility": .number(1)]).needSurface)
}

@Test func compatibility() throws {
    let format = try format("BGRA"), shape = BufferShape(rows: [448], offsets: [0], isPlanar: false, edges: Edges(left: 2))
    func allow(_ values: [String: AttributeValue], surface: Bool = false) -> Bool {
        wish(values).allow(width: 100, height: 50, code: "BGRA", format: format, layout: shape, surface: surface)
    }
    #expect(allow([:]) && allow(["Width": .number(100), "Height": .number(50)]) && !allow(["Width": .number(99)]))
    #expect(allow(["PixelFormatType": .list([code("420v"), code("BGRA")])]) && !allow(["PixelFormatType": code("420v")]))
    #expect(allow(["BytesPerRowAlignment": .number(64)]) && !allow(["BytesPerRowAlignment": .number(256)]))
    #expect(allow(["ExtendedPixelsLeft": .number(1)]) && !allow(["ExtendedPixelsLeft": .number(3)]))
    #expect(!allow(["MetalCompatibility": .number(1)]) && allow(["MetalCompatibility": .number(1)], surface: true))
    #expect(allow(["OpenGLCompatibility": .number(1)]) && !allow(["OpenGLESCompatibility": .number(1)]))
}
