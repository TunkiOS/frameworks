import Testing
@testable import GLKitPrivate

// Numbers without a source are worked out by hand. The others are what Apple's GLKit gives on macOS 27.0.

private func isNear(_ left: [Double], _ right: [Double], _ tolerance: Double = 1e-5) -> Bool {
    left.count == right.count && zip(left, right).allSatisfy { abs($0 - $1) <= tolerance * max(1, abs($1)) }
}
private let half = 0.5.squareRoot()
private let perspective = Matrix(size: 4, [1.5, 0, 0, 0, 0, 2, 0, 0, 0, 0, -1.2, -1, 0, 0, -2.2, 0])

@Suite struct MatrixTests {
    @Test func inverse() throws {
        let matrix = Matrix(size: 4, [2.0, 0, 0, 0, 0, 3, 1, 0, 0, 0, 4, 0, 5, 6, 7, 1])
        let inverse = try #require(matrix.inverse)
        #expect(isNear(inverse.values, [0.5, 0, 0, 0, 0, 1.0 / 3, -1.0 / 12, 0, 0, 0, 0.25, 0, -2.5, -2, -1.25, 1]))
        let general = Matrix(size: 4, [1.0, 2, 3, 4, 2, 1, 5, 1, 0, 3, 1, 2, 7, 1, 1, 1])
        #expect(isNear((general * general.inverse!).values, Matrix.identity(4).values, 1e-12))
        #expect(isNear(Matrix(size: 3, [2.0, 0, 0, 0, 3, 1, 5, 6, 1]).inverse!.values, [0.5, 0, 0, -5.0 / 6, -1.0 / 3, 1.0 / 3, 2.5, 2, -1]))
        // The first number is 0, so that rows have to be exchanged.
        #expect(Matrix(size: 2, [0.0, 1, 1, 0]).inverse == Matrix(size: 2, [0.0, 1, 1, 0]))
    }

    @Test func noInverse() {
        #expect(Matrix(size: 4, (0..<16).map(Double.init)).inverse == nil)
        #expect(Matrix(size: 3, [1.0, 2, 3, 4, 5, 6, 7, 8, 9]).inverse == nil)
        #expect(Matrix(size: 3, [1.0, 2, 3, 2, 1, 5, 0, 3, 1]).inverse == nil)
        #expect(Matrix(size: 4, [Double](repeating: 0, count: 16)).inverse == nil)
        #expect(Matrix(size: 2, [Double.nan, 0, 0, 1]).inverse == nil)
    }

    @Test(arguments: [1e-3, 1e-12, 1e12]) func scaleDoesNotMatter(_ scale: Double) throws {
        let inverse = try #require(Matrix.scale(scale, scale, scale).inverse)
        #expect(isNear(inverse.values, Matrix.scale(1 / scale, 1 / scale, 1 / scale).values))
    }

    @Test func shapes() {
        let matrix = Matrix(size: 4, (1...16).map(Double.init))
        #expect(matrix.corner(2).values == [1, 2, 5, 6] && matrix.corner(3).values == [1, 2, 3, 5, 6, 7, 9, 10, 11])
        #expect(matrix.transposed.values == [1, 5, 9, 13, 2, 6, 10, 14, 3, 7, 11, 15, 4, 8, 12, 16])
    }

    @Test func rotations() {
        #expect(isNear(Matrix.rotation(.pi / 2, 0, 0, 5) * [1, 0, 0, 1], [0, 1, 0, 1], 1e-12))
        #expect(isNear(Matrix.rotation(.pi / 2, 1, 0, 0) * [0, 1, 0, 1], [0, 0, 1, 1], 1e-12))
        #expect(isNear(Matrix.rotation(.pi / 2, 0, 2, 0) * [0, 0, 1, 1], [1, 0, 0, 1], 1e-12))
    }

    @Test func projecting() throws {
        let window = Projection.project([1, 2, -3], model: .identity(4), projection: perspective, viewport: [10, 20, 300, 200])
        #expect(isNear(window, [235, 253.33334, 0.73333335]))
        let scene = try #require(Projection.unproject(window, model: .identity(4), projection: perspective, viewport: [10, 20, 300, 200]))
        #expect(isNear(scene, [1, 2, -3]))
        let near = Projection.unproject([100, 100, 0.5], model: .identity(4), projection: perspective, viewport: [10, 20, 300, 200])
        #expect(isNear(near ?? [], [-0.48888883, -0.18333331, -1.8333333]))
        #expect(Projection.unproject([1, 2, 3], model: Matrix.scale(1, 1, 0), projection: perspective, viewport: [0, 0, 1, 1]) == nil)
    }

    @Test func stack() {
        let stack = MatrixStack()
        stack.pop()
        #expect(stack.count == 1 && stack.top == .identity(4))
        stack.multiply(.translation(1, 2, 3))
        stack.push()
        #expect(stack.count == 2 && stack.top == .translation(1, 2, 3))
        stack.multiply(.scale(2, 3, 4))
        #expect(stack.top.values == [2, 0, 0, 0, 0, 3, 0, 0, 0, 0, 4, 0, 1, 2, 3, 1])
        stack.multiply(.rotation(0.5, 1, 2, 3))
        #expect(isNear(stack.top.values, [1.7726533, 1.2056513, -0.92012566, 0, -0.7338147, 2.7376769, 0.72238594, 0,
                                          0.5649921, -0.22700174, 3.8251178, 0, 1, 2, 3, 1]))
        stack.pop()
        #expect(stack.top == .translation(1, 2, 3))
    }

    @Test func strings() {
        #expect(Description.vector([1, 2.5]) == "{1, 2.5}")
        #expect(Description.vector([1.0 / 3, .infinity, -0.0]) == "{0.333333, inf, -0}")
        #expect(Description.vector([123_456_789, 0.000012345]) == "{1.23457e+08, 1.2345e-05}")
        #expect(Description.matrix([1, 2, 3, 4], size: 2) == "{{1, 2}, {3, 4}}")
        #expect(Description.quaternion([1, 2, 3, 4]) == "{{1, 2, 3}, 4}")
    }
}

@Suite struct RotationTests {
    @Test func angleAndAxis() {
        #expect(isNear([Rotation(half, 0, 0, half).angle, Rotation(0, 0, 0, -1).angle, Rotation(0, 0, half, -half).angle], [.pi / 2, 2 * .pi, 1.5 * .pi]))
        #expect(isNear([Rotation(1, 2, 3, 4).angle, Rotation(0, 0, 0, 0).angle, Rotation(0, 0, 0, 2).angle], [1.5040802, .pi, 0]))
        #expect(isNear([Rotation(0.1, 0.2, 0.3, 0.4).angle], [2.318559]), "not as long as 1")
        #expect(isNear(Rotation(1, 2, 3, 4).axis, [0.2672612, 0.5345224, 0.8017837]))
        #expect(Rotation(0, 0, 0, 1).axis == [0, 0, 0])
    }

    @Test func fromMatrix() {
        func parts(_ values: [Double]) -> [Double] {
            let rotation = Rotation(Matrix(size: 3, values))
            return [rotation.x, rotation.y, rotation.z, rotation.w]
        }
        #expect(isNear(parts([0, 1, 0, -1, 0, 0, 0, 0, 1]), [0, 0, half, half]))
        #expect(isNear(parts([0, 0, 1, 1, 0, 0, 0, 1, 0]), [-0.5, -0.5, -0.5, 0.5]))
        #expect(isNear(parts([1, 0, 0, 0, -1, 0, 0, 0, -1]), [1, 0, 0, 0]))
        #expect(isNear(parts([-1, 0, 0, 0, 1, 0, 0, 0, -1]), [0, 1, 0, 0]))
        // Not rotations.
        #expect(isNear(parts([2, 0, 0, 0, 2, 0, 0, 0, 2]), [0, 0, 0, 1.3228756]))
        #expect(isNear(parts([-1, 0.1, 0.2, 0.3, -2, 0.4, 0.5, 0.6, -3]), [1.118034, 0.08944272, 0.15652476, -0.044721365]))
        #expect(isNear(parts([-3, 0.1, 0.2, 0.3, -2, 0.4, 0.5, 0.6, -1]), [0.15652476, 0.2236068, 1.118034, -0.044721365]))
        #expect(isNear(parts([-2, 0.1, 0.2, 0.3, -1, 0.4, 0.5, 0.6, -3]), [0.08944272, 1.118034, 0.2236068, 0.06708204]))
        // Which of the two quaternions it is changes with the trace.
        #expect(Rotation(Matrix.rotation(2, -1, 0, 0).corner(3)).w > 0 && Rotation(Matrix.rotation(2.2, -1, 0, 0).corner(3)).w < 0)
    }

    @Test func between() {
        func parts(_ start: Rotation, _ end: Rotation, _ fraction: Double) -> [Double] {
            let rotation = start.interpolated(to: end, fraction)
            return [rotation.x, rotation.y, rotation.z, rotation.w]
        }
        let none = Rotation(0, 0, 0, 1), quarter = Rotation(half, 0, 0, half), other = Rotation(0, 0, half, -half)
        #expect(isNear(parts(none, quarter, 0.25), [0.19509032, 0, 0, 0.98078525]))
        #expect(isNear(parts(none, quarter, 1.5), [0.9238795, 0, 0, 0.3826834]))
        #expect(isNear(parts(quarter, other, 0.25), [0.57735026, 0, -0.21132487, 0.7886751]))
        #expect(isNear(parts(quarter, other, 1), [0, 0, -half, half]))
        #expect(isNear(parts(none, Rotation(0, 0, 0, -1), 0.5), [0, 0, 0, 1]))
        #expect(isNear(parts(Rotation(0.1, 0.2, 0.3, 0.4), Rotation(1, 2, 3, 4), 0.25), [0.325, 0.65, 0.975, 1.3]))
        #expect(isNear(parts(none, Rotation(0, 0, 0, 0), 0.25), [0, 0, 0, 0.9238795]))
    }

    @Test func turning() {
        #expect(isNear(Rotation(half, 0, 0, half).turn([1, 2, 3]), [1, -3, 2]))
        #expect(isNear(Rotation(0.5, 0.5, 0.5, 0.5).turn([1, 2, 3]), [3, 1, 2]))
        #expect(isNear(Rotation(1, 2, 3, 4).turn([0, 0, 1]), [0.73333335, 0.13333336, 0.6666667]))
    }
}

@Suite struct VertexParametersTests {
    @Test(arguments: [(0x10004, 0x1401, 4, false), (0x40002, 0x1400, 2, true), (0x70001, 0x1403, 1, true), (0x91004, 0x8368, 4, true),
                      (0xA0003, 0x1404, 3, false), (0xA1004, 0x8D9F, 4, true), (0xB0002, 0x140B, 2, false), (0xC0003, 0x1406, 3, false),
                      (0, 0, 0, false), (0xC1004, 0, 0, false), (0xD0001, 0, 0, false), (0x10011, 0, 0, false)] as [(UInt, UInt32, Int32, Bool)])
    func formats(_ format: UInt, _ type: UInt32, _ size: Int32, _ isNormalized: Bool) {
        #expect(VertexParameters(modelIO: format) == VertexParameters(type: type, size: size, isNormalized: isNormalized))
    }
}

@Suite struct PictureTests {
    private func layout(_ width: Int, _ height: Int, bits: Int = 8, pixel: Int, row: Int? = nil, colors: Int = 3, _ alpha: PictureLayout.Alpha,
                        _ order: PictureLayout.Order = .big) -> PictureLayout {
        PictureLayout(width: width, height: height, bitsPerChannel: bits, bitsPerPixel: pixel, bytesPerRow: row ?? width * pixel / 8, colors: colors,
                      alpha: alpha, isPremultiplied: false, order: order)
    }

    @Test func channels() {
        #expect(TexturePicture([1, 2, 3, 4], layout(1, 1, pixel: 32, .last))?.bytes == [1, 2, 3, 4])
        #expect(TexturePicture([4, 1, 2, 3], layout(1, 1, pixel: 32, .first))?.bytes == [1, 2, 3, 4])
        #expect(TexturePicture([3, 2, 1, 4], layout(1, 1, pixel: 32, .first, .little32))?.bytes == [1, 2, 3, 4])
        #expect(TexturePicture([4, 3, 2, 1], layout(1, 1, pixel: 32, .last, .little32))?.bytes == [1, 2, 3, 4])
        let ignored = TexturePicture([1, 2, 3, 4], layout(1, 1, pixel: 32, .ignoredLast))
        #expect(ignored?.channels == 4 && ignored?.hasAlpha == false)
        var color = TexturePicture([1, 2, 3, 4, 5, 6, 7, 8], layout(2, 1, pixel: 32, .ignoredLast))!
        color.dropNothing()
        #expect(color.channels == 3 && color.bytes == [1, 2, 3, 5, 6, 7])
        color.dropNothing()
        #expect(color.channels == 3)
        #expect(TexturePicture([1, 2, 3, 9, 4, 5, 6, 9], layout(1, 2, pixel: 24, row: 4, .none))?.bytes == [1, 2, 3, 4, 5, 6])
        #expect(TexturePicture([1, 2], layout(1, 1, bits: 16, pixel: 16, colors: 1, .none))?.bytes == [2, 1])
        #expect(TexturePicture([2, 1], layout(1, 1, bits: 16, pixel: 16, colors: 1, .none, .little16))?.bytes == [2, 1])
    }

    @Test func whatIsNot() {
        #expect(TexturePicture([1, 2, 3], layout(1, 1, pixel: 32, .last)) == nil)
        #expect(TexturePicture([1, 2], layout(1, 1, bits: 5, pixel: 16, .ignoredFirst)) == nil)
        #expect(TexturePicture([], layout(0, 1, pixel: 32, .last)) == nil)
    }

    @Test func premultiplying() {
        var picture = TexturePicture([100, 103, 106, 109, 112, 115, 118, 121], layout(2, 1, pixel: 32, .last))!
        picture.premultiply()
        #expect(picture.bytes == [43, 44, 45, 109, 53, 55, 56, 121])
        picture.premultiply()
        #expect(picture.bytes[0] == 43, "once")
        var gray = TexturePicture([100, 103], layout(1, 1, pixel: 16, colors: 1, .last))!
        gray.premultiply()
        #expect(gray.bytes == [40, 103])
        var opaque = TexturePicture([1, 2, 3], layout(1, 1, pixel: 24, .none))!
        opaque.premultiply()
        #expect(opaque.bytes == [1, 2, 3] && !opaque.isPremultiplied)
    }

    @Test func rowsAndFaces() {
        var tall = TexturePicture((0..<12).map { UInt8($0) }, layout(1, 12, pixel: 8, colors: 1, .none))!
        #expect(tall.faces == nil)
        tall.flip()
        #expect(tall.bytes.first == 11 && tall.bytes.last == 0)
        let down = TexturePicture((0..<24).map { UInt8($0) }, layout(2, 12, pixel: 8, colors: 1, .none))!
        #expect(down.faces?.map(\.bytes).last == [20, 21, 22, 23])
        let across = TexturePicture((0..<24).map { UInt8($0) }, layout(12, 2, pixel: 8, colors: 1, .none))!
        #expect(across.faces?.map(\.bytes).first == [0, 1, 12, 13] && across.faces?.first?.width == 2)
    }

    @Test(arguments: [(1, 1, 0), (2, 2, 1), (3, 5, 2), (8, 2, 3), (9, 1, 3), (16, 16, 4)]) func levels(_ width: Int, _ height: Int, _ count: Int) {
        let picture = TexturePicture(width: width, height: height, channels: 1, bytesPerChannel: 1, hasAlpha: false, isPremultiplied: false, bytes: [])
        #expect(picture.smallerLevels == count)
    }

    @Test func formatsOfOpenGLES() {
        func picture(_ channels: Int, _ size: Int = 1) -> TexturePicture {
            TexturePicture(width: 1, height: 1, channels: channels, bytesPerChannel: size, hasAlpha: false, isPremultiplied: false,
                           bytes: (0..<UInt8(channels * size)).map { $0 })
        }
        #expect((1...4).map { picture($0).embeddedFormat(grayscaleAsAlpha: false) } == [0x1909, 0x190A, 0x1907, 0x1908])
        #expect(picture(1).embeddedFormat(grayscaleAsAlpha: true) == 0x1906 && picture(4).embeddedFormat(grayscaleAsAlpha: true) == 0x1908)
        #expect(picture(4).embeddedInternalFormat(sRGB: false, grayscaleAsAlpha: false) == 0x1908)
        #expect(picture(4).embeddedInternalFormat(sRGB: true, grayscaleAsAlpha: false) == 0x8C43)
        #expect(picture(1).embeddedInternalFormat(sRGB: true, grayscaleAsAlpha: false) == nil)
        #expect(picture(3, 2).withBytes.bytes == [1, 3, 5] && picture(3, 2).withBytes.bytesPerChannel == 1)
    }

    @Test func formats() {
        func format(_ channels: Int, _ size: Int, _ sRGB: Bool) -> Int32? {
            TexturePicture(width: 1, height: 1, channels: channels, bytesPerChannel: size, hasAlpha: false, isPremultiplied: false, bytes: []).internalFormat(sRGB: sRGB)
        }
        #expect(format(1, 1, false) == 0x8229 && format(2, 1, false) == 0x822B && format(3, 1, false) == 0x8051 && format(4, 1, false) == 0x8058)
        #expect(format(3, 2, false) == 0x8054 && format(4, 2, false) == 0x805B && format(3, 1, true) == 0x8C41 && format(4, 1, true) == 0x8C43)
        #expect(format(1, 1, true) == nil && format(4, 2, true) == nil)
    }
}

@Suite struct FrameTimesTests {
    @Test func times() {
        var times = FrameTimes()
        #expect(times.sinceFirstResume(at: 5) == 0 && times.sinceLastDraw(at: 5) == 0)
        times.resume(at: 10)
        times.update(at: 10.5)
        times.draw(at: 10.5)
        times.update(at: 11)
        #expect(times.sinceLastUpdate == 0.5 && times.framesDisplayed == 1 && times.sinceLastDraw(at: 11) == 0.5)
        times.resume(at: 20)
        #expect(times.sinceLastUpdate == 0 && times.sinceFirstResume(at: 21) == 11 && times.sinceLastResume(at: 21) == 1)
    }
}
