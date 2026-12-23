/// What Metal's pixel formats need of the memory of a picture. They are known by the numbers that Metal gives them.
public enum MetalFormats {
    /// The bytes of a pixel, or nil for a format that isn't for pictures of this kind.
    public static func bytesPerPixel(_ format: UInt) -> Int? {
        switch format {
        case 1, 10...14: 1
        case 20...25, 30...34, 40...43, 240, 241: 2
        case 53...55, 60...65, 70...74, 80, 81, 90...94, 554, 555: 4
        case 103...105, 110...115, 552, 553: 8
        case 123...125: 16
        default: nil
        }
    }
}
