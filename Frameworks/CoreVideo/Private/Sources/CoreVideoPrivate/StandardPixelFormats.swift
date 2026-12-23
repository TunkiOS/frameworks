// The formats that a program can use without a compressing processor: what a pixel of each is made of. The numbers are what the system
// says of them through CVPixelFormatDescriptionCreateWithPixelFormatType on macOS 27.0.

extension PixelFormat {
    /// All formats that are known without a program having told of them, in the order the system has them in.
    public static let standard: [PixelFormat] = [
        // OneComponent8
        PixelFormat("L008", [.gray], component: 8, range: .full,
                    pixel: .init(bits: 8),
                    works: [.image, .bitmapContext, .openGL, .openGLTextureCache],
                    bitmapInfo: 0, openGL: .init(format: 6403, internalFormat: 6403, type: 5121)),
        // OneComponent16
        PixelFormat("L016", [.gray], component: 16, range: .full,
                    pixel: .init(bits: 16),
                    works: [.image, .bitmapContext, .openGL, .openGLTextureCache, .surfaceOpenGLTexture],
                    bitmapInfo: 0, openGL: .init(format: 6403, internalFormat: 6403, type: 5123)),
        // OneComponent16Half
        PixelFormat("L00h", [.gray], component: 16, range: .full,
                    pixel: .init(bits: 16),
                    works: [.openGL, .openGLTextureCache], fails: [.image, .bitmapContext],
                    openGL: .init(format: 6403, internalFormat: 6403, type: 5131)),
        // DisparityFloat16
        PixelFormat("hdis", [], component: 16, range: .full,
                    pixel: .init(bits: 16),
                    works: [.openGL, .openGLTextureCache, .surfaceOpenGLTexture], fails: [.image, .bitmapContext, .surfaceCoreAnimation],
                    openGL: .init(format: 6403, internalFormat: 6403, type: 5131)),
        // DepthFloat16
        PixelFormat("hdep", [], component: 16, range: .full,
                    pixel: .init(bits: 16),
                    works: [.openGL, .openGLTextureCache, .surfaceOpenGLTexture], fails: [.image, .bitmapContext, .surfaceCoreAnimation],
                    openGL: .init(format: 6403, internalFormat: 6403, type: 5131)),
        // DisparityFloat32
        PixelFormat("fdis", [], component: 32, range: .full,
                    pixel: .init(bits: 32),
                    works: [.openGL, .openGLTextureCache, .surfaceOpenGLTexture], fails: [.image, .bitmapContext, .surfaceCoreAnimation],
                    openGL: .init(format: 6403, internalFormat: 6403, type: 5126)),
        // DepthFloat32
        PixelFormat("fdep", [], component: 32, range: .full,
                    pixel: .init(bits: 32),
                    works: [.openGL, .openGLTextureCache, .surfaceOpenGLTexture], fails: [.image, .bitmapContext, .surfaceCoreAnimation],
                    openGL: .init(format: 6403, internalFormat: 6403, type: 5126)),
        // 32BGRA
        PixelFormat("BGRA", [.alpha, .rgb], component: 8, range: .full,
                    pixel: .init(bits: 32, black: [0x00, 0x00, 0x00, 0xff]),
                    works: [.image, .bitmapContext, .openGL, .openGLTextureCache, .surfaceCoreAnimation, .surfaceOpenGLTexture,
                             .surfaceOpenGLFramebuffer],
                    bitmapInfo: 8196, openGL: .init(format: 32993, internalFormat: 32856, type: 33639)),
        // 420YpCbCr8BiPlanarVideoRange
        PixelFormat("420v", [.yCbCr], component: 8, range: .video,
                    planes: [.init(bits: 8, black: [0x10]), .init(bits: 16, across: 2, down: 2, black: [0x80, 0x80])],
                    works: [.surfaceCoreAnimation]),
        // 32ARGB
        PixelFormat(32, [.alpha, .rgb], component: 8, range: .full,
                    pixel: .init(bits: 32, black: [0xff, 0x00, 0x00, 0x00]),
                    works: [.image, .bitmapContext, .openGL, .openGLTextureCache, .quickDraw],
                    bitmapInfo: 16388, openGL: .init(format: 32993, internalFormat: 32856, type: 32821)),
        // 24RGB
        PixelFormat(24, [.rgb], component: 8,
                    pixel: .init(bits: 24),
                    works: [.image, .openGL, .openGLTextureCache, .quickDraw], fails: [.bitmapContext],
                    bitmapInfo: 0, openGL: .init(format: 6407, internalFormat: 32849, type: 5121)),
        // 16BE555
        PixelFormat(16, [.alpha, .rgb], component: 5, pixel: .init(bits: 16, black: [0x80, 0x00]), works: [.quickDraw]),
        // 422YpCbCr8
        PixelFormat("2vuy", [.yCbCr], component: 8, range: .video,
                    pixel: .init(bits: 32, blockWidth: 2, across: 2, black: [0x80, 0x10, 0x80, 0x10]),
                    works: [.openGL, .openGLTextureCache, .surfaceCoreAnimation, .surfaceOpenGLTexture],
                    openGL: .init(format: 34233, internalFormat: 6407, type: 34234)),
        // 422YpCbCr8_yuvs
        PixelFormat("yuvs", [.yCbCr], component: 8, range: .video,
                    pixel: .init(bits: 32, blockWidth: 2, across: 2, black: [0x10, 0x80, 0x10, 0x80]),
                    works: [.openGL, .openGLTextureCache, .surfaceCoreAnimation, .surfaceOpenGLTexture],
                    openGL: .init(format: 34233, internalFormat: 6407, type: 34235)),
        // 422YpCbCr8FullRange
        PixelFormat("yuvf", [.yCbCr], component: 8, range: .full,
                    pixel: .init(bits: 32, blockWidth: 2, across: 2, black: [0x00, 0x80, 0x00, 0x80]),
                    works: [.openGL, .openGLTextureCache, .surfaceCoreAnimation, .surfaceOpenGLTexture],
                    openGL: .init(format: 34233, internalFormat: 6407, type: 34235)),
        // 8IndexedGray_WhiteIsZero
        PixelFormat(40, [.gray], component: 8, pixel: .init(bits: 8, black: [0xff]), works: [.quickDraw]),
        // OneComponent10
        PixelFormat("L010", [.gray], component: 10, range: .full, pixel: .init(bits: 16), fails: [.image, .bitmapContext]),
        // OneComponent12
        PixelFormat("L012", [.gray], component: 12, range: .full, pixel: .init(bits: 16), fails: [.image, .bitmapContext]),
        // TwoComponent8
        PixelFormat("2C08", [], component: 8,
                    pixel: .init(bits: 16),
                    works: [.openGL, .openGLTextureCache],
                    openGL: .init(format: 33319, internalFormat: 33319, type: 5121)),
        // TwoComponent16
        PixelFormat("2C16", [], component: 16,
                    pixel: .init(bits: 32),
                    works: [.openGL, .openGLTextureCache, .surfaceOpenGLTexture],
                    openGL: .init(format: 33319, internalFormat: 33319, type: 5123)),
        // 4444YpCbCrA8R
        PixelFormat("r408", [.alpha, .yCbCr], component: 8, pixel: .init(bits: 32, black: [0xff, 0x00, 0x80, 0x80])),
        // 4444YpCbCrA8
        PixelFormat("v408", [.alpha, .yCbCr], component: 8, range: .video, pixel: .init(bits: 32, black: [0x80, 0x10, 0x80, 0xeb])),
        // 4444AYpCbCr8
        PixelFormat("y408", [.alpha, .yCbCr], component: 8, range: .video,
                    pixel: .init(bits: 32, black: [0xff, 0x10, 0x80, 0x80]),
                    works: [.openGLTextureCache]),
        // 4444AYpCbCr16
        PixelFormat("y416", [.alpha, .yCbCr], component: 16, range: .video,
                    pixel: .init(bits: 64, black: [0xff, 0xff, 0x00, 0x10, 0x00, 0x80, 0x00, 0x80]),
                    works: [.surfaceCoreAnimation]),
        // 64ARGB
        PixelFormat("b64a", [.alpha, .rgb], component: 16, range: .full,
                    pixel: .init(bits: 64, black: [0xff, 0xff, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00])),
        // 48RGB
        PixelFormat("b48r", [.rgb], component: 16, range: .full, pixel: .init(bits: 48)),
        // 32AlphaGray
        PixelFormat("b32a", [.alpha, .gray], component: 32, range: .full, pixel: .init(bits: 32, black: [0xff, 0xff, 0x00, 0x00])),
        // 16Gray
        PixelFormat("b16g", [.gray], component: 16, range: .full, pixel: .init(bits: 16)),
        // 30RGB
        PixelFormat("R10k", [.rgb], component: 10, range: .full, pixel: .init(bits: 32)),
        // 30RGB_r210
        PixelFormat("r210", [.rgb], component: 10, range: .video, pixel: .init(bits: 32)),
        // 444YpCbCr8
        PixelFormat("v308", [.yCbCr], component: 8, range: .video, pixel: .init(bits: 24, black: [0x80, 0x10, 0x80])),
        // 422YpCbCr16
        PixelFormat("v216", [.yCbCr], component: 16, range: .video,
                    pixel: .init(bits: 64, blockWidth: 2, across: 2, black: [0x00, 0x80, 0x00, 0x10, 0x00, 0x80, 0x00, 0x10]),
                    works: [.surfaceCoreAnimation]),
        // 422YpCbCr10
        PixelFormat("v210", [.yCbCr], component: 10, range: .video,
                    pixel: .init(bits: 128, blockWidth: 6, blocksInStep: 8, across: 2, black: [0x00, 0x02, 0x01, 0x20, 0x40, 0x00,
                     0x08, 0x04, 0x00, 0x02, 0x01, 0x20, 0x40, 0x00, 0x08, 0x04])),
        // 444YpCbCr10
        PixelFormat("v410", [.yCbCr], component: 10, range: .video,
                    pixel: .init(bits: 32, black: [0x00, 0x08, 0x04, 0x80]),
                    works: [.openGLTextureCache]),
        // 4444AYpCbCrFloat
        PixelFormat("r4fl", [.alpha, .yCbCr], component: 32,
                    pixel: .init(bits: 128, black: [0x00, 0x00, 0x80, 0x3f, 0x00, 0x00, 0x00, 0x00, 0x81, 0x80, 0x00, 0x3f, 0x81, 0x80,
                     0x00, 0x3f]),
                    works: [.openGLTextureCache]),
        // 14Bayer_GRBG
        PixelFormat("grb4", [.sensels], component: 14, pixel: .init(bits: 16)),
        // 14Bayer_RGGB
        PixelFormat("rgg4", [.sensels], component: 14, pixel: .init(bits: 16)),
        // 14Bayer_BGGR
        PixelFormat("bgg4", [.sensels], component: 14, pixel: .init(bits: 16)),
        // 14Bayer_GBRG
        PixelFormat("gbr4", [.sensels], component: 14, pixel: .init(bits: 16)),
        // 420YpCbCr8BiPlanarFullRange
        PixelFormat("420f", [.yCbCr], component: 8, range: .full,
                    planes: [.init(bits: 8, black: [0x00]), .init(bits: 16, across: 2, down: 2, black: [0x80, 0x80])],
                    works: [.surfaceCoreAnimation]),
        // 422YpCbCr8BiPlanarVideoRange
        PixelFormat("422v", [.yCbCr], component: 8, range: .video,
                    planes: [.init(bits: 8, black: [0x10]), .init(bits: 16, across: 2, black: [0x80, 0x80])],
                    works: [.surfaceCoreAnimation]),
        // 422YpCbCr8BiPlanarFullRange
        PixelFormat("422f", [.yCbCr], component: 8, range: .full,
                    planes: [.init(bits: 8, black: [0x00]), .init(bits: 16, across: 2, black: [0x80, 0x80])],
                    works: [.surfaceCoreAnimation]),
        // 444YpCbCr8BiPlanarVideoRange
        PixelFormat("444v", [.yCbCr], component: 8, range: .video,
                    planes: [.init(bits: 8, black: [0x10]), .init(bits: 16, black: [0x80, 0x80])],
                    works: [.surfaceCoreAnimation]),
        // 444YpCbCr8BiPlanarFullRange
        PixelFormat("444f", [.yCbCr], component: 8, range: .full,
                    planes: [.init(bits: 8, black: [0x00]), .init(bits: 16, black: [0x80, 0x80])],
                    works: [.surfaceCoreAnimation]),
        // 420YpCbCr8VideoRange_8A_TriPlanar
        PixelFormat("v0a8", [.alpha, .yCbCr], component: 8, range: .video, planes: [.init(bits: 8, black: [0x10]),
                      .init(bits: 16, across: 2, down: 2, black: [0x80, 0x80]),
                      .init(bits: 8, black: [0x10])],
                    works: [.surfaceCoreAnimation]),
        // 420YpCbCr8Planar
        PixelFormat("y420", [.yCbCr], component: 8, range: .video, planes: [.init(bits: 8, black: [0x10]),
                      .init(bits: 8, across: 2, down: 2, black: [0x80]),
                      .init(bits: 8, across: 2, down: 2, black: [0x80])]),
        // 420YpCbCr8PlanarFullRange
        PixelFormat("f420", [.yCbCr], component: 8, range: .full, planes: [.init(bits: 8, black: [0x00]),
                      .init(bits: 8, across: 2, down: 2, black: [0x80]),
                      .init(bits: 8, across: 2, down: 2, black: [0x80])]),
        // 422YpCbCr_4A_8BiPlanar
        PixelFormat("a2vy", [.alpha, .yCbCr], component: 8, range: .video,
                    planes: [.init(bits: 32, blockWidth: 2, black: [0x80, 0x10, 0x80, 0x10]), .init(bits: 8, black: [0xff])], across: 2),
        // OneComponent32Float
        PixelFormat("L00f", [.gray], component: 32, range: .full,
                    pixel: .init(bits: 32),
                    works: [.image, .bitmapContext, .openGL, .openGLTextureCache],
                    bitmapInfo: 256, openGL: .init(format: 6403, internalFormat: 6403, type: 5126)),
        // TwoComponent16Half
        PixelFormat("2C0h", [], component: 16,
                    pixel: .init(bits: 32),
                    works: [.openGL, .openGLTextureCache], fails: [.image, .bitmapContext],
                    openGL: .init(format: 33319, internalFormat: 33319, type: 5131)),
        // TwoComponent32Float
        PixelFormat("2C0f", [], component: 32,
                    pixel: .init(bits: 64),
                    works: [.openGL, .openGLTextureCache], fails: [.image, .bitmapContext],
                    openGL: .init(format: 33319, internalFormat: 33319, type: 5126)),
        // 64RGBAHalf
        PixelFormat("RGhA", [.alpha, .rgb], component: 16, range: .full,
                    pixel: .init(bits: 64, black: [0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x3c]),
                    works: [.openGL, .openGLTextureCache, .surfaceCoreAnimation, .surfaceOpenGLTexture], fails: [.image, .bitmapContext],
                    openGL: .init(format: 6408, internalFormat: 6408, type: 5131)),
        // 128RGBAFloat
        PixelFormat("RGfA", [.alpha, .rgb], component: 32, range: .full,
                    pixel: .init(bits: 128, black: [0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00,
                     0x80, 0x3f]),
                    works: [.image, .bitmapContext, .openGL, .openGLTextureCache, .surfaceCoreAnimation, .surfaceOpenGLTexture],
                    bitmapInfo: 8451, openGL: .init(format: 6408, internalFormat: 6408, type: 5126)),
        // ARGB2101010LEPacked
        PixelFormat("l10r", [.alpha, .rgb], component: 10, range: .full,
                    pixel: .init(bits: 32, black: [0x00, 0x00, 0x00, 0xc0]),
                    works: [.openGL, .openGLTextureCache, .surfaceOpenGLTexture], fails: [.image, .bitmapContext],
                    openGL: .init(format: 32993, internalFormat: 32857, type: 33640)),
        // 30RGBLEPackedWideGamut
        PixelFormat("w30r", [.rgb], component: 10, range: .wide,
                    pixel: .init(bits: 32, black: [0x80, 0x01, 0x06, 0x18]),
                    works: [.openGL, .openGLTextureCache, .surfaceCoreAnimation, .surfaceOpenGLTexture], fails: [.image, .bitmapContext],
                    openGL: .init(format: 32993, internalFormat: 32857, type: 33640)),
        // 40ARGBLEWideGamut
        PixelFormat("w40a", [.alpha, .rgb], component: 10,
                    pixel: .init(bits: 64, black: [0x80, 0x01, 0x80, 0x01, 0x80, 0x01, 0x80, 0x01]), fails: [.image, .bitmapContext]),
        // 40ARGBLEWideGamutPremultiplied
        PixelFormat("w40m", [.alpha, .rgb], component: 10, range: .wide,
                    pixel: .init(bits: 64, black: [0x80, 0x01, 0x80, 0x01, 0x80, 0x01, 0x80, 0x01]), fails: [.image, .bitmapContext]),
        // 420YpCbCr10BiPlanarVideoRange
        PixelFormat("x420", [.yCbCr], component: 10, range: .video,
                    planes: [.init(bits: 16, black: [0x00, 0x10]), .init(bits: 32, across: 2, down: 2, black: [0x00, 0x80, 0x00, 0x80])],
                    works: [.openGL, .openGLTextureCache, .surfaceCoreAnimation, .surfaceOpenGLTexture], fails: [.image, .bitmapContext]),
        // 420YpCbCr10BiPlanarFullRange
        PixelFormat("xf20", [.yCbCr], component: 10, range: .full,
                    planes: [.init(bits: 16), .init(bits: 32, across: 2, down: 2, black: [0x00, 0x80, 0x00, 0x80])],
                    works: [.openGL, .openGLTextureCache, .surfaceCoreAnimation, .surfaceOpenGLTexture], fails: [.image, .bitmapContext]),
        // 422YpCbCr10BiPlanarVideoRange
        PixelFormat("x422", [.yCbCr], component: 10, range: .video,
                    planes: [.init(bits: 16, black: [0x00, 0x10]), .init(bits: 32, across: 2, black: [0x00, 0x80, 0x00, 0x80])],
                    works: [.surfaceCoreAnimation], fails: [.image, .bitmapContext]),
        // 444YpCbCr10BiPlanarVideoRange
        PixelFormat("x444", [.yCbCr], component: 10, range: .video,
                    planes: [.init(bits: 16, black: [0x00, 0x10]), .init(bits: 32, black: [0x00, 0x80, 0x00, 0x80])],
                    works: [.surfaceCoreAnimation], fails: [.image, .bitmapContext]),
        // 422YpCbCr10BiPlanarFullRange
        PixelFormat("xf22", [.yCbCr], component: 10, range: .full,
                    planes: [.init(bits: 16), .init(bits: 32, across: 2, black: [0x00, 0x80, 0x00, 0x80])],
                    works: [.surfaceCoreAnimation], fails: [.image, .bitmapContext]),
        // 444YpCbCr10BiPlanarFullRange
        PixelFormat("xf44", [.yCbCr], component: 10, range: .full,
                    planes: [.init(bits: 16), .init(bits: 32, black: [0x00, 0x80, 0x00, 0x80])],
                    works: [.surfaceCoreAnimation], fails: [.image, .bitmapContext]),
        // 30RGBLE_8A_BiPlanar
        PixelFormat("b3a8", [.alpha, .rgb], component: 10, range: .wide,
                    planes: [.init(bits: 32), .init(bits: 8, black: [0xff])], fails: [.image, .bitmapContext]),
        // 96VersatileBayerPacked12
        PixelFormat("btp2", [.sensels, .versatileSensels], component: 12, pixel: .init(bits: 96, blockWidth: 8)),
        // 64RGBALE
        PixelFormat("l64r", [.alpha, .rgb], component: 16,
                    pixel: .init(bits: 64, black: [0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0xff, 0xff]),
                    works: [.openGL, .openGLTextureCache],
                    openGL: .init(format: 36249, internalFormat: 36214, type: 5123)),
        // 444YpCbCr16VideoRange_16A_TriPlanar
        PixelFormat("s4as", [.alpha, .yCbCr], component: 16, range: .video, planes: [.init(bits: 16, black: [0x00, 0x10]),
                      .init(bits: 32, black: [0x00, 0x80, 0x00, 0x80]),
                      .init(bits: 16, black: [0xff, 0xff])],
                    works: [.openGLES, .surfaceCoreAnimation, .surfaceOpenGLESTexture, .surfaceOpenGLESFramebuffer]),
        // 422YpCbCr16BiPlanarVideoRange
        PixelFormat("sv22", [.yCbCr], component: 16, range: .video,
                    planes: [.init(bits: 16, black: [0x00, 0x10]), .init(bits: 32, across: 2, black: [0x00, 0x80, 0x00, 0x80])],
                    works: [.openGLES, .surfaceCoreAnimation, .surfaceOpenGLESTexture, .surfaceOpenGLESFramebuffer]),
        // 444YpCbCr16BiPlanarVideoRange
        PixelFormat("sv44", [.yCbCr], component: 16, range: .video,
                    planes: [.init(bits: 16, black: [0x00, 0x10]), .init(bits: 32, black: [0x00, 0x80, 0x00, 0x80])],
                    works: [.openGLES, .surfaceCoreAnimation, .surfaceOpenGLESTexture, .surfaceOpenGLESFramebuffer]),
        // 16VersatileBayer
        PixelFormat("bp16", [.sensels, .versatileSensels], component: 16, range: .full, pixel: .init(bits: 16)),
        // 64RGBA_DownscaledProResRAW
        PixelFormat("bp64", [.rgb], component: 64, range: .full,
                    pixel: .init(bits: 64, black: [0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0xff, 0xff]),
                    works: [.openGLES, .surfaceOpenGLESTexture, .surfaceOpenGLESFramebuffer]),
    ]
}
