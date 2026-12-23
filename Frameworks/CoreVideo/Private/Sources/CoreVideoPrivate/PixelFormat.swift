/// The number that names a pixel format: a small number, or four characters.
public struct PixelFormatCode: Hashable, Sendable, ExpressibleByIntegerLiteral, ExpressibleByStringLiteral {
    public var number: UInt32
    public init(_ number: UInt32) { self.number = number }
    public init(integerLiteral value: UInt32) { number = value }
    /// The four characters have to be ones of ASCII.
    public init(stringLiteral value: String) { number = value.utf8.reduce(0) { $0 << 8 | UInt32($1) } }

    /// The four characters if they can all be printed, and the number in digits if not.
    public var text: String {
        let characters = [24, 16, 8, 0].map { UInt8(truncatingIfNeeded: number >> $0) }
        guard characters.allSatisfy({ (0x20...0x7e).contains($0) }) else { return String(number) }
        return String(decoding: characters, as: UTF8.self)
    }
}

/// The pixels of one plane, or of a whole buffer that has no planes. The smallest piece that starts on its own is a block.
public struct PlaneFormat: Hashable, Sendable {
    /// The size of a block in bits, and in pixels of the plane.
    public var bits: Int, blockWidth: Int, blockHeight: Int
    /// A row has a multiple of so many blocks.
    public var blocksInStep: Int
    /// How many pixels of the picture one of the plane stands for.
    public var across: Int, down: Int
    /// The bytes of a black block, empty if black is all zeros.
    public var black: [UInt8]

    public init(bits: Int, blockWidth: Int = 1, blockHeight: Int = 1, blocksInStep: Int = 1, across: Int = 1, down: Int = 1, black: [UInt8] = []) {
        (self.bits, self.blockWidth, self.blockHeight, self.blocksInStep) = (bits, blockWidth, blockHeight, blocksInStep)
        (self.across, self.down, self.black) = (across, down, black)
    }

    /// The bytes of a block, rounded up.
    var bytes: Int { (bits + 7) / 8 }
}

/// What a pixel format is made of.
public struct PixelFormat: Hashable, Sendable {
    public struct Contents: OptionSet, Hashable, Sendable {
        public let rawValue: Int
        public init(rawValue: Int) { self.rawValue = rawValue }
        public static let alpha = Contents(rawValue: 1), gray = Contents(rawValue: 2), rgb = Contents(rawValue: 4)
        public static let yCbCr = Contents(rawValue: 8)
        /// The colors of single sensor elements, which are in pairs of rows.
        public static let sensels = Contents(rawValue: 16), versatileSensels = Contents(rawValue: 32)
    }
    public enum Range: String, Sendable { case video = "VideoRange", full = "FullRange", wide = "WideRange" }
    /// What can use pictures of the format, named by the attribute that asks for it.
    public enum Use: String, CaseIterable, Sendable {
        case image = "CGImageCompatibility", bitmapContext = "CGBitmapContextCompatibility"
        case openGL = "OpenGLCompatibility", openGLTextureCache = "OpenGLTextureCacheCompatibility", openGLES = "OpenGLESCompatibility"
        case surfaceCoreAnimation = "IOSurfaceCoreAnimationCompatibility"
        case surfaceOpenGLTexture = "IOSurfaceOpenGLTextureCompatibility", surfaceOpenGLFramebuffer = "IOSurfaceOpenGLFBOCompatibility"
        case surfaceOpenGLESTexture = "IOSurfaceOpenGLESTextureCompatibility"
        case surfaceOpenGLESFramebuffer = "IOSurfaceOpenGLESFBOCompatibility"
        case quickDraw = "QDCompatibility"
    }
    /// How OpenGL reads the pixels.
    public struct OpenGL: Hashable, Sendable {
        public var format: UInt32, internalFormat: UInt32, type: UInt32
        public init(format: UInt32, internalFormat: UInt32, type: UInt32) {
            (self.format, self.internalFormat, self.type) = (format, internalFormat, type)
        }
    }

    public var code: PixelFormatCode
    public var contents: Contents
    public var bitsPerComponent: Int?
    public var range: Range?
    /// One for a format without planes.
    public var planes: [PlaneFormat]
    public var isPlanar: Bool
    /// How many pixels a color stands for, if the planes don't say it.
    public var across: Int
    public var uses: Set<Use>
    /// The uses that the description says are not possible. It is silent of others.
    public var refusals: Set<Use>
    public var bitmapInfo: UInt32?
    public var openGL: OpenGL?

    public init(_ code: PixelFormatCode, _ contents: Contents, component: Int?, range: Range? = nil, planes: [PlaneFormat], across: Int = 1,
                works uses: Set<Use> = [], fails refusals: Set<Use> = [], bitmapInfo: UInt32? = nil, openGL: OpenGL? = nil) {
        (self.code, self.contents, self.bitsPerComponent, self.range, self.planes) = (code, contents, component, range, planes)
        (self.isPlanar, self.across, self.uses, self.refusals, self.bitmapInfo, self.openGL) = (true, across, uses, refusals, bitmapInfo, openGL)
    }

    public init(_ code: PixelFormatCode, _ contents: Contents, component: Int?, range: Range? = nil, pixel: PlaneFormat,
                works uses: Set<Use> = [], fails refusals: Set<Use> = [], bitmapInfo: UInt32? = nil, openGL: OpenGL? = nil) {
        self.init(code, contents, component: component, range: range, planes: [pixel], across: 1, works: uses, fails: refusals,
                  bitmapInfo: bitmapInfo, openGL: openGL)
        isPlanar = false
    }
}
