/// The red, green and blue of a hue, saturation and brightness.
public func rgb<Scalar: BinaryFloatingPoint>(hue: Scalar, saturation: Scalar, brightness: Scalar) -> [Scalar] {
    // QUIRK: macOS 27.0.1 NSColor(hue:saturation:brightness:alpha:)
    // accepts hue 1 as red and truncates the sector for small negative hues.
    // The public factory returns black for hue values beyond those sectors.
    // The portable tests and native ColorTests pin these observed cases.
    if hue.isNaN { return [brightness, .nan, brightness * (1 - saturation)] }
    guard hue > -1 / 6, hue <= 1 else { return [0, 0, 0] }
    let h = hue == 1 ? 0 : hue * 6
    let sector = Int(h)
    let f = h - Scalar(sector)
    let p = brightness * (1 - saturation)
    let q = brightness * (1 - saturation * f)
    let t = brightness * (1 - saturation * (1 - f))
    switch sector {
    case 0: return [brightness, t, p]
    case 1: return [q, brightness, p]
    case 2: return [p, brightness, t]
    case 3: return [p, q, brightness]
    case 4: return [t, p, brightness]
    default: return [brightness, p, q]
    }
}

/// Hue, saturation and brightness of the RGB components.
public func hsb<Scalar: BinaryFloatingPoint>(red r: Scalar, green g: Scalar, blue b: Scalar) -> (Scalar, Scalar, Scalar) {
    let high = max(r, g, b), low = min(r, g, b), delta = high - low
    let brightness = high
    guard high > 0, delta > 0 else { return (0, 0, brightness) }
    var hue: Scalar
    if r == high { hue = (g - b) / delta } else if g == high { hue = 2 + (b - r) / delta } else { hue = 4 + (r - g) / delta }
    hue /= 6
    // QUIRK: a pure red has hue 1, not 0: a computed hue of 0 or less, with color present, gets 1 added. Observed with hueComponent of red and of other colors on macOS 27.0.1; pinned by ColorTests.
    if hue <= 0 { hue += 1 }
    return (hue, delta / high, brightness)
}
