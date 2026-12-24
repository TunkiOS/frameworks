/// IEEE half precision, kept as its 16 bits, to single precision.
func halfToFloat(_ h: UInt16) -> Float {
    let sign = UInt32(h & 0x8000) << 16
    var exponent = UInt32(h >> 10) & 0x1f, mantissa = UInt32(h) & 0x3ff
    let bits: UInt32
    if exponent == 0x1f {
        bits = sign | 0x7f80_0000 | (mantissa << 13)
    } else if exponent != 0 {
        bits = sign | ((exponent + 112) << 23) | (mantissa << 13)
    } else if mantissa == 0 {
        bits = sign
    } else {
        exponent = 113
        while mantissa & 0x400 == 0 {
            mantissa <<= 1
            exponent -= 1
        }
        bits = sign | (exponent << 23) | ((mantissa & 0x3ff) << 13)
    }
    return Float(bitPattern: bits)
}

/// Single precision to the 16 bits of IEEE half precision, rounding to the nearest and ties to even.
func floatToHalf(_ f: Float) -> UInt16 {
    let bits = f.bitPattern
    let sign = (bits >> 16) & 0x8000, magnitude = bits & 0x7fff_ffff
    if magnitude >= 0x7f80_0000 {
        return UInt16(sign | 0x7c00 | (magnitude > 0x7f80_0000 ? 0x200 | ((magnitude >> 13) & 0x3ff) : 0))
    }
    if magnitude >= 0x477f_f000 { return UInt16(sign | 0x7c00) }  // rounds past the largest half
    if magnitude < 0x3880_0000 {                                   // a subnormal half, or zero
        if magnitude < 0x3300_0000 { return UInt16(sign) }
        let shift = 126 - (magnitude >> 23), mantissa = (magnitude & 0x7f_ffff) | 0x80_0000
        var half = mantissa >> shift
        let rest = mantissa & ((1 << shift) - 1), mid: UInt32 = 1 << (shift - 1)
        if rest > mid || (rest == mid && half & 1 != 0) { half += 1 }
        return UInt16(sign | half)
    }
    var half = (magnitude - 0x3800_0000) >> 13
    let rest = magnitude & 0x1fff
    if rest > 0x1000 || (rest == 0x1000 && half & 1 != 0) { half += 1 }
    return UInt16(sign | half)
}
