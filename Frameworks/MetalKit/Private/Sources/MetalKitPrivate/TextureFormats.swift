/// The raw values of Metal's pixel formats that textures are loaded in.
public enum TextureFormat {
    public static let r8: UInt = 10, r16: UInt = 20, rg8: UInt = 30
    public static let rgba8: UInt = 70, bgra8: UInt = 80, rgba16: UInt = 110

    /// The format with the same bytes that holds sRGB values, or the format itself when there is none.
    public static func sRGB(_ format: UInt) -> UInt {
        switch format {
        case r8, rg8, rgba8, bgra8: format + 1
        case 130, 132, 134, 152: format + 1             // BC1, BC2, BC3, BC7
        case 160, 162, 164, 166: format + 1             // PVRTC
        case 178, 180, 182: format + 1                  // EAC with alpha, ETC2, ETC2 with one bit of alpha
        case 204...208, 210...218: format - 18          // ASTC
        default: format
        }
    }

    /// The format of texels with 1, 2 or 4 channels of 8 or 16 bits whole, or of 16 or 32 bits floating.
    public static func texels(channels: Int, bits: Int, isFloat: Bool) -> UInt? {
        let formats: [UInt]
        switch (bits, isFloat) {
        case (8, false): formats = [r8, rg8, rgba8]
        case (16, false): formats = [r16, 60, rgba16]
        case (16, true): formats = [25, 65, 115]
        case (32, true): formats = [55, 105, 125]
        default: return nil
        }
        switch channels {
        case 1: return formats[0]
        case 2: return formats[1]
        case 4: return formats[2]
        default: return nil
        }
    }
}

/// Sizes of textures and their levels.
public enum TextureSize {
    /// How many levels a full chain of mipmaps has.
    public static func levels(width: Int, height: Int) -> Int {
        let longest = UInt(max(width, height, 1))
        return UInt.bitWidth - longest.leadingZeroBitCount
    }

    /// The size of a level along one side.
    public static func side(_ size: Int, level: Int) -> Int { max(size >> level, 1) }
}

/// Which parts of a depth and stencil format there are.
public enum DepthStencil {
    /// Whether a pixel format holds depths.
    public static func hasDepth(_ format: UInt) -> Bool { [250, 252, 255, 260].contains(format) }
    /// Whether a pixel format holds stencil values.
    public static func hasStencil(_ format: UInt) -> Bool { [253, 255, 260, 261, 262].contains(format) }
}
