import SpriteCore
import SpriteGraph

/// The settings an `SKEmitterNode` starts with and how its values map onto the engine's emitter.
public enum EmitterSettings {
    /// The particle color a new emitter has: white with no alpha.
    public static let defaultParticleColor = Color(red: 1, green: 1, blue: 1, alpha: 0)

    /// Gives a new engine emitter the starting values SpriteKit's emitters have: particles that
    /// live no time, no color blending, the default color, and emission straight up.
    @MainActor public static func applyDefaults(to emitter: ParticleEmitter) {
        emitter.particleLifetime = 0
        emitter.particleColorBlendFactor = 0
        emitter.particleColor = defaultParticleColor
        emitter.emissionAngle = Float.pi / 2
    }

    /// The engine's particle size for a size set on the emitter: a zero size means each
    /// particle takes its texture's size.
    public static func engineParticleSize(_ size: Vector2) -> Vector2? {
        size == .zero ? nil : size
    }

    /// The emitter's particle size for the engine's: zero when particles take their texture's.
    public static func particleSize(engine: Vector2?) -> Vector2 {
        engine ?? .zero
    }

    /// The engine's render order for an `SKParticleRenderOrder` code; an unknown code draws the
    /// oldest particles last.
    public static func renderOrder(code: UInt) -> ParticleEmitter.RenderOrder {
        ParticleEmitter.RenderOrder(rawValue: Int(clamping: code)) ?? .oldestLast
    }

    /// The number of particles to emit as the emitter reports it, never negative.
    public static func particlesToEmit(engine: Int) -> UInt {
        UInt(max(engine, 0))
    }
}
