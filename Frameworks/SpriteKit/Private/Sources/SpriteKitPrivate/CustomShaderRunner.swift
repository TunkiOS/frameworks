import SpriteCore

/// Parses each custom shader once and prepares it to shade the pixels of a batch.
///
/// Programs are kept by their source and declared inputs. A source that does not parse, or
/// that does something the interpreter cannot follow while running, is remembered as
/// failed, and its batches draw with the standard shader instead.
final class CustomShaderCache {
    private struct Key: Hashable {
        var source: String
        var uniforms: [ShaderProgram.Declaration]
        var attributes: [ShaderProgram.Declaration]
    }

    private final class Entry {
        var machine: GLSLMachine?
        var failed: Bool
        init(machine: GLSLMachine?) {
            self.machine = machine
            failed = machine == nil
        }
    }

    private var entries: [Key: Entry] = [:]

    /// The error of the last source that failed to parse, for diagnosing a shader.
    private(set) var lastError: GLSLError?

    /// The runner for a batch, or nil when the batch should draw as the standard shader does.
    ///
    /// - Parameters:
    ///   - source: The pixels of the batch's texture, which the shader reads as `u_texture`.
    ///   - spriteSize: The size in pixels of the batch's geometry, for `u_sprite_size`.
    ///   - resolve: The pixels of a texture a uniform holds.
    ///   - nearest: Whether the batch's own texture is drawn with nearest sampling when the
    ///     shader faults and the batch falls back to standard drawing.
    func prepare(_ shading: CustomShading, source: PixelBuffer?, spriteSize: Vector2, nearest: Bool = false,
                 resolve: (TextureID) -> PixelBuffer?) -> CustomShaderRun? {
        let program = shading.program
        let key = Key(source: program.source, uniforms: program.uniforms, attributes: program.attributes)
        let entry: Entry
        if let known = entries[key] {
            entry = known
        } else {
            func inputs(_ declarations: [ShaderProgram.Declaration]) -> [GLSLProgram.Input] {
                declarations.map { .init(name: $0.name, type: $0.type == .texture ? .sampler2D : Self.type($0.type)) }
            }
            do {
                let parsed = try GLSLProgram(source: program.source, uniforms: inputs(program.uniforms),
                                             attributes: inputs(program.attributes))
                entry = Entry(machine: GLSLMachine(program: parsed))
            } catch {
                lastError = error as? GLSLError
                entry = Entry(machine: nil)
            }
            entries[key] = entry
        }
        guard !entry.failed, let machine = entry.machine else { return nil }
        var images: [GLSLImage?] = [source.map(Self.image)]
        let uniformValues = zip(machine.program.uniformSlots, shading.uniforms)
        let attributeValues = zip(machine.program.attributeSlots, shading.attributes)
        for (slot, value) in Array(uniformValues) + Array(attributeValues) {
            if case let .texture(texture) = value {
                images.append(resolve(texture.id).map(Self.image))
                machine.setInput(slot: slot, .sampler(images.count - 1))
            } else {
                machine.setInput(slot: slot, Self.value(value))
            }
        }
        machine.images = images
        machine.setTime(shading.time, pathLength: shading.pathLength, spriteSize: spriteSize)
        return CustomShaderRun(machine: machine, pathDistance: shading.pathDistance, nearest: nearest, onFault: { entry.failed = true })
    }

    private static func image(_ pixels: PixelBuffer) -> GLSLImage {
        GLSLImage(width: pixels.width, height: pixels.height, pixels: pixels.pixels)
    }

    private static func type(_ type: ShaderValueType) -> GLSLType {
        switch type {
        case .float: .float
        case .vector2: .vec2
        case .vector3: .vec3
        case .vector4: .vec4
        case .matrix2: .mat2
        case .matrix3: .mat3
        case .matrix4: .mat4
        case .texture: .sampler2D
        }
    }

    private static func value(_ value: ShaderValue) -> GLSLValue {
        switch value {
        case let .float(x): return .float(x)
        case let .vector2(v): return .vector(2, SIMD4(v.x, v.y, 0, 0))
        case let .vector3(v): return .vector(3, SIMD4(v.x, v.y, v.z, 0))
        case let .vector4(v): return .vector(4, v)
        case .matrix2, .matrix3, .matrix4:
            let size = value.type.componentCount == 4 ? 2 : value.type.componentCount == 9 ? 3 : 4
            let floats = value.components
            var matrix = GLSLMatrix()
            for column in 0..<size { for row in 0..<size { matrix[column][row] = floats[column * size + row] } }
            return .matrix(size, matrix)
        case .texture: return .sampler(0)
        }
    }
}

/// A prepared custom shader, shading the pixels of one batch.
final class CustomShaderRun {
    private let machine: GLSLMachine
    private let pathDistance: (scale: Float, offset: Float)
    private let nearest: Bool
    private let onFault: () -> Void

    fileprivate init(machine: GLSLMachine, pathDistance: (scale: Float, offset: Float), nearest: Bool, onFault: @escaping () -> Void) {
        self.machine = machine
        self.pathDistance = pathDistance
        self.nearest = nearest
        self.onFault = onFault
    }

    /// The color a pixel of the batch takes, premultiplied, or nil when the shader discards it.
    ///
    /// - Parameters:
    ///   - pixel: The center of the pixel in the target, with y running down.
    ///   - uv: The texture coordinate of the pixel, with v running down.
    ///   - colorMix: The interpolated vertex color times its alpha, with the alpha.
    ///   - targetHeight: The target's height in pixels.
    func shade(pixel: Vector2, uv: Vector2, colorMix: SIMD4<Float>, targetHeight: Float) -> PremultipliedPixel? {
        let output = machine.run(fragCoord: SIMD4(pixel.x, targetHeight - pixel.y, 0, 1), texCoord: Vector2(uv.x, 1 - uv.y),
                                 colorMix: colorMix, pathDistance: uv.x * pathDistance.scale + pathDistance.offset)
        if machine.faulted {
            onFault()
            let texel = machine.images[0]?.sample(Vector2(uv.x, 1 - uv.y), nearest: nearest) ?? SIMD4(repeating: 1)
            let standard = texel * colorMix
            return (standard.x, standard.y, standard.z, standard.w)
        }
        guard let output else { return nil }
        func clean(_ x: Float) -> Float { x.isNaN ? 0 : min(max(x, 0), 1) }
        return (clean(output.x), clean(output.y), clean(output.z), clean(output.w))
    }
}
