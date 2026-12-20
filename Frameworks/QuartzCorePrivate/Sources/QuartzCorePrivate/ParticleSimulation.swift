import CoreGraphics
import Foundation

/// What an emitter cell asks of a particle system, as plain numbers.
public struct ParticleCell {
    /// Particles born each second.
    public var birthRate = 0.0
    /// Seconds a particle lives.
    public var lifetime = 0.0
    /// The most a lifetime may differ from `lifetime`, in seconds.
    public var lifetimeRange = 0.0
    /// Points per second at birth.
    public var velocity = 0.0
    /// The most a speed may differ from `velocity`.
    public var velocityRange = 0.0
    /// The direction of birth in the plane, in radians from the x axis.
    public var emissionLongitude = 0.0
    /// The spread of directions about the longitude, in radians.
    public var emissionRange = 0.0
    /// Acceleration along x, in points per second squared.
    public var xAcceleration = 0.0
    /// Acceleration along y.
    public var yAcceleration = 0.0
    /// Size at birth, as a multiple.
    public var scale = 1.0
    /// The most a scale may differ.
    public var scaleRange = 0.0
    /// Change of scale each second.
    public var scaleSpeed = 0.0
    /// Rotation each second, in radians.
    public var spin = 0.0
    /// The most a spin may differ.
    public var spinRange = 0.0
    /// Change of alpha each second.
    public var alphaSpeed = 0.0
    /// The most the alpha at birth may differ from 1.
    public var alphaRange = 0.0
    /// The most a particle's red may differ from the cell's color, and its change each second.
    public var redRange = 0.0, redSpeed = 0.0
    /// The most a particle's green may differ from the cell's color, and its change each second.
    public var greenRange = 0.0, greenSpeed = 0.0
    /// The most a particle's blue may differ from the cell's color, and its change each second.
    public var blueRange = 0.0, blueSpeed = 0.0
    /// The cells whose particles each particle of this cell makes, over its life.
    public var children: [ParticleCell] = []

    /// Makes a cell that emits nothing.
    public init() {}
}

/// What an emitter layer asks: multipliers for its cells and where particles are born.
public struct ParticleEmitter {
    /// Multiplies each cell's birth rate.
    public var birthRate = 1.0
    /// Multiplies each cell's lifetime.
    public var lifetime = 1.0
    /// Multiplies each cell's velocity.
    public var velocity = 1.0
    /// Multiplies each cell's scale.
    public var scale = 1.0
    /// Multiplies each cell's spin.
    public var spin = 1.0
    /// Where particles are born, the middle of the shape.
    public var position = CGPoint.zero
    /// The size of the shape.
    public var size = CGSize.zero
    /// "point", "line", "rectangle", "cuboid", "circle" or "sphere".
    public var shape = "point"
    /// The seed that makes the same particles every time.
    public var seed: UInt32 = 0

    /// Makes an emitter with a multiplier of one for everything.
    public init() {}
}

/// A particle alive at a moment.
public struct Particle {
    /// The cell that made it: the index among the emitter's cells, then among the cells each of those makes, and so on.
    public var path: [Int]
    /// Where it is.
    public var position: CGPoint
    /// How far it has turned, in radians.
    public var rotation: Double
    /// Its size as a multiple.
    public var scale: Double
    /// Its alpha, 0 to 1, to multiply the cell's color by.
    public var alpha: Double
    /// What to add to the cell color's red, green and blue.
    public var colorOffset: (red: Double, green: Double, blue: Double)
}

/// A particle system worked out from the start: the particles of each cell are born at a steady rate, each with values drawn from a generator seeded by the emitter's seed, the cell and the particle's number, so the same moment always gives the same particles.
public enum ParticleSimulation {
    private static func mix(_ x: UInt64) -> UInt64 {
        var z = x &+ 0x9E3779B97F4A7C15
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        return z ^ (z >> 31)
    }

    /// A number from -1 to 1 for a particle and a stream of values.
    private static func random(_ seed: UInt32, _ cell: Int, _ number: Int, _ stream: UInt64) -> Double {
        let h = mix(mix(mix(UInt64(seed)) ^ UInt64(bitPattern: Int64(cell))) ^ UInt64(bitPattern: Int64(number))) ^ mix(stream)
        return Double(mix(h) >> 11) / Double(1 << 52) - 1
    }

    /// The particles alive `time` seconds after the emitter began.
    public static func particles(of emitter: ParticleEmitter, cells: [ParticleCell], at time: Double) -> [Particle] {
        var result: [Particle] = []
        guard time >= 0 else { return result }
        for (index, cell) in cells.enumerated() {
            let rate = cell.birthRate * emitter.birthRate
            let life = cell.lifetime * emitter.lifetime
            guard rate > 0, life > 0 else { continue }
            let period = 1 / rate
            let longest = life + abs(cell.lifetimeRange)
            let first = max(0, Int(((time - longest) / period).rounded(.down)))
            let last = Int((time / period).rounded(.down))
            guard last >= first else { continue }
            for number in first...last {
                emit(cell, path: [index], number: number, birth: Double(number) * period, emitter: emitter, time: time,
                     origin: nil, into: &result)
            }
        }
        return result
    }

    /// One particle of a cell, born at `birth`, and the particles of the cells it makes. `origin` is where it starts when the emitter's shape does not decide.
    private static func emit(_ cell: ParticleCell, path: [Int], number: Int, birth: Double, emitter: ParticleEmitter, time: Double,
                             origin: CGPoint?, into result: inout [Particle]) {
        let key = path.reduce(0) { Int(truncatingIfNeeded: mix(UInt64(bitPattern: Int64($0)) &+ UInt64(bitPattern: Int64($1)))) }
        func r(_ stream: UInt64) -> Double { random(emitter.seed, key, number, stream) }
        let life = cell.lifetime * emitter.lifetime
        let particleLife = life + cell.lifetimeRange * r(1)
        let speed = (cell.velocity + cell.velocityRange * r(2)) * emitter.velocity
        let angle = cell.emissionLongitude + cell.emissionRange * r(3)
        let start = origin ?? birthPoint(emitter, r(4), r(5))
        func position(at age: Double) -> CGPoint {
            CGPoint(x: start.x + speed * cos(angle) * age + 0.5 * cell.xAcceleration * age * age,
                    y: start.y + speed * sin(angle) * age + 0.5 * cell.yAcceleration * age * age)
        }
        let age = time - birth
        if age >= 0, age < particleLife {
            let scale = max((cell.scale + cell.scaleRange * r(6)) * emitter.scale + cell.scaleSpeed * age, 0)
            let spin = (cell.spin + cell.spinRange * r(7)) * emitter.spin
            let alpha = min(max(1 + cell.alphaRange * r(8) + cell.alphaSpeed * age, 0), 1)
            let offset = (red: cell.redRange * r(9) + cell.redSpeed * age,
                          green: cell.greenRange * r(10) + cell.greenSpeed * age,
                          blue: cell.blueRange * r(11) + cell.blueSpeed * age)
            result.append(Particle(path: path, position: position(at: age), rotation: spin * age, scale: scale, alpha: alpha, colorOffset: offset))
        }
        // The cells this one makes are born along its life, where it is then.
        for (childIndex, child) in cell.children.enumerated() where child.birthRate * emitter.birthRate > 0 {
            let period = 1 / (child.birthRate * emitter.birthRate)
            var j = 0
            while Double(j) * period < particleLife {
                let childBirth = birth + Double(j) * period
                if childBirth > time { break }
                let childLife = child.lifetime * emitter.lifetime + abs(child.lifetimeRange)
                if time - childBirth < childLife {
                    emit(child, path: path + [childIndex], number: number &* 1_000_003 &+ j, birth: childBirth, emitter: emitter,
                         time: time, origin: position(at: childBirth - birth), into: &result)
                }
                j += 1
            }
        }
    }

    /// Where within the shape a particle is born, given two numbers from -1 to 1.
    private static func birthPoint(_ e: ParticleEmitter, _ a: Double, _ b: Double) -> CGPoint {
        let w = Double(e.size.width) / 2, h = Double(e.size.height) / 2
        let p = e.position
        switch e.shape {
        case "line": return CGPoint(x: p.x + w * a, y: p.y)
        case "rectangle", "cuboid": return CGPoint(x: p.x + w * a, y: p.y + h * b)
        case "circle", "sphere":
            let radius = (abs(a)).squareRoot(), theta = b * Double.pi
            return CGPoint(x: p.x + w * radius * cos(theta), y: p.y + h * radius * sin(theta))
        default: return p
        }
    }
}
