import SpriteCore

/// A renderer that draws the engine's frames on the CPU, into premultiplied
/// RGBA pixels. Textures come from ``TextureStore``. The standard, lit,
/// filtered, shadow and distance-field shaders are drawn as approximations
/// (see ``BatchShading``). Custom shaders run through the GLSL interpreter
/// (see ``GLSLProgram``), which sample their textures linearly; one that does not parse
/// draws as the standard shader.
public final class SoftwareRenderer: SpriteRenderBackend {
    private let shaders = CustomShaderCache()
    /// The pixels of the last frame drawn.
    public private(set) var image: PixelBuffer
    /// The geometry of the last frame drawn, which debug overlays count.
    public private(set) var lastFrame: SpriteFrame?
    private var width: Int
    private var height: Int

    /// Makes a renderer with a target of the given size in pixels.
    public init(width: Int, height: Int) {
        self.width = max(width, 1)
        self.height = max(height, 1)
        image = PixelBuffer(width: self.width, height: self.height)
    }

    /// Changes the size of the target; the next frame is drawn at the new size.
    public func resize(width: Int, height: Int) {
        self.width = max(width, 1)
        self.height = max(height, 1)
        image = PixelBuffer(width: self.width, height: self.height)
    }

    public var drawableSize: Vector2 { Vector2(Float(width), Float(height)) }

    public func makeTexture(_ pixels: PixelBuffer, filtering: TextureFiltering) throws -> Texture {
        let texture = TextureStore.shared.register(pixels)
        TextureStore.shared.setFiltering(filtering, for: texture)
        return texture
    }

    public func updateTexture(_ texture: Texture, with pixels: PixelBuffer) throws {
        TextureStore.shared.replace(texture, with: pixels)
    }

    public func destroyTexture(_ texture: Texture) {
        TextureStore.shared.remove(texture)
    }

    public func render(_ frame: SpriteFrame, clearColor: Color) throws {
        lastFrame = frame
        image = draw(frame, width: width, height: height, clear: clearColor)
    }

    public func makeTexture(rendering frame: SpriteFrame, size: Vector2, clearColor: Color) throws -> Texture {
        let drawn = draw(frame, width: max(Int(size.x), 1), height: max(Int(size.y), 1), clear: clearColor)
        return TextureStore.shared.register(drawn)
    }

    // MARK: - Drawing

    private func draw(_ frame: SpriteFrame, width: Int, height: Int, clear: Color) -> PixelBuffer {
        var layers: [PixelBuffer] = []
        for layer in frame.layers {
            layers.append(draw(layer.frame, width: width, height: height, clear: .clear, layers: layers))
        }
        return draw(frame, width: width, height: height, clear: clear, layers: layers)
    }

    private func draw(_ frame: SpriteFrame, width: Int, height: Int, clear: Color, layers: [PixelBuffer]) -> PixelBuffer {
        // Premultiplied floats, four per pixel.
        var target = [Float](repeating: 0, count: width * height * 4)
        let a = clear.alpha
        for i in 0..<(width * height) {
            target[i * 4] = clear.red * a
            target[i * 4 + 1] = clear.green * a
            target[i * 4 + 2] = clear.blue * a
            target[i * 4 + 3] = a
        }
        var cache: [UInt32: PixelBuffer] = [:]
        for batch in frame.batches {
            let source: PixelBuffer?
            if batch.texture == .none {
                source = nil
            } else if let index = batch.texture.layerIndex {
                source = index < layers.count ? layers[index] : nil
            } else if let known = cache[batch.texture.rawValue] {
                source = known
            } else {
                source = TextureStore.shared.image(of: Texture(id: batch.texture, textureSize: .one))
                if let source { cache[batch.texture.rawValue] = source }
            }
            // Layers are drawn pixel for pixel, so they need no filtering.
            let linear = batch.texture.layerIndex == nil && TextureStore.shared.filtering(ofID: batch.texture) == .linear
            let shading = BatchShading(batch.shader, source: source)
            if shading.drawsNothing { continue }
            let range = batch.indexRange
            var custom: CustomShaderRun?
            if case let .custom(program) = batch.shader {
                custom = shaders.prepare(program, source: source, spriteSize: Self.extent(of: frame, range: range), nearest: !linear,
                                         resolve: { id in
                    if let index = id.layerIndex { return index < layers.count ? layers[index] : nil }
                    return id == .none ? nil : TextureStore.shared.image(of: Texture(id: id, textureSize: .one))
                })
            }
            var i = range.lowerBound
            while i + 2 < range.upperBound {
                let a = frame.vertices[Int(frame.indices[i])]
                let b = frame.vertices[Int(frame.indices[i + 1])]
                let c = frame.vertices[Int(frame.indices[i + 2])]
                Self.fill(a, b, c, source: shading.source, linear: linear, shading: shading, custom: custom, blend: batch.blendMode, into: &target, width: width, height: height)
                i += 3
            }
        }
        var result = PixelBuffer(width: width, height: height)
        for i in 0..<(width * height) {
            for channel in 0..<4 {
                result.pixels[i * 4 + channel] = UInt8((min(max(target[i * 4 + channel], 0), 1) * 255).rounded())
            }
        }
        return result
    }

    /// The size of the box around the positions a batch draws, in target pixels.
    private static func extent(of frame: SpriteFrame, range: Range<Int>) -> Vector2 {
        var low = Vector2(Float.infinity, Float.infinity), high = Vector2(-Float.infinity, -Float.infinity)
        for i in range {
            let position = frame.vertices[Int(frame.indices[i])].position
            low = Vector2(min(low.x, position.x), min(low.y, position.y))
            high = Vector2(max(high.x, position.x), max(high.y, position.y))
        }
        return high.x >= low.x ? high - low : .zero
    }

    private static func sampleNearest(_ source: PixelBuffer, _ uv: Vector2) -> (Float, Float, Float, Float) {
        let sx = min(max(Int((uv.x * Float(source.width)).rounded(.down)), 0), source.width - 1)
        let sy = min(max(Int((uv.y * Float(source.height)).rounded(.down)), 0), source.height - 1)
        return texel(source, sx, sy)
    }

    /// The four neighbouring texels around the point, mixed by how near each is, with the
    /// edges clamped. At a texel's center this is that texel.
    private static func sampleLinear(_ source: PixelBuffer, _ uv: Vector2) -> (Float, Float, Float, Float) {
        let fx = uv.x * Float(source.width) - 0.5, fy = uv.y * Float(source.height) - 0.5
        let x0 = fx.rounded(.down), y0 = fy.rounded(.down)
        let tx = fx - x0, ty = fy - y0
        let ax = min(max(Int(x0), 0), source.width - 1), bx = min(max(Int(x0) + 1, 0), source.width - 1)
        let ay = min(max(Int(y0), 0), source.height - 1), by = min(max(Int(y0) + 1, 0), source.height - 1)
        let p00 = texel(source, ax, ay), p10 = texel(source, bx, ay), p01 = texel(source, ax, by), p11 = texel(source, bx, by)
        func mix(_ a: Float, _ b: Float, _ c: Float, _ d: Float) -> Float {
            (a * (1 - tx) + b * tx) * (1 - ty) + (c * (1 - tx) + d * tx) * ty
        }
        return (mix(p00.0, p10.0, p01.0, p11.0), mix(p00.1, p10.1, p01.1, p11.1), mix(p00.2, p10.2, p01.2, p11.2), mix(p00.3, p10.3, p01.3, p11.3))
    }

    private static func texel(_ source: PixelBuffer, _ x: Int, _ y: Int) -> (Float, Float, Float, Float) {
        let index = (y * source.width + x) * 4
        return (Float(source.pixels[index]) / 255, Float(source.pixels[index + 1]) / 255,
                Float(source.pixels[index + 2]) / 255, Float(source.pixels[index + 3]) / 255)
    }

    private static func fill(_ a: SpriteVertex, _ b: SpriteVertex, _ c: SpriteVertex, source: PixelBuffer?, linear: Bool, shading: BatchShading, custom: CustomShaderRun?, blend: BlendMode,
                             into target: inout [Float], width: Int, height: Int) {
        let area = (b.position.x - a.position.x) * (c.position.y - a.position.y) - (c.position.x - a.position.x) * (b.position.y - a.position.y)
        guard abs(area) > 1e-9 else { return }
        let minX = max(Int(min(a.position.x, b.position.x, c.position.x).rounded(.down)), 0)
        let maxX = min(Int(max(a.position.x, b.position.x, c.position.x).rounded(.up)), width - 1)
        let minY = max(Int(min(a.position.y, b.position.y, c.position.y).rounded(.down)), 0)
        let maxY = min(Int(max(a.position.y, b.position.y, c.position.y).rounded(.up)), height - 1)
        guard minX <= maxX, minY <= maxY else { return }
        for y in minY...maxY {
            for x in minX...maxX {
                let p = Vector2(Float(x) + 0.5, Float(y) + 0.5)
                let w0 = ((b.position.x - p.x) * (c.position.y - p.y) - (c.position.x - p.x) * (b.position.y - p.y)) / area
                let w1 = ((c.position.x - p.x) * (a.position.y - p.y) - (a.position.x - p.x) * (c.position.y - p.y)) / area
                let w2 = 1 - w0 - w1
                guard w0 >= -1e-5, w1 >= -1e-5, w2 >= -1e-5 else { continue }
                var texel: (Float, Float, Float, Float) = (1, 1, 1, 1)
                let uv = a.texCoord * w0 + b.texCoord * w1 + c.texCoord * w2
                if let source {
                    texel = linear ? Self.sampleLinear(source, uv) : Self.sampleNearest(source, uv)
                }
                let red = a.color.red * w0 + b.color.red * w1 + c.color.red * w2
                let green = a.color.green * w0 + b.color.green * w1 + c.color.green * w2
                let blue = a.color.blue * w0 + b.color.blue * w1 + c.color.blue * w2
                let alpha = a.color.alpha * w0 + b.color.alpha * w1 + c.color.alpha * w2
                let source: (Float, Float, Float, Float)
                if let custom {
                    // The shader writes the whole color, premultiplied; a discarded pixel stays as it was.
                    let mix = SIMD4(red * alpha, green * alpha, blue * alpha, alpha)
                    guard let shaded = custom.shade(pixel: p, uv: uv, colorMix: mix, targetHeight: Float(height)) else { continue }
                    source = (shaded.red, shaded.green, shaded.blue, shaded.alpha)
                } else {
                    let shaded = shading.shade(texel, pixel: p, uv: uv, target: Vector2(Float(width), Float(height)))
                    texel = (shaded.red, shaded.green, shaded.blue, shaded.alpha)
                    source = (texel.0 * red * alpha, texel.1 * green * alpha, texel.2 * blue * alpha, texel.3 * alpha)
                }
                let i = (y * width + x) * 4
                let d = (target[i], target[i + 1], target[i + 2], target[i + 3])
                let r: (Float, Float, Float, Float)
                switch blend {
                case .alpha:
                    let k = 1 - source.3
                    r = (source.0 + d.0 * k, source.1 + d.1 * k, source.2 + d.2 * k, source.3 + d.3 * k)
                case .add:
                    r = (source.0 + d.0, source.1 + d.1, source.2 + d.2, source.3 + d.3)
                case .multiply:
                    let k = 1 - source.3
                    r = (source.0 * d.0 + d.0 * k, source.1 * d.1 + d.1 * k, source.2 * d.2 + d.2 * k, source.3 + d.3 * k)
                case .screen:
                    r = (source.0 + d.0 - source.0 * d.0, source.1 + d.1 - source.1 * d.1, source.2 + d.2 - source.2 * d.2, source.3 + d.3 - source.3 * d.3)
                case .replace:
                    r = source
                }
                target[i] = r.0; target[i + 1] = r.1; target[i + 2] = r.2; target[i + 3] = r.3
            }
        }
    }
}
