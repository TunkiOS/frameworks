#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(Musl)
import Musl
#endif
import SpriteCore

/// A pixel with premultiplied channels, as the renderer blends them.
typealias PremultipliedPixel = (red: Float, green: Float, blue: Float, alpha: Float)

/// The shading of one draw batch on the CPU: the engine's lit, filtered, shadow and
/// distance-field shaders, each as a plain approximation. Custom shaders are run by
/// ``CustomShaderRun`` instead; a batch that has none shades as the standard shader.
struct BatchShading {
    private enum Kind {
        case standard
        case distanceField(Float)
        case lit(Lighting, normals: PixelBuffer?)
        case colorFilter(ColorTransform)
        case shadow(ShadowCasting)
    }

    private let kind: Kind
    /// What the batch samples; a blurred copy of the image when the batch blurs it.
    let source: PixelBuffer?
    /// Whether the batch draws nothing at all.
    let drawsNothing: Bool

    init(_ shader: SpriteShader, source: PixelBuffer?) {
        switch shader {
        case .standard, .custom:
            kind = .standard
            self.source = source
        case let .distanceField(smoothing):
            kind = .distanceField(max(smoothing, 1e-4))
            self.source = source
        case let .lit(lighting):
            let normals = lighting.normalTexture.flatMap { TextureStore.shared.pixels(of: $0) }
            kind = .lit(lighting, normals: normals)
            self.source = source
        case let .filter(filter):
            switch filter {
            case let .gaussianBlur(sigma):
                kind = .standard
                self.source = source.map { Self.blurred($0, sigma: sigma) }
            case let .color(transform):
                kind = .colorFilter(transform)
                self.source = source
            }
        case let .shadow(casting):
            kind = .shadow(casting)
            self.source = source
        }
        if case .shadow = kind, source == nil { drawsNothing = true } else { drawsNothing = false }
    }

    /// Changes a sampled pixel as the batch's shader would, at a pixel of the target
    /// and a place in the sampled image given in unit coordinates.
    func shade(_ texel: PremultipliedPixel, pixel: Vector2, uv: Vector2, target: Vector2) -> PremultipliedPixel {
        switch kind {
        case .standard:
            return texel
        case let .distanceField(smoothing):
            let low = 0.5 - smoothing, high = 0.5 + smoothing
            let t = min(max((texel.alpha - low) / (high - low), 0), 1)
            let coverage = t * t * (3 - 2 * t)
            return (coverage, coverage, coverage, coverage)
        case let .colorFilter(transform):
            guard texel.alpha > 0 else { return texel }
            let straight = Color(red: texel.red / texel.alpha, green: texel.green / texel.alpha,
                                 blue: texel.blue / texel.alpha, alpha: texel.alpha)
            let result = transform.apply(to: straight)
            return (result.red * result.alpha, result.green * result.alpha, result.blue * result.alpha, result.alpha)
        case let .lit(lighting, normals):
            let light = Self.light(at: pixel, uv: uv, lighting: lighting, normals: normals)
            return (min(texel.red * light.x, texel.alpha), min(texel.green * light.y, texel.alpha),
                    min(texel.blue * light.z, texel.alpha), texel.alpha)
        case let .shadow(casting):
            guard let source, Self.isShadowed(pixel, by: casting, in: source, target: target) else { return (0, 0, 0, 0) }
            let alpha = casting.color.alpha
            return (casting.color.red * alpha, casting.color.green * alpha, casting.color.blue * alpha, alpha)
        }
    }

    // MARK: - Lighting

    /// The light reaching a pixel, per channel: ambient light plus each light scaled by how
    /// squarely it faces the surface and faded beyond its falloff radius.
    static func light(at pixel: Vector2, uv: Vector2, lighting: Lighting, normals: PixelBuffer?) -> SIMD3<Float> {
        var normal = SIMD3<Float>(0, 0, 1)
        if let normals {
            let rect = lighting.textureRect
            let u = rect.width > 0 ? min(max((uv.x - rect.minX) / rect.width, 0), 1) : 0
            let v = rect.height > 0 ? min(max((uv.y - rect.minY) / rect.height, 0), 1) : 0
            let x = min(Int(u * Float(normals.width)), normals.width - 1)
            let y = min(Int(v * Float(normals.height)), normals.height - 1)
            let index = (y * normals.width + x) * 4
            // Normal maps run y up; pixel rows run down.
            var map = SIMD3<Float>(Float(normals.pixels[index]) / 255 * 2 - 1, -(Float(normals.pixels[index + 1]) / 255 * 2 - 1),
                                   Float(normals.pixels[index + 2]) / 255 * 2 - 1)
            let (sine, cosine) = (sin(lighting.rotation), cos(lighting.rotation))
            map = SIMD3(map.x * cosine - map.y * sine, map.x * sine + map.y * cosine, map.z)
            let length = (map * map).sum().squareRoot()
            if length > 1e-4 { normal = map / length }
        }
        var total = SIMD3<Float>(lighting.ambient.red, lighting.ambient.green, lighting.ambient.blue)
        for light in lighting.lights {
            let across = (light.position - pixel) * lighting.distanceScale
            let direction = SIMD3<Float>(across.x, across.y, lighting.height)
            let distance = (direction * direction).sum().squareRoot()
            guard distance > 0 else { continue }
            let facing = max((normal * (direction / distance)).sum(), 0)
            var strength = facing
            if let radius = light.falloffRadius, radius > 0 {
                let flat = (across * across).sum().squareRoot()
                if flat > radius { strength *= (radius / flat) * (radius / flat) }
            }
            total += SIMD3(light.color.red, light.color.green, light.color.blue) * (strength * light.color.alpha)
        }
        return total
    }

    // MARK: - Shadows

    /// Whether an opaque caster pixel lies between the pixel and the light.
    static func isShadowed(_ pixel: Vector2, by casting: ShadowCasting, in casters: PixelBuffer, target: Vector2) -> Bool {
        let scale = Vector2(target.x > 0 ? Float(casters.width) / target.x : 1, target.y > 0 ? Float(casters.height) / target.y : 1)
        let toLight = casting.lightPosition - pixel
        let distance = (toLight * toLight).sum().squareRoot()
        guard distance > 2 else { return false }
        let step = toLight / distance
        let bounds = casting.casterBounds
        var travelled: Float = 1.5
        while travelled < distance {
            let point = pixel + step * travelled
            travelled += 1
            guard point.x >= bounds.minX, point.x <= bounds.maxX, point.y >= bounds.minY, point.y <= bounds.maxY else { continue }
            let x = Int(point.x * scale.x), y = Int(point.y * scale.y)
            guard x >= 0, y >= 0, x < casters.width, y < casters.height else { continue }
            if casters.pixels[(y * casters.width + x) * 4 + 3] > 127 { return true }
        }
        return false
    }

    // MARK: - Blur

    /// A copy of the image blurred by a Gaussian of the given deviation, in pixels.
    /// Pixels beyond the edges count as clear.
    static func blurred(_ image: PixelBuffer, sigma: Float) -> PixelBuffer {
        guard sigma > 0.05, image.width > 0, image.height > 0 else { return image }
        let radius = min(Int((sigma * 3).rounded(.up)), 64)
        var weights = (-radius...radius).map { exp(-Float($0 * $0) / (2 * sigma * sigma)) }
        let sum = weights.reduce(0, +)
        weights = weights.map { $0 / sum }
        let width = image.width, height = image.height
        var horizontal = [Float](repeating: 0, count: width * height * 4)
        for y in 0..<height {
            for x in 0..<width {
                for k in -radius...radius {
                    let sx = x + k
                    guard sx >= 0, sx < width else { continue }
                    let weight = weights[k + radius]
                    for channel in 0..<4 { horizontal[(y * width + x) * 4 + channel] += Float(image.pixels[(y * width + sx) * 4 + channel]) * weight }
                }
            }
        }
        var result = PixelBuffer(width: width, height: height)
        for y in 0..<height {
            for x in 0..<width {
                var accumulated = SIMD4<Float>(repeating: 0)
                for k in -radius...radius {
                    let sy = y + k
                    guard sy >= 0, sy < height else { continue }
                    let weight = weights[k + radius]
                    let i = (sy * width + x) * 4
                    accumulated += SIMD4(horizontal[i], horizontal[i + 1], horizontal[i + 2], horizontal[i + 3]) * weight
                }
                for channel in 0..<4 { result.pixels[(y * width + x) * 4 + channel] = UInt8(min(max(accumulated[channel].rounded(), 0), 255)) }
            }
        }
        return result
    }
}
