#pragma once
#include <os/availability.h>
#include <TargetConditionals.h>
#include <Availability.h>
#include <AvailabilityMacros.h>
#include <CoreVideo/CVImageBuffer.h>
#include <CoreFoundation/CFArray.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

enum : OSType {
    /// 1 bit, black or white.
    kCVPixelFormatType_1Monochrome = 1,
    /// 2 bits, a number in a table of colors.
    kCVPixelFormatType_2Indexed = 2,
    /// 4 bits, a number in a table of colors.
    kCVPixelFormatType_4Indexed = 4,
    /// 8 bits, a number in a table of colors.
    kCVPixelFormatType_8Indexed = 8,
    /// 1 bit of gray, 0 being white.
    kCVPixelFormatType_1IndexedGray_WhiteIsZero = 33,
    /// 2 bits of gray, 0 being white.
    kCVPixelFormatType_2IndexedGray_WhiteIsZero = 34,
    /// 4 bits of gray, 0 being white.
    kCVPixelFormatType_4IndexedGray_WhiteIsZero = 36,
    /// 8 bits of gray, 0 being white.
    kCVPixelFormatType_8IndexedGray_WhiteIsZero = 40,
    /// RGB with 5 bits each, big-endian.
    kCVPixelFormatType_16BE555 = 16,
    /// RGB with 5 bits each, little-endian.
    kCVPixelFormatType_16LE555 = 'L555',
    /// RGB with 5 bits each and 1 of alpha, little-endian.
    kCVPixelFormatType_16LE5551 = '5551',
    /// RGB with 5, 6 and 5 bits, big-endian.
    kCVPixelFormatType_16BE565 = 'B565',
    /// RGB with 5, 6 and 5 bits, little-endian.
    kCVPixelFormatType_16LE565 = 'L565',
    /// Bytes of red, green and blue.
    kCVPixelFormatType_24RGB = 24,
    /// Bytes of blue, green and red.
    kCVPixelFormatType_24BGR = '24BG',
    /// Bytes of alpha, red, green and blue.
    kCVPixelFormatType_32ARGB = 32,
    /// Bytes of blue, green, red and alpha.
    kCVPixelFormatType_32BGRA = 'BGRA',
    /// Bytes of alpha, blue, green and red.
    kCVPixelFormatType_32ABGR = 'ABGR',
    /// Bytes of red, green, blue and alpha.
    kCVPixelFormatType_32RGBA = 'RGBA',
    /// ARGB with 16 bits each, big-endian.
    kCVPixelFormatType_64ARGB = 'b64a',
    /// RGBA with 16 bits each, little-endian.
    kCVPixelFormatType_64RGBALE = 'l64r',
    /// RGB with 16 bits each, big-endian.
    kCVPixelFormatType_48RGB = 'b48r',
    /// Alpha and gray with 16 bits each, big-endian.
    kCVPixelFormatType_32AlphaGray = 'b32a',
    /// 16 bits of gray, big-endian.
    kCVPixelFormatType_16Gray = 'b16g',
    /// RGB with 10 bits each, big-endian, the 2 unused bits being the lowest.
    kCVPixelFormatType_30RGB = 'R10k',
    /// RGB with 10 bits each in the video range, big-endian, the 2 unused bits being the highest.
    kCVPixelFormatType_30RGB_r210 = 'r210',
    /// YCbCr 4:2:2 as bytes of Cb, Y, Cr and Y.
    kCVPixelFormatType_422YpCbCr8 = '2vuy',
    /// Bytes of Cb, Y, Cr and alpha.
    kCVPixelFormatType_4444YpCbCrA8 = 'v408',
    /// Bytes of Cb, Y, Cr and alpha, for rendering: in the full range, black being 0.
    kCVPixelFormatType_4444YpCbCrA8R = 'r408',
    /// Bytes of alpha, Y, Cb and Cr.
    kCVPixelFormatType_4444AYpCbCr8 = 'y408',
    /// Alpha, Y, Cb and Cr with 16 bits each, little-endian.
    kCVPixelFormatType_4444AYpCbCr16 = 'y416',
    /// Alpha, Y, Cb and Cr as 32-bit numbers with a fraction.
    kCVPixelFormatType_4444AYpCbCrFloat = 'r4fl',
    /// Bytes of Cr, Y and Cb.
    kCVPixelFormatType_444YpCbCr8 = 'v308',
    /// YCbCr 4:2:2 with 10 to 16 bits each in 16, little-endian.
    kCVPixelFormatType_422YpCbCr16 = 'v216',
    /// YCbCr 4:2:2 with 10 bits each, 6 pixels in 16 bytes.
    kCVPixelFormatType_422YpCbCr10 = 'v210',
    /// YCbCr 4:4:4 with 10 bits each.
    kCVPixelFormatType_444YpCbCr10 = 'v410',
    /// YCbCr 4:2:0 in three planes of bytes, in the video range.
    kCVPixelFormatType_420YpCbCr8Planar = 'y420',
    /// YCbCr 4:2:0 in three planes of bytes, in the full range.
    kCVPixelFormatType_420YpCbCr8PlanarFullRange = 'f420',
    /// YCbCr 4:2:2 in one plane, and alpha in another.
    kCVPixelFormatType_422YpCbCr_4A_8BiPlanar = 'a2vy',
    /// YCbCr 4:2:0 with a plane of Y and one of CbCr, in the video range.
    kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange = '420v',
    /// YCbCr 4:2:0 with a plane of Y and one of CbCr, in the full range.
    kCVPixelFormatType_420YpCbCr8BiPlanarFullRange = '420f',
    /// YCbCr 4:2:2 with a plane of Y and one of CbCr, in the video range.
    kCVPixelFormatType_422YpCbCr8BiPlanarVideoRange = '422v',
    /// YCbCr 4:2:2 with a plane of Y and one of CbCr, in the full range.
    kCVPixelFormatType_422YpCbCr8BiPlanarFullRange = '422f',
    /// YCbCr 4:4:4 with a plane of Y and one of CbCr, in the video range.
    kCVPixelFormatType_444YpCbCr8BiPlanarVideoRange = '444v',
    /// YCbCr 4:4:4 with a plane of Y and one of CbCr, in the full range.
    kCVPixelFormatType_444YpCbCr8BiPlanarFullRange = '444f',
    /// YCbCr 4:2:2 as bytes of Y, Cb, Y and Cr, in the video range.
    kCVPixelFormatType_422YpCbCr8_yuvs = 'yuvs',
    /// YCbCr 4:2:2 as bytes of Y, Cb, Y and Cr, in the full range.
    kCVPixelFormatType_422YpCbCr8FullRange = 'yuvf',
    /// One component of 8 bits.
    kCVPixelFormatType_OneComponent8 = 'L008',
    /// Two components of 8 bits.
    kCVPixelFormatType_TwoComponent8 = '2C08',
    /// RGB with 10 bits each, little-endian, with room beyond black and white.
    kCVPixelFormatType_30RGBLEPackedWideGamut = 'w30r',
    /// 2 bits of alpha and RGB with 10 bits each, little-endian.
    kCVPixelFormatType_ARGB2101010LEPacked = 'l10r',
    /// ARGB with 10 bits each in 16, little-endian, with room beyond black and white.
    kCVPixelFormatType_40ARGBLEWideGamut = 'w40a',
    /// The same, the colors being multiplied by the alpha.
    kCVPixelFormatType_40ARGBLEWideGamutPremultiplied = 'w40m',
    /// One component of 10 bits in 16, little-endian.
    kCVPixelFormatType_OneComponent10 = 'L010',
    /// One component of 12 bits in 16, little-endian.
    kCVPixelFormatType_OneComponent12 = 'L012',
    /// One component of 16 bits, little-endian.
    kCVPixelFormatType_OneComponent16 = 'L016',
    /// Two components of 16 bits, little-endian.
    kCVPixelFormatType_TwoComponent16 = '2C16',
    /// One component, a 16-bit number with a fraction.
    kCVPixelFormatType_OneComponent16Half = 'L00h',
    /// One component, a 32-bit number with a fraction.
    kCVPixelFormatType_OneComponent32Float = 'L00f',
    /// Two components, 16-bit numbers with a fraction.
    kCVPixelFormatType_TwoComponent16Half = '2C0h',
    /// Two components, 32-bit numbers with a fraction.
    kCVPixelFormatType_TwoComponent32Float = '2C0f',
    /// RGBA as 16-bit numbers with a fraction.
    kCVPixelFormatType_64RGBAHalf = 'RGhA',
    /// RGBA as 32-bit numbers with a fraction.
    kCVPixelFormatType_128RGBAFloat = 'RGfA',
    /// 14 bits of a sensor in 16, rows of green and red before rows of blue and green.
    kCVPixelFormatType_14Bayer_GRBG = 'grb4',
    /// 14 bits of a sensor in 16, rows of red and green before rows of green and blue.
    kCVPixelFormatType_14Bayer_RGGB = 'rgg4',
    /// 14 bits of a sensor in 16, rows of blue and green before rows of green and red.
    kCVPixelFormatType_14Bayer_BGGR = 'bgg4',
    /// 14 bits of a sensor in 16, rows of green and blue before rows of red and green.
    kCVPixelFormatType_14Bayer_GBRG = 'gbr4',
    /// How far apart two views of a point are, as a 16-bit number with a fraction.
    kCVPixelFormatType_DisparityFloat16 = 'hdis',
    /// How far apart two views of a point are, as a 32-bit number with a fraction.
    kCVPixelFormatType_DisparityFloat32 = 'fdis',
    /// How many meters away a point is, as a 16-bit number with a fraction.
    kCVPixelFormatType_DepthFloat16 = 'hdep',
    /// How many meters away a point is, as a 32-bit number with a fraction.
    kCVPixelFormatType_DepthFloat32 = 'fdep',
    /// YCbCr 4:2:0 in two planes with 10 bits each in the top of 16, in the video range.
    kCVPixelFormatType_420YpCbCr10BiPlanarVideoRange = 'x420',
    /// YCbCr 4:2:2 in two planes with 10 bits each in the top of 16, in the video range.
    kCVPixelFormatType_422YpCbCr10BiPlanarVideoRange = 'x422',
    /// YCbCr 4:4:4 in two planes with 10 bits each in the top of 16, in the video range.
    kCVPixelFormatType_444YpCbCr10BiPlanarVideoRange = 'x444',
    /// YCbCr 4:2:0 in two planes with 10 bits each in the top of 16, in the full range.
    kCVPixelFormatType_420YpCbCr10BiPlanarFullRange = 'xf20',
    /// YCbCr 4:2:2 in two planes with 10 bits each in the top of 16, in the full range.
    kCVPixelFormatType_422YpCbCr10BiPlanarFullRange = 'xf22',
    /// YCbCr 4:4:4 in two planes with 10 bits each in the top of 16, in the full range.
    kCVPixelFormatType_444YpCbCr10BiPlanarFullRange = 'xf44',
    /// YCbCr 4:2:0 in two planes in the video range, and alpha in a third.
    kCVPixelFormatType_420YpCbCr8VideoRange_8A_TriPlanar = 'v0a8',
    /// 16 bits of a sensor, whose pattern is attached.
    kCVPixelFormatType_16VersatileBayer = 'bp16',
    /// 12 bits of a sensor, 8 pixels in 12 bytes, whose pattern is attached.
    kCVPixelFormatType_96VersatileBayerPacked12 = 'btp2',
    /// RGBA with 16 bits each, a smaller picture from ProRes RAW.
    kCVPixelFormatType_64RGBA_DownscaledProResRAW = 'bp64',
    /// YCbCr 4:2:2 in two planes with 16 bits each, in the video range.
    kCVPixelFormatType_422YpCbCr16BiPlanarVideoRange = 'sv22',
    /// YCbCr 4:4:4 in two planes with 16 bits each, in the video range.
    kCVPixelFormatType_444YpCbCr16BiPlanarVideoRange = 'sv44',
    /// YCbCr 4:4:4 in two planes with 16 bits each in the video range, and alpha in a third.
    kCVPixelFormatType_444YpCbCr16VideoRange_16A_TriPlanar = 's4as',
    /// RGB with 10 bits each in one plane, and 8 bits of alpha in another.
    kCVPixelFormatType_30RGBLE_8A_BiPlanar = 'b3a8'
};
#else

enum {
    /// 1 bit, black or white.
    kCVPixelFormatType_1Monochrome = 1,
    /// 2 bits, a number in a table of colors.
    kCVPixelFormatType_2Indexed = 2,
    /// 4 bits, a number in a table of colors.
    kCVPixelFormatType_4Indexed = 4,
    /// 8 bits, a number in a table of colors.
    kCVPixelFormatType_8Indexed = 8,
    /// 1 bit of gray, 0 being white.
    kCVPixelFormatType_1IndexedGray_WhiteIsZero = 33,
    /// 2 bits of gray, 0 being white.
    kCVPixelFormatType_2IndexedGray_WhiteIsZero = 34,
    /// 4 bits of gray, 0 being white.
    kCVPixelFormatType_4IndexedGray_WhiteIsZero = 36,
    /// 8 bits of gray, 0 being white.
    kCVPixelFormatType_8IndexedGray_WhiteIsZero = 40,
    /// RGB with 5 bits each, big-endian.
    kCVPixelFormatType_16BE555 = 16,
    /// RGB with 5 bits each, little-endian.
    kCVPixelFormatType_16LE555 = 'L555',
    /// RGB with 5 bits each and 1 of alpha, little-endian.
    kCVPixelFormatType_16LE5551 = '5551',
    /// RGB with 5, 6 and 5 bits, big-endian.
    kCVPixelFormatType_16BE565 = 'B565',
    /// RGB with 5, 6 and 5 bits, little-endian.
    kCVPixelFormatType_16LE565 = 'L565',
    /// Bytes of red, green and blue.
    kCVPixelFormatType_24RGB = 24,
    /// Bytes of blue, green and red.
    kCVPixelFormatType_24BGR = '24BG',
    /// Bytes of alpha, red, green and blue.
    kCVPixelFormatType_32ARGB = 32,
    /// Bytes of blue, green, red and alpha.
    kCVPixelFormatType_32BGRA = 'BGRA',
    /// Bytes of alpha, blue, green and red.
    kCVPixelFormatType_32ABGR = 'ABGR',
    /// Bytes of red, green, blue and alpha.
    kCVPixelFormatType_32RGBA = 'RGBA',
    /// ARGB with 16 bits each, big-endian.
    kCVPixelFormatType_64ARGB = 'b64a',
    /// RGBA with 16 bits each, little-endian.
    kCVPixelFormatType_64RGBALE = 'l64r',
    /// RGB with 16 bits each, big-endian.
    kCVPixelFormatType_48RGB = 'b48r',
    /// Alpha and gray with 16 bits each, big-endian.
    kCVPixelFormatType_32AlphaGray = 'b32a',
    /// 16 bits of gray, big-endian.
    kCVPixelFormatType_16Gray = 'b16g',
    /// RGB with 10 bits each, big-endian, the 2 unused bits being the lowest.
    kCVPixelFormatType_30RGB = 'R10k',
    /// RGB with 10 bits each in the video range, big-endian, the 2 unused bits being the highest.
    kCVPixelFormatType_30RGB_r210 = 'r210',
    /// YCbCr 4:2:2 as bytes of Cb, Y, Cr and Y.
    kCVPixelFormatType_422YpCbCr8 = '2vuy',
    /// Bytes of Cb, Y, Cr and alpha.
    kCVPixelFormatType_4444YpCbCrA8 = 'v408',
    /// Bytes of Cb, Y, Cr and alpha, for rendering: in the full range, black being 0.
    kCVPixelFormatType_4444YpCbCrA8R = 'r408',
    /// Bytes of alpha, Y, Cb and Cr.
    kCVPixelFormatType_4444AYpCbCr8 = 'y408',
    /// Alpha, Y, Cb and Cr with 16 bits each, little-endian.
    kCVPixelFormatType_4444AYpCbCr16 = 'y416',
    /// Alpha, Y, Cb and Cr as 32-bit numbers with a fraction.
    kCVPixelFormatType_4444AYpCbCrFloat = 'r4fl',
    /// Bytes of Cr, Y and Cb.
    kCVPixelFormatType_444YpCbCr8 = 'v308',
    /// YCbCr 4:2:2 with 10 to 16 bits each in 16, little-endian.
    kCVPixelFormatType_422YpCbCr16 = 'v216',
    /// YCbCr 4:2:2 with 10 bits each, 6 pixels in 16 bytes.
    kCVPixelFormatType_422YpCbCr10 = 'v210',
    /// YCbCr 4:4:4 with 10 bits each.
    kCVPixelFormatType_444YpCbCr10 = 'v410',
    /// YCbCr 4:2:0 in three planes of bytes, in the video range.
    kCVPixelFormatType_420YpCbCr8Planar = 'y420',
    /// YCbCr 4:2:0 in three planes of bytes, in the full range.
    kCVPixelFormatType_420YpCbCr8PlanarFullRange = 'f420',
    /// YCbCr 4:2:2 in one plane, and alpha in another.
    kCVPixelFormatType_422YpCbCr_4A_8BiPlanar = 'a2vy',
    /// YCbCr 4:2:0 with a plane of Y and one of CbCr, in the video range.
    kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange = '420v',
    /// YCbCr 4:2:0 with a plane of Y and one of CbCr, in the full range.
    kCVPixelFormatType_420YpCbCr8BiPlanarFullRange = '420f',
    /// YCbCr 4:2:2 with a plane of Y and one of CbCr, in the video range.
    kCVPixelFormatType_422YpCbCr8BiPlanarVideoRange = '422v',
    /// YCbCr 4:2:2 with a plane of Y and one of CbCr, in the full range.
    kCVPixelFormatType_422YpCbCr8BiPlanarFullRange = '422f',
    /// YCbCr 4:4:4 with a plane of Y and one of CbCr, in the video range.
    kCVPixelFormatType_444YpCbCr8BiPlanarVideoRange = '444v',
    /// YCbCr 4:4:4 with a plane of Y and one of CbCr, in the full range.
    kCVPixelFormatType_444YpCbCr8BiPlanarFullRange = '444f',
    /// YCbCr 4:2:2 as bytes of Y, Cb, Y and Cr, in the video range.
    kCVPixelFormatType_422YpCbCr8_yuvs = 'yuvs',
    /// YCbCr 4:2:2 as bytes of Y, Cb, Y and Cr, in the full range.
    kCVPixelFormatType_422YpCbCr8FullRange = 'yuvf',
    /// One component of 8 bits.
    kCVPixelFormatType_OneComponent8 = 'L008',
    /// Two components of 8 bits.
    kCVPixelFormatType_TwoComponent8 = '2C08',
    /// RGB with 10 bits each, little-endian, with room beyond black and white.
    kCVPixelFormatType_30RGBLEPackedWideGamut = 'w30r',
    /// 2 bits of alpha and RGB with 10 bits each, little-endian.
    kCVPixelFormatType_ARGB2101010LEPacked = 'l10r',
    /// ARGB with 10 bits each in 16, little-endian, with room beyond black and white.
    kCVPixelFormatType_40ARGBLEWideGamut = 'w40a',
    /// The same, the colors being multiplied by the alpha.
    kCVPixelFormatType_40ARGBLEWideGamutPremultiplied = 'w40m',
    /// One component of 10 bits in 16, little-endian.
    kCVPixelFormatType_OneComponent10 = 'L010',
    /// One component of 12 bits in 16, little-endian.
    kCVPixelFormatType_OneComponent12 = 'L012',
    /// One component of 16 bits, little-endian.
    kCVPixelFormatType_OneComponent16 = 'L016',
    /// Two components of 16 bits, little-endian.
    kCVPixelFormatType_TwoComponent16 = '2C16',
    /// One component, a 16-bit number with a fraction.
    kCVPixelFormatType_OneComponent16Half = 'L00h',
    /// One component, a 32-bit number with a fraction.
    kCVPixelFormatType_OneComponent32Float = 'L00f',
    /// Two components, 16-bit numbers with a fraction.
    kCVPixelFormatType_TwoComponent16Half = '2C0h',
    /// Two components, 32-bit numbers with a fraction.
    kCVPixelFormatType_TwoComponent32Float = '2C0f',
    /// RGBA as 16-bit numbers with a fraction.
    kCVPixelFormatType_64RGBAHalf = 'RGhA',
    /// RGBA as 32-bit numbers with a fraction.
    kCVPixelFormatType_128RGBAFloat = 'RGfA',
    /// 14 bits of a sensor in 16, rows of green and red before rows of blue and green.
    kCVPixelFormatType_14Bayer_GRBG = 'grb4',
    /// 14 bits of a sensor in 16, rows of red and green before rows of green and blue.
    kCVPixelFormatType_14Bayer_RGGB = 'rgg4',
    /// 14 bits of a sensor in 16, rows of blue and green before rows of green and red.
    kCVPixelFormatType_14Bayer_BGGR = 'bgg4',
    /// 14 bits of a sensor in 16, rows of green and blue before rows of red and green.
    kCVPixelFormatType_14Bayer_GBRG = 'gbr4',
    /// How far apart two views of a point are, as a 16-bit number with a fraction.
    kCVPixelFormatType_DisparityFloat16 = 'hdis',
    /// How far apart two views of a point are, as a 32-bit number with a fraction.
    kCVPixelFormatType_DisparityFloat32 = 'fdis',
    /// How many meters away a point is, as a 16-bit number with a fraction.
    kCVPixelFormatType_DepthFloat16 = 'hdep',
    /// How many meters away a point is, as a 32-bit number with a fraction.
    kCVPixelFormatType_DepthFloat32 = 'fdep',
    /// YCbCr 4:2:0 in two planes with 10 bits each in the top of 16, in the video range.
    kCVPixelFormatType_420YpCbCr10BiPlanarVideoRange = 'x420',
    /// YCbCr 4:2:2 in two planes with 10 bits each in the top of 16, in the video range.
    kCVPixelFormatType_422YpCbCr10BiPlanarVideoRange = 'x422',
    /// YCbCr 4:4:4 in two planes with 10 bits each in the top of 16, in the video range.
    kCVPixelFormatType_444YpCbCr10BiPlanarVideoRange = 'x444',
    /// YCbCr 4:2:0 in two planes with 10 bits each in the top of 16, in the full range.
    kCVPixelFormatType_420YpCbCr10BiPlanarFullRange = 'xf20',
    /// YCbCr 4:2:2 in two planes with 10 bits each in the top of 16, in the full range.
    kCVPixelFormatType_422YpCbCr10BiPlanarFullRange = 'xf22',
    /// YCbCr 4:4:4 in two planes with 10 bits each in the top of 16, in the full range.
    kCVPixelFormatType_444YpCbCr10BiPlanarFullRange = 'xf44',
    /// YCbCr 4:2:0 in two planes in the video range, and alpha in a third.
    kCVPixelFormatType_420YpCbCr8VideoRange_8A_TriPlanar = 'v0a8',
    /// 16 bits of a sensor, whose pattern is attached.
    kCVPixelFormatType_16VersatileBayer = 'bp16',
    /// 12 bits of a sensor, 8 pixels in 12 bytes, whose pattern is attached.
    kCVPixelFormatType_96VersatileBayerPacked12 = 'btp2',
    /// RGBA with 16 bits each, a smaller picture from ProRes RAW.
    kCVPixelFormatType_64RGBA_DownscaledProResRAW = 'bp64',
    /// YCbCr 4:2:2 in two planes with 16 bits each, in the video range.
    kCVPixelFormatType_422YpCbCr16BiPlanarVideoRange = 'sv22',
    /// YCbCr 4:4:4 in two planes with 16 bits each, in the video range.
    kCVPixelFormatType_444YpCbCr16BiPlanarVideoRange = 'sv44',
    /// YCbCr 4:4:4 in two planes with 16 bits each in the video range, and alpha in a third.
    kCVPixelFormatType_444YpCbCr16VideoRange_16A_TriPlanar = 's4as',
    /// RGB with 10 bits each in one plane, and 8 bits of alpha in another.
    kCVPixelFormatType_30RGBLE_8A_BiPlanar = 'b3a8'
};
#endif
#ifdef __OBJC__

enum : OSType {
    /// `kCVPixelFormatType_32BGRA`, compressed without loss.
    kCVPixelFormatType_Lossless_32BGRA = '&BGA',
    /// `kCVPixelFormatType_64RGBAHalf`, compressed without loss.
    kCVPixelFormatType_Lossless_64RGBAHalf = '&RhA',
    /// `kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange`, compressed without loss.
    kCVPixelFormatType_Lossless_420YpCbCr8BiPlanarVideoRange = '&8v0',
    /// `kCVPixelFormatType_420YpCbCr8BiPlanarFullRange`, compressed without loss.
    kCVPixelFormatType_Lossless_420YpCbCr8BiPlanarFullRange = '&8f0',
    /// YCbCr 4:2:0 with 10 bits each in the video range, compressed without loss.
    kCVPixelFormatType_Lossless_420YpCbCr10PackedBiPlanarVideoRange = '&xv0',
    /// YCbCr 4:2:2 with 10 bits each in the video range, compressed without loss.
    kCVPixelFormatType_Lossless_422YpCbCr10PackedBiPlanarVideoRange = '&xv2',
    /// YCbCr 4:2:0 with 10 bits each in the full range, compressed without loss.
    kCVPixelFormatType_Lossless_420YpCbCr10PackedBiPlanarFullRange = '&xf0',
    /// `kCVPixelFormatType_30RGBLE_8A_BiPlanar`, compressed without loss.
    kCVPixelFormatType_Lossless_30RGBLE_8A_BiPlanar = '&b38',
    /// `kCVPixelFormatType_30RGBLEPackedWideGamut`, compressed without loss.
    kCVPixelFormatType_Lossless_30RGBLEPackedWideGamut = '&w3r'
};
#else

enum {
    /// `kCVPixelFormatType_32BGRA`, compressed without loss.
    kCVPixelFormatType_Lossless_32BGRA = '&BGA',
    /// `kCVPixelFormatType_64RGBAHalf`, compressed without loss.
    kCVPixelFormatType_Lossless_64RGBAHalf = '&RhA',
    /// `kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange`, compressed without loss.
    kCVPixelFormatType_Lossless_420YpCbCr8BiPlanarVideoRange = '&8v0',
    /// `kCVPixelFormatType_420YpCbCr8BiPlanarFullRange`, compressed without loss.
    kCVPixelFormatType_Lossless_420YpCbCr8BiPlanarFullRange = '&8f0',
    /// YCbCr 4:2:0 with 10 bits each in the video range, compressed without loss.
    kCVPixelFormatType_Lossless_420YpCbCr10PackedBiPlanarVideoRange = '&xv0',
    /// YCbCr 4:2:2 with 10 bits each in the video range, compressed without loss.
    kCVPixelFormatType_Lossless_422YpCbCr10PackedBiPlanarVideoRange = '&xv2',
    /// YCbCr 4:2:0 with 10 bits each in the full range, compressed without loss.
    kCVPixelFormatType_Lossless_420YpCbCr10PackedBiPlanarFullRange = '&xf0',
    /// `kCVPixelFormatType_30RGBLE_8A_BiPlanar`, compressed without loss.
    kCVPixelFormatType_Lossless_30RGBLE_8A_BiPlanar = '&b38',
    /// `kCVPixelFormatType_30RGBLEPackedWideGamut`, compressed without loss.
    kCVPixelFormatType_Lossless_30RGBLEPackedWideGamut = '&w3r'
};
#endif
#ifdef __OBJC__

enum : OSType {
    /// `kCVPixelFormatType_32BGRA`, compressed with some loss.
    kCVPixelFormatType_Lossy_32BGRA = '-BGA',
    /// `kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange`, compressed with some loss.
    kCVPixelFormatType_Lossy_420YpCbCr8BiPlanarVideoRange = '-8v0',
    /// `kCVPixelFormatType_420YpCbCr8BiPlanarFullRange`, compressed with some loss.
    kCVPixelFormatType_Lossy_420YpCbCr8BiPlanarFullRange = '-8f0',
    /// YCbCr 4:2:0 with 10 bits each in the video range, compressed with some loss.
    kCVPixelFormatType_Lossy_420YpCbCr10PackedBiPlanarVideoRange = '-xv0',
    /// YCbCr 4:2:2 with 10 bits each in the video range, compressed with some loss.
    kCVPixelFormatType_Lossy_422YpCbCr10PackedBiPlanarVideoRange = '-xv2'
};
#else

enum {
    /// `kCVPixelFormatType_32BGRA`, compressed with some loss.
    kCVPixelFormatType_Lossy_32BGRA = '-BGA',
    /// `kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange`, compressed with some loss.
    kCVPixelFormatType_Lossy_420YpCbCr8BiPlanarVideoRange = '-8v0',
    /// `kCVPixelFormatType_420YpCbCr8BiPlanarFullRange`, compressed with some loss.
    kCVPixelFormatType_Lossy_420YpCbCr8BiPlanarFullRange = '-8f0',
    /// YCbCr 4:2:0 with 10 bits each in the video range, compressed with some loss.
    kCVPixelFormatType_Lossy_420YpCbCr10PackedBiPlanarVideoRange = '-xv0',
    /// YCbCr 4:2:2 with 10 bits each in the video range, compressed with some loss.
    kCVPixelFormatType_Lossy_422YpCbCr10PackedBiPlanarVideoRange = '-xv2'
};
#endif
#ifdef __OBJC__
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) CVPixelBufferLockFlags : CVOptionFlags;
/// What a lock is for.
typedef enum CVPixelBufferLockFlags CVPixelBufferLockFlags;

enum CVPixelBufferLockFlags : CVOptionFlags {
    /// The program only reads the pixels. The unlocking has to say the same.
    kCVPixelBufferLock_ReadOnly = 1
};
#else
typedef CVOptionFlags CVPixelBufferLockFlags;

enum {
    /// The program only reads the pixels. The unlocking has to say the same.
    kCVPixelBufferLock_ReadOnly = 1
};
#endif

/// Where a plane is: how far after this header, and how long its rows are. Both are big-endian.
struct CVPlanarComponentInfo {
    int32_t offset;
    uint32_t rowBytes;
};
typedef struct CVPlanarComponentInfo CVPlanarComponentInfo;

/// The header before the planes of a picture.
struct CVPlanarPixelBufferInfo {
    CVPlanarComponentInfo componentInfo[1];
};
typedef struct CVPlanarPixelBufferInfo CVPlanarPixelBufferInfo;

/// The header before planes of Y, Cb and Cr.
struct CVPlanarPixelBufferInfo_YCbCrPlanar {
    CVPlanarComponentInfo componentInfoY;
    CVPlanarComponentInfo componentInfoCb;
    CVPlanarComponentInfo componentInfoCr;
};
typedef struct CVPlanarPixelBufferInfo_YCbCrPlanar CVPlanarPixelBufferInfo_YCbCrPlanar;

/// The header before a plane of Y and one of CbCr.
struct CVPlanarPixelBufferInfo_YCbCrBiPlanar {
    CVPlanarComponentInfo componentInfoY;
    CVPlanarComponentInfo componentInfoCbCr;
};
typedef struct CVPlanarPixelBufferInfo_YCbCrBiPlanar CVPlanarPixelBufferInfo_YCbCrBiPlanar;
/// The format, a number, or an array of those that will do.
__attribute__((visibility("default"))) extern CFStringRef _Nonnull const kCVPixelBufferPixelFormatTypeKey API_AVAILABLE(macos(10.4), ios(4.0), tvos(9.0), watchos(4.0));
/// What the memory comes from, a `CFAllocator`.
__attribute__((visibility("default"))) extern CFStringRef _Nonnull const kCVPixelBufferMemoryAllocatorKey API_AVAILABLE(macos(10.4), ios(4.0), tvos(9.0), watchos(4.0));
/// The width in pixels.
__attribute__((visibility("default"))) extern CFStringRef _Nonnull const kCVPixelBufferWidthKey API_AVAILABLE(macos(10.4), ios(4.0), tvos(9.0), watchos(4.0));
/// The height in pixels.
__attribute__((visibility("default"))) extern CFStringRef _Nonnull const kCVPixelBufferHeightKey API_AVAILABLE(macos(10.4), ios(4.0), tvos(9.0), watchos(4.0));
/// How many more pixels there are at the left.
__attribute__((visibility("default"))) extern CFStringRef _Nonnull const kCVPixelBufferExtendedPixelsLeftKey API_AVAILABLE(macos(10.4), ios(4.0), tvos(9.0), watchos(4.0));
/// How many more rows there are at the top.
__attribute__((visibility("default"))) extern CFStringRef _Nonnull const kCVPixelBufferExtendedPixelsTopKey API_AVAILABLE(macos(10.4), ios(4.0), tvos(9.0), watchos(4.0));
/// How many more pixels there are at the right.
__attribute__((visibility("default"))) extern CFStringRef _Nonnull const kCVPixelBufferExtendedPixelsRightKey API_AVAILABLE(macos(10.4), ios(4.0), tvos(9.0), watchos(4.0));
/// How many more rows there are at the bottom.
__attribute__((visibility("default"))) extern CFStringRef _Nonnull const kCVPixelBufferExtendedPixelsBottomKey API_AVAILABLE(macos(10.4), ios(4.0), tvos(9.0), watchos(4.0));
/// What the length of a row is a multiple of, in bytes.
__attribute__((visibility("default"))) extern CFStringRef _Nonnull const kCVPixelBufferBytesPerRowAlignmentKey API_AVAILABLE(macos(10.4), ios(4.0), tvos(9.0), watchos(4.0));
/// Whether Core Graphics can draw into the buffer.
__attribute__((visibility("default"))) extern CFStringRef _Nonnull const kCVPixelBufferCGBitmapContextCompatibilityKey API_AVAILABLE(macos(10.4), ios(4.0), tvos(9.0), watchos(4.0));
/// Whether the buffer can be the pixels of a `CGImage`.
__attribute__((visibility("default"))) extern CFStringRef _Nonnull const kCVPixelBufferCGImageCompatibilityKey API_AVAILABLE(macos(10.4), ios(4.0), tvos(9.0), watchos(4.0));
/// Whether OpenGL can use the buffer.
__attribute__((visibility("default"))) extern CFStringRef _Nonnull const kCVPixelBufferOpenGLCompatibilityKey API_AVAILABLE(macos(10.4), ios(4.0), tvos(9.0), watchos(4.0));
/// What the address of a plane is a multiple of, in bytes.
__attribute__((visibility("default"))) extern CFStringRef _Nonnull const kCVPixelBufferPlaneAlignmentKey API_AVAILABLE(macos(10.6), ios(4.0), tvos(9.0), watchos(4.0));
/// Asks for an IOSurface, with the properties of this dictionary. An empty one will do.
__attribute__((visibility("default"))) extern CFStringRef _Nonnull const kCVPixelBufferIOSurfacePropertiesKey API_AVAILABLE(macos(10.6), ios(4.0), tvos(9.0), watchos(4.0));
/// Whether OpenGL ES can use the buffer.
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelBufferOpenGLESCompatibilityKey API_AVAILABLE(ios(6.0), tvos(9.0)) API_UNAVAILABLE(macos, macCatalyst, visionos, watchos);
/// Whether Metal can use the buffer.
__attribute__((visibility("default"))) extern CFStringRef _Nonnull const kCVPixelBufferMetalCompatibilityKey API_AVAILABLE(macos(10.11), ios(8.0), tvos(9.0), watchos(4.0));
/// Whether a cache of OpenGL textures can use the buffer.
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelBufferOpenGLTextureCacheCompatibilityKey API_AVAILABLE(macos(10.11)) API_UNAVAILABLE(ios, tvos, watchos);
/// Whether a cache of OpenGL ES textures can use the buffer.
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelBufferOpenGLESTextureCacheCompatibilityKey API_AVAILABLE(ios(9.0), tvos(9.0)) API_UNAVAILABLE(macos, macCatalyst, visionos, watchos);
/// The attachment with a sensor's pattern, one of the numbers below.
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelBufferVersatileBayerKey_BayerPattern API_AVAILABLE(ios(14.0), macos(11.0)) API_UNAVAILABLE(tvos, watchos);

enum {
    /// Rows of red and green before rows of green and blue.
    kCVVersatileBayer_BayerPattern_RGGB = 0,
    /// Rows of green and red before rows of blue and green.
    kCVVersatileBayer_BayerPattern_GRBG = 1,
    /// Rows of green and blue before rows of red and green.
    kCVVersatileBayer_BayerPattern_GBRG = 2,
    /// Rows of blue and green before rows of green and red.
    kCVVersatileBayer_BayerPattern_BGGR = 3
};
/// For ProRes RAW, where the sensor's elements are among the pixels.
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelBufferProResRAWKey_SenselSitingOffsets API_AVAILABLE(ios(14.0), macos(11.0)) API_UNAVAILABLE(tvos, watchos);
/// For ProRes RAW, the value of black.
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelBufferProResRAWKey_BlackLevel API_AVAILABLE(ios(14.0), macos(11.0)) API_UNAVAILABLE(tvos, watchos);
/// For ProRes RAW, the value of white.
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelBufferProResRAWKey_WhiteLevel API_AVAILABLE(ios(14.0), macos(11.0)) API_UNAVAILABLE(tvos, watchos);
/// For ProRes RAW, the temperature of the light, in kelvins.
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelBufferProResRAWKey_WhiteBalanceCCT API_AVAILABLE(ios(14.0), macos(11.0)) API_UNAVAILABLE(tvos, watchos);
/// For ProRes RAW, what red is multiplied by to balance white.
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelBufferProResRAWKey_WhiteBalanceRedFactor API_AVAILABLE(ios(14.0), macos(11.0)) API_UNAVAILABLE(tvos, watchos);
/// For ProRes RAW, what blue is multiplied by to balance white.
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelBufferProResRAWKey_WhiteBalanceBlueFactor API_AVAILABLE(ios(14.0), macos(11.0)) API_UNAVAILABLE(tvos, watchos);
/// For ProRes RAW, the matrix from the camera's colors to CIE XYZ.
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelBufferProResRAWKey_ColorMatrix API_AVAILABLE(ios(14.0), macos(11.0)) API_UNAVAILABLE(tvos, watchos);
/// For ProRes RAW, what all values are multiplied by.
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelBufferProResRAWKey_GainFactor API_AVAILABLE(ios(14.0), macos(11.0)) API_UNAVAILABLE(tvos, watchos);
/// For ProRes RAW, how much to leave out at each side.
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelBufferProResRAWKey_RecommendedCrop API_AVAILABLE(ios(14.0), macos(11.0)) API_UNAVAILABLE(tvos, watchos);
/// For ProRes RAW, more that the camera's maker says.
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelBufferProResRAWKey_MetadataExtension API_AVAILABLE(ios(15.0), macos(12.0)) API_UNAVAILABLE(tvos, watchos);
/// Whether the system may take back the memory of the surface when it is short of it.
__attribute__((visibility("default"))) extern CFStringRef _Nonnull const kCVPixelBufferIOSurfacePurgeableKey API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(26.0));
/// A picture in memory that the program can reach.
typedef CVImageBufferRef CVPixelBufferRef;
/// The Core Foundation type of pixel buffers.
__attribute__((visibility("default"))) extern CFTypeID CVPixelBufferGetTypeID(void) API_AVAILABLE(macos(10.4));
/// Keeps a buffer, and returns it. Nothing happens for NULL.
__attribute__((visibility("default"))) extern CVPixelBufferRef _Nullable CVPixelBufferRetain(CVPixelBufferRef _Nullable texture) API_AVAILABLE(macos(10.4));
/// Lets go of a buffer. Nothing happens for NULL.
__attribute__((visibility("default"))) extern void CVPixelBufferRelease(__attribute__((cf_consumed)) CVPixelBufferRef _Nullable texture) API_AVAILABLE(macos(10.4));
/// Joins several dictionaries of attributes into one that satisfies them all, or fails if they contradict each other.
__attribute__((visibility("default"))) extern CVReturn CVPixelBufferCreateResolvedAttributesDictionary(CFAllocatorRef _Nullable allocator, CFArrayRef _Nullable attributes, __attribute__((cf_returns_retained)) CFDictionaryRef _Nullable * _Nonnull resolvedDictionaryOut) API_AVAILABLE(macos(10.4));
/// Makes a buffer of a size and a format. The pixels have no particular value.
__attribute__((visibility("default"))) extern CVReturn CVPixelBufferCreate(CFAllocatorRef _Nullable allocator, size_t width, size_t height, OSType pixelFormatType, CFDictionaryRef _Nullable pixelBufferAttributes, __attribute__((cf_returns_retained)) CVPixelBufferRef _Nullable * _Nonnull pixelBufferOut) API_AVAILABLE(macos(10.4));
/// What is called when a buffer no longer needs the memory it was given.
typedef void (*CVPixelBufferReleaseBytesCallback)(void * _Nullable, const void * _Nullable);
/// Makes a buffer with pixels that are in memory already.
__attribute__((visibility("default"))) extern CVReturn CVPixelBufferCreateWithBytes(CFAllocatorRef _Nullable allocator, size_t width, size_t height, OSType pixelFormatType, void * _Nonnull baseAddress, size_t bytesPerRow, CVPixelBufferReleaseBytesCallback _Nullable releaseCallback, void * _Nullable releaseRefCon, CFDictionaryRef _Nullable pixelBufferAttributes, __attribute__((cf_returns_retained)) CVPixelBufferRef _Nullable * _Nonnull pixelBufferOut) API_AVAILABLE(macos(10.4));
/// What is called when a buffer no longer needs the planes it was given.
typedef void (*CVPixelBufferReleasePlanarBytesCallback)(void * _Nullable, const void * _Nullable, size_t, size_t, const void * _Nullable * _Nullable);
/// Makes a buffer with planes that are in memory already.
__attribute__((visibility("default"))) extern CVReturn CVPixelBufferCreateWithPlanarBytes(CFAllocatorRef _Nullable allocator, size_t width, size_t height, OSType pixelFormatType, void * _Nullable dataPtr, size_t dataSize, size_t numberOfPlanes, void * _Nullable planeBaseAddress[_Nonnull], size_t planeWidth[_Nonnull], size_t planeHeight[_Nonnull], size_t planeBytesPerRow[_Nonnull], CVPixelBufferReleasePlanarBytesCallback _Nullable releaseCallback, void * _Nullable releaseRefCon, CFDictionaryRef _Nullable pixelBufferAttributes, __attribute__((cf_returns_retained)) CVPixelBufferRef _Nullable * _Nonnull pixelBufferOut) API_AVAILABLE(macos(10.4));
/// Makes the pixels reachable. The address is only known until the unlocking.
__attribute__((visibility("default"))) extern CVReturn CVPixelBufferLockBaseAddress(CVPixelBufferRef _Nonnull pixelBuffer, CVPixelBufferLockFlags lockFlags) API_AVAILABLE(macos(10.4));
/// Ends what a lock began, with the same options.
__attribute__((visibility("default"))) extern CVReturn CVPixelBufferUnlockBaseAddress(CVPixelBufferRef _Nonnull pixelBuffer, CVPixelBufferLockFlags unlockFlags) API_AVAILABLE(macos(10.4));
/// The width in pixels.
__attribute__((visibility("default"))) extern size_t CVPixelBufferGetWidth(CVPixelBufferRef _Nonnull pixelBuffer) API_AVAILABLE(macos(10.4));
/// The height in pixels.
__attribute__((visibility("default"))) extern size_t CVPixelBufferGetHeight(CVPixelBufferRef _Nonnull pixelBuffer) API_AVAILABLE(macos(10.4));
/// The code of the format.
__attribute__((visibility("default"))) extern OSType CVPixelBufferGetPixelFormatType(CVPixelBufferRef _Nonnull pixelBuffer) API_AVAILABLE(macos(10.4));
/// Where the pixels are, or the header of the planes; NULL for a buffer that isn't locked.
__attribute__((visibility("default"))) extern void * _Nullable CVPixelBufferGetBaseAddress(CVPixelBufferRef _Nonnull pixelBuffer) API_AVAILABLE(macos(10.4));
/// How many bytes there are from a row to the next.
__attribute__((visibility("default"))) extern size_t CVPixelBufferGetBytesPerRow(CVPixelBufferRef _Nonnull pixelBuffer) API_AVAILABLE(macos(10.4));
/// How many bytes the pixels take, with what is around them.
__attribute__((visibility("default"))) extern size_t CVPixelBufferGetDataSize(CVPixelBufferRef _Nonnull pixelBuffer) API_AVAILABLE(macos(10.4));
/// Whether the pixels are in planes.
__attribute__((visibility("default"))) extern Boolean CVPixelBufferIsPlanar(CVPixelBufferRef _Nonnull pixelBuffer) API_AVAILABLE(macos(10.4));
/// How many planes there are, 0 for pixels that aren't in planes.
__attribute__((visibility("default"))) extern size_t CVPixelBufferGetPlaneCount(CVPixelBufferRef _Nonnull pixelBuffer) API_AVAILABLE(macos(10.4));
/// The width of a plane, in its own pixels.
__attribute__((visibility("default"))) extern size_t CVPixelBufferGetWidthOfPlane(CVPixelBufferRef _Nonnull pixelBuffer, size_t planeIndex) API_AVAILABLE(macos(10.4));
/// The height of a plane, in its own rows.
__attribute__((visibility("default"))) extern size_t CVPixelBufferGetHeightOfPlane(CVPixelBufferRef _Nonnull pixelBuffer, size_t planeIndex) API_AVAILABLE(macos(10.4));
/// Where a plane is, or NULL for a buffer that isn't locked.
__attribute__((visibility("default"))) extern void * _Nullable CVPixelBufferGetBaseAddressOfPlane(CVPixelBufferRef _Nonnull pixelBuffer, size_t planeIndex) API_AVAILABLE(macos(10.4));
/// How many bytes there are from a row of a plane to the next.
__attribute__((visibility("default"))) extern size_t CVPixelBufferGetBytesPerRowOfPlane(CVPixelBufferRef _Nonnull pixelBuffer, size_t planeIndex) API_AVAILABLE(macos(10.4));
/// How many more pixels there are at each side.
__attribute__((visibility("default"))) extern void CVPixelBufferGetExtendedPixels(CVPixelBufferRef _Nonnull pixelBuffer, size_t * _Nullable extraColumnsOnLeft, size_t * _Nullable extraColumnsOnRight, size_t * _Nullable extraRowsOnTop, size_t * _Nullable extraRowsOnBottom) API_AVAILABLE(macos(10.4));
/// Repeats the outermost pixels in those around the picture.
__attribute__((visibility("default"))) extern CVReturn CVPixelBufferFillExtendedPixels(CVPixelBufferRef _Nonnull pixelBuffer) API_AVAILABLE(macos(10.4));
/// The attributes the buffer was made with, and the description of its format. The caller owns them.
__attribute__((visibility("default"))) extern CFDictionaryRef _Nonnull CVPixelBufferCopyCreationAttributes(CVPixelBufferRef _Nonnull pixelBuffer) __attribute__((cf_returns_retained)) API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0));
/// Whether a buffer would do where these attributes are asked for.
__attribute__((visibility("default"))) extern Boolean CVPixelBufferIsCompatibleWithAttributes(CVPixelBufferRef _Nonnull pixelBuffer, CFDictionaryRef _Nullable attributes) API_AVAILABLE(macos(10.4), ios(4.0), tvos(4.0), watchos(1.0), visionos(1.0));

#ifdef __cplusplus
}
#endif

#include <CoreVideo/CVPixelBufferIOSurface.h>
