#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(Musl)
import Musl
#endif

/// Appearance-independent color arithmetic shared by the AppKit providers.
public enum ColorEffects {
    /// Converts sRGB components through linear light, preserving the sign of
    /// out-of-gamut extended-range components.
    public static func exposedComponent(_ component: Double, multiplier: Double) -> Double {
        let magnitude = abs(component)
        let linear = magnitude <= 0.04045 ? magnitude / 12.92 : pow((magnitude + 0.055) / 1.055, 2.4)
        let exposed = linear * multiplier
        let encoded = exposed <= 0.0031308 ? exposed * 12.92 : 1.055 * pow(exposed, 1 / 2.4) - 0.055
        return component.sign == .minus ? -encoded : encoded
    }

    public static func linearExposure(_ exposure: Double) -> Double {
        max(1, exp2(exposure))
    }

    /// Blends component-based colors already converted to the same space.
    public static func blend<T: BinaryFloatingPoint>(_ first: [T], _ second: [T], fraction: T) -> [T] {
        let fraction = max(0, min(1, fraction))
        return zip(first, second).map { $0 * (1 - fraction) + $1 * fraction }
    }

    /// The default appearance's system effect overlays, measured through
    /// NSColor's public colorWithSystemEffect: API on macOS 27.
    public static func systemEffect(_ effect: Int, color: [Double], appearanceName: String) -> [Double] {
        guard color.count == 4, effect != 0 else { return color }
        let appearance = AppearanceDescriptor(requestedName: appearanceName).name
        let dark = appearance == AppearanceDescriptor.darkAqua || appearance == AppearanceDescriptor.vibrantDark
        if effect == 3 {
            return Array(color.prefix(3)) + [color[3] * (dark ? 0.5 : 0.35)]
        }
        let overlay: Double
        switch effect {
        case 1: overlay = dark ? 46.0 / 255 : 40.0 / 255
        case 2: overlay = dark ? 82.0 / 255 : 72.0 / 255
        case 4: overlay = dark ? 61.0 / 255 : 72.0 / 255
        default: return color
        }
        let alpha = max(0, min(1, color[3]))
        let coverage = dark ? alpha : alpha * (1 - overlay / 2)
        let opacity = coverage + overlay
        let components = color.prefix(3).map { component in
            let value = dark ? component * coverage + overlay : component * coverage - max(0, opacity - 1)
            return roundedByte(value)
        }
        return components + [roundedByte(opacity)]
    }

    private static func roundedByte(_ value: Double) -> Double {
        (max(0, min(1, value)) * 255).rounded() / 255
    }

    /// Maps the legacy NSControlTint values to the System color catalog.
    public static func tintName(_ tint: UInt) -> String {
        switch tint {
        case 0, 1: return "blueControlTintColor"
        case 6: return "graphiteControlTintColor"
        default: return "clearControlTintColor"
        }
    }
}
