#include <CoreGraphics/CoreGraphics.h>
#include <CoreFoundation/CoreFoundation.h>
#include <assert.h>
#include <math.h>
#include <stdio.h>
#include <string.h>

static void releaseBytes(void *info, const void *bytes, size_t count) {
    (*(int *)info)++;
}

static void checkBytes(CGImageRef image, const unsigned char *expected, size_t count) {
    CFDataRef copied = CGDataProviderCopyData(CGImageGetDataProvider(image));
    assert(copied && CFDataGetLength(copied) == count);
    assert(memcmp(CFDataGetBytePtr(copied), expected, count) == 0);
    CFRelease(copied);
}

int main(void) {
    unsigned char bytes[32];
    for (int index = 0; index < sizeof(bytes); index++) bytes[index] = index;
    int released = 0;
    CGDataProviderRef provider = CGDataProviderCreateWithData(&released, bytes, sizeof(bytes), releaseBytes);
    CGColorSpaceRef rgb = CGColorSpaceCreateDeviceRGB();
    const CGFloat decode[] = {0,1,0,1,0,1};
    CGImageRef image = CGImageCreate(3, 2, 8, 32, 16, rgb, kCGImageAlphaPremultipliedLast, provider,
                                     decode, true, kCGRenderingIntentRelativeColorimetric);
    assert(image && CFGetTypeID(image) == CGImageGetTypeID());
    assert(CGImageGetWidth(image) == 3 && CGImageGetHeight(image) == 2);
    assert(CGImageGetBitsPerComponent(image) == 8 && CGImageGetBitsPerPixel(image) == 32);
    assert(CGImageGetBytesPerRow(image) == 16 && CGImageGetBitmapInfo(image) == kCGImageAlphaPremultipliedLast);
    assert(CGImageGetDataProvider(image) == provider);
    assert(CGImageGetColorSpace(image) == rgb);
    assert(CGImageGetShouldInterpolate(image) && !CGImageIsMask(image));
    assert(CGImageGetRenderingIntent(image) == kCGRenderingIntentRelativeColorimetric);
    assert(CGImageGetByteOrderInfo(image) == kCGImageByteOrderDefault);
    assert(CGImageGetPixelFormatInfo(image) == kCGImagePixelFormatPacked);
    assert(CGImageGetDecode(image) && CGImageGetDecode(image) == CGImageGetDecode(image));
    assert(memcmp(CGImageGetDecode(image), decode, sizeof(decode)) == 0);
    checkBytes(image, bytes, sizeof(bytes));

    CGImageRef copy = CGImageCreateCopy(image);
    assert(copy && copy != image && CGImageGetDataProvider(copy) == provider);
    CGImageRelease(copy);
    CGImageRef crop = CGImageCreateWithImageInRect(image, CGRectMake(1.1, 0, 0.2, 2));
    assert(crop && CGImageGetWidth(crop) == 1 && CGImageGetHeight(crop) == 2);
    assert(CGImageGetBytesPerRow(crop) == 16);
    checkBytes(crop, bytes + 4, 20);
    CGImageRelease(crop);
    assert(CGImageCreateWithImageInRect(image, CGRectMake(10, 0, 1, 1)) == NULL);

    CGImageRef mask = CGImageMaskCreate(2, 2, 8, 8, 2, provider, NULL, false);
    assert(mask && CGImageIsMask(mask) && !CGImageGetColorSpace(mask));
    assert(CGImageGetAlphaInfo(mask) == 0 && CGImageGetBitmapInfo(mask) == 0);
    CGImageRelease(mask);

    CGColorSpaceRef extended = CGColorSpaceCreateWithName(kCGColorSpaceExtendedSRGB);
    CGImageRef hdr = CGImageCreateWithContentHeadroom(2, 3, 2, 8, 32, 16, extended, 1, provider, NULL, false, 0);
    assert(hdr && CGImageGetContentHeadroom(hdr) == 2 && CGImageShouldToneMap(hdr));
    assert(!CGImageContainsImageSpecificToneMappingMetadata(hdr));
    assert(CGImageGetContentHeadroom(image) == 1 && !CGImageShouldToneMap(image));
    assert(fabsf(kCGDefaultHDRImageContentHeadroom - 1000.0f/203.0f) < 1e-5f);
    assert(CGImageCreateCopyWithContentHeadroom(2, image) == NULL);
    if (__builtin_available(macOS 26.0, iOS 26.0, *)) {
        CGImageRef level = CGImageCreateCopyWithContentAverageLightLevel(image, 0.4);
        assert(level && fabsf(CGImageGetContentAverageLightLevel(level) - 81.0f/203.0f) < 1e-5f);
        CGImageRelease(level);
    }
    CGImageRelease(hdr);
    CGColorSpaceRelease(extended);

    CGContextRef context = CGBitmapContextCreate(bytes, 3, 2, 8, 16, rgb, 1);
    CGImageRef snapshot = CGBitmapContextCreateImage(context);
    assert(snapshot && CGImageGetBytesPerRow(snapshot) == 16);
    checkBytes(snapshot, bytes, sizeof(bytes));
    unsigned char original = bytes[0];
    bytes[0] = 255;
    assert(CFDataGetBytePtr(CGDataProviderCopyData(CGImageGetDataProvider(snapshot)))[0] == original);
    CGImageRelease(snapshot);
    CGContextRelease(context);
    bytes[0] = original;

    CGDataProviderRelease(provider);
    assert(released == 0);
    CGImageRelease(image);
    assert(released == 1);
    CGColorSpaceRelease(rgb);

    puts("CGImage ABI checks passed");
    return 0;
}
