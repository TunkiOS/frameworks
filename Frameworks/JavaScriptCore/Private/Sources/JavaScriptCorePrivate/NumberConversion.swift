/// How JavaScript's numbers become integers.
public enum NumberConversion {
    /// The low 32 bits of a number without its fraction, as ECMAScript's ToInt32 has them. NaN and the infinities are 0.
    public static func int32(_ number: Double) -> Int32 {
        guard number.isFinite else { return 0 }
        let rest = number.rounded(.towardZero).truncatingRemainder(dividingBy: 0x1p32)
        return Int32(truncatingIfNeeded: Int64(rest))
    }

    /// The nearest integer of 64 bits without the fraction. NaN is 0.
    public static func clampedInt64(_ number: Double) -> Int64 {
        number.isNaN ? 0 : number >= 0x1p63 ? .max : number < -0x1p63 ? .min : Int64(number)
    }

    public static func clampedUInt64(_ number: Double) -> UInt64 {
        !(number > 0) ? 0 : number >= 0x1p64 ? .max : UInt64(number)
    }
}
