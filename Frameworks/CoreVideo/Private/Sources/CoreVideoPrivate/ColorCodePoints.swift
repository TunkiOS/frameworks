/// A part of how a picture's colors are coded, with the numbers that ITU-T H.273 gives its choices.
public enum ColorCodePoints: Sendable {
    case primaries, transferFunction, matrix

    /// The number for a choice that isn't known.
    public static let unspecified = 2

    /// The names that stand for one number, by which each is also found again.
    private var names: [Int: String] {
        switch self {
        case .primaries:
            [1: "ITU_R_709_2", 5: "EBU_3213", 6: "SMPTE_C", 9: "ITU_R_2020", 11: "DCI_P3", 12: "P3_D65", 22: "P22"]
        case .transferFunction:
            [1: "ITU_R_709_2", 7: "SMPTE_240M_1995", 8: "Linear", 13: "IEC_sRGB", 16: "SMPTE_ST_2084_PQ", 17: "SMPTE_ST_428_1",
             18: "ITU_R_2100_HLG"]
        case .matrix:
            [1: "ITU_R_709_2", 6: "ITU_R_601_4", 7: "SMPTE_240M_1995", 9: "ITU_R_2020", 14: "ITU_R_2100_ICtCp", 15: "IPT_C2"]
        }
    }

    // QUIRK: a number without a name gets one that has the number in it, and that name gives the number again. Observed on macOS 27.0;
    // testCodePoints pins it.
    private var prefix: String {
        switch self {
        case .primaries: "ColorPrimaries#"
        case .transferFunction: "TransferFunction#"
        case .matrix: "YCbCrMatrix#"
        }
    }

    /// The name for a number, or nil for those that say nothing.
    public func name(of number: Int) -> String? {
        if number == 0 || number == Self.unspecified { return nil }
        // Those of BT.601 and of BT.2020 with 10 and with 12 bits are the same function.
        if self == .transferFunction, [6, 14, 15].contains(number) { return names[1] }
        return names[number] ?? prefix + String(number)
    }

    /// The number for a name.
    public func number(of name: String?) -> Int {
        guard let name else { return Self.unspecified }
        if let known = names.first(where: { $0.value == name }) { return known.key }
        if self == .transferFunction, name == "ITU_R_2020" { return 14 }
        guard name.hasPrefix(prefix), let number = Int32(name.dropFirst(prefix.count)) else { return Self.unspecified }
        return Int(number)
    }
}
