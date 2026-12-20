#include <CoreGraphics/CoreGraphics.h>
#include <assert.h>
#include <dlfcn.h>
#include <stdio.h>
#include <string.h>

#define LOAD(name) __typeof__(&name) local_##name = dlsym(handle, #name); assert(local_##name)

static int released;
static void releaseData(void *info, void *data) {
    assert(info == data);
    released++;
}

int main(int argc, char **argv) {
    assert(argc == 2);
    void *handle = dlopen(argv[1], RTLD_LOCAL | RTLD_NOW);
    if (!handle) { puts(dlerror()); return 1; }
    LOAD(CGColorSpaceCreateDeviceRGB);
    LOAD(CGColorSpaceRelease);
    LOAD(CGColorSpaceGetNumberOfComponents);
    LOAD(CGBitmapContextCreateWithData);
    LOAD(CGBitmapContextGetData);
    LOAD(CGBitmapContextGetWidth);
    LOAD(CGBitmapContextGetHeight);
    LOAD(CGBitmapContextGetBitsPerComponent);
    LOAD(CGBitmapContextGetBitsPerPixel);
    LOAD(CGBitmapContextGetBytesPerRow);
    LOAD(CGContextSetRGBFillColor);
    LOAD(CGContextFillRect);
    LOAD(CGContextSaveGState);
    LOAD(CGContextRestoreGState);
    LOAD(CGContextTranslateCTM);
    LOAD(CGContextGetCTM);
    LOAD(CGContextRelease);
    LOAD(CGBitmapContextCreateImage);
    LOAD(CGImageGetWidth);
    LOAD(CGImageGetHeight);
    LOAD(CGImageRelease);
    LOAD(CGContextDrawImage);

    CGColorSpaceRef color = local_CGColorSpaceCreateDeviceRGB();
    assert(color && local_CGColorSpaceGetNumberOfComponents(color) == 3);
    unsigned char pixels[48] = {0};
    memset(pixels + 8, 0x7c, 8);
    CGContextRef c = local_CGBitmapContextCreateWithData(pixels, 2, 3, 8, 16, color,
                       (CGBitmapInfo)kCGImageAlphaPremultipliedFirst | kCGBitmapByteOrder32Little, releaseData, pixels);
    assert(c);
    local_CGColorSpaceRelease(color);
    assert(local_CGBitmapContextGetData(c) == pixels);
    assert(local_CGBitmapContextGetWidth(c) == 2 && local_CGBitmapContextGetHeight(c) == 3);
    assert(local_CGBitmapContextGetBitsPerComponent(c) == 8 && local_CGBitmapContextGetBitsPerPixel(c) == 32);
    assert(local_CGBitmapContextGetBytesPerRow(c) == 16);
    local_CGContextSetRGBFillColor(c, 1, 0, 0, 1);
    local_CGContextFillRect(c, CGRectMake(0, 0, 1, 1));
    assert(memcmp(pixels + 32, (unsigned char[]){0, 0, 255, 255}, 4) == 0);
    assert(memcmp(pixels, (unsigned char[]){0, 0, 0, 0}, 4) == 0);
    pixels[0] = 255; pixels[3] = 255;
    local_CGContextSaveGState(c);
    local_CGContextTranslateCTM(c, 1, 0);
    assert(local_CGContextGetCTM(c).tx == 1);
    local_CGContextSetRGBFillColor(c, 0, 1, 0, 1);
    local_CGContextFillRect(c, CGRectMake(0, 0, 1, 1));
    local_CGContextRestoreGState(c);
    assert(local_CGContextGetCTM(c).tx == 0);
    assert(memcmp(pixels + 36, (unsigned char[]){0, 255, 0, 255}, 4) == 0);
    assert(memcmp(pixels, (unsigned char[]){255, 0, 0, 255}, 4) == 0);
    CGImageRef image = local_CGBitmapContextCreateImage(c);
    assert(image && local_CGImageGetWidth(image) == 2 && local_CGImageGetHeight(image) == 3);
    memset(pixels + 32, 0, 8);
    local_CGContextDrawImage(c, CGRectMake(0, 0, 2, 3), image);
    assert(memcmp(pixels + 32, (unsigned char[]){0, 0, 255, 255}, 4) == 0);
    assert(memcmp(pixels + 36, (unsigned char[]){0, 255, 0, 255}, 4) == 0);
    local_CGImageRelease(image);
    for (int i = 8; i < 16; ++i) assert(pixels[i] == 0x7c);
    local_CGContextRelease(c);
    assert(released == 1);
    puts("CoreGraphics bitmap ABI passed");
}
