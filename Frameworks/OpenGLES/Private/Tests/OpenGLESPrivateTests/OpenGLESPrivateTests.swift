import Testing
@testable import OpenGLESPrivate

@Suite struct OpenGLESPrivateTests {
    @Test func functionsHaveOtherNamesElsewhere() {
        #expect(EngineFunctions.names(for: "glDrawArrays") == ["glDrawArrays"])
        #expect(EngineFunctions.names(for: "glGenVertexArraysOES") == ["glGenVertexArraysOES", "glGenVertexArrays"])
        #expect(EngineFunctions.names(for: "glFenceSyncAPPLE") == ["glFenceSyncAPPLE", "glFenceSync"])
        #expect(EngineFunctions.names(for: "glDiscardFramebufferEXT") == ["glDiscardFramebufferEXT", "glInvalidateFramebuffer"])
    }

    @Test func versionsBeginAsOnIOS() {
        #expect(ContextDescription.version(api: 1, engine: "X") == "OpenGL ES-CM 1.1 (X)")
        #expect(ContextDescription.version(api: 2, engine: "X") == "OpenGL ES 2.0 (X)")
        #expect(ContextDescription.version(api: 3, engine: "X") == "OpenGL ES 3.0 (X)")
        #expect(ContextDescription.shadingLanguageVersion(api: 1) == nil)
        #expect(ContextDescription.shadingLanguageVersion(api: 3) == "OpenGL ES GLSL ES 3.00")
    }

    @Test func extensionsAreAddedOnce() {
        #expect(ContextDescription.extensions(adding: ["GL_A", "GL_B"], to: "GL_C GL_B") == "GL_A GL_C GL_B")
        #expect(ContextDescription.extensions(adding: ["GL_A"], to: "") == "GL_A")
    }

    @Test func framesWaitForTheDisplay() {
        let early = FramePace.wait(now: 10.005, last: 10)
        #expect(abs(early.shown - 10.016166) < 0.0001 && abs(early.seconds - 0.011166) < 0.0001)
        #expect(FramePace.wait(now: 10.0165, last: 10).seconds == 0)
        #expect(FramePace.wait(now: 50, last: 0) == (0, 50))
    }

    @Test func shadersAreFitted() {
        #expect(ShaderSource.fitted("#ifdef A\nint a;\n#else // no A\n#endif\n") == nil)
        #expect(ShaderSource.fitted("#ifdef A\nint a;\n#endif]\nint b;") == "#ifdef A\nint a;\n#endif\nint b;")
        #expect(ShaderSource.fitted("#extension GL_X : enable\nint a;") == nil)
        #expect(ShaderSource.fitted("#version 100\nint a;\n#extension GL_X : enable\nint b;")
            == "#version 100\n#ifdef GL_X\n#extension GL_X : enable\n#endif\nint a;\n\nint b;")
    }

    @Test func blocksAreInMortonOrder() {
        let square = (0..<4).flatMap { row in (0..<4).map { PVRTCTexture.index(column: $0, row: row, columns: 4, rows: 4) } }
        #expect(square == [0, 2, 8, 10, 1, 3, 9, 11, 4, 6, 12, 14, 5, 7, 13, 15])
        #expect((0..<4).map { PVRTCTexture.index(column: $0, row: 1, columns: 4, rows: 2) } == [1, 3, 5, 7])
        #expect((0..<4).map { PVRTCTexture.index(column: 1, row: $0, columns: 2, rows: 4) } == [2, 3, 6, 7])
    }

    /// Blocks with the same two colors everywhere: opaque red, and opaque blue.
    private func texture(weights: UInt32, special: Bool = false, bits: Int, side: Int = 8) -> [UInt8]? {
        let colors: UInt32 = 0x8000_0000 | 31 << 16 | 0x8000 | 31 << 10 | (special ? 1 : 0)
        var bytes: [UInt8] = []
        for _ in 0..<side * side * bits / 64 { for word in [weights, colors] { withUnsafeBytes(of: word.littleEndian) { bytes += $0 } } }
        return bytes.withUnsafeBytes { PVRTCTexture($0, width: side, height: side, bitsPerPixel: bits)?.pixels(width: side, height: side) }
    }

    @Test func weightsBlendTheColors() throws {
        let pixels = try #require(texture(weights: 0xE4E4_E4E4, bits: 4))
        #expect(Array(pixels[0..<16]) == [255, 0, 0, 255, 159, 0, 95, 255, 95, 0, 159, 255, 0, 0, 255, 255])
        let clear = try #require(texture(weights: 0xE4E4_E4E4, special: true, bits: 4))
        #expect(Array(clear[0..<16]) == [255, 0, 0, 255, 127, 0, 127, 255, 127, 0, 127, 0, 0, 0, 255, 255])
        let two = try #require(texture(weights: 0xAAAA_AAAA, bits: 2, side: 16))
        #expect(Array(two[0..<8]) == [255, 0, 0, 255, 0, 0, 255, 255])
    }

    @Test func brokenTexturesAreRefused() {
        #expect([UInt8](repeating: 0, count: 31).withUnsafeBytes { PVRTCTexture($0, width: 8, height: 8, bitsPerPixel: 4) } == nil)
        #expect([UInt8](repeating: 0, count: 99).withUnsafeBytes { PVRTCTexture($0, width: 6, height: 8, bitsPerPixel: 4) } == nil)
        #expect([UInt8](repeating: 0, count: 32).withUnsafeBytes { PVRTCTexture($0, width: 1, height: 1, bitsPerPixel: 2) }?.pixels(width: 1, height: 1).count == 4)
    }
}
