// Tests of Core Video through its public interface. They hold for the system's framework too, unless they say otherwise: compiled without
// this one, the program tests that. The numbers are those of macOS 27.0.
#import <CoreVideo/CoreVideo.h>
#import <Foundation/Foundation.h>
#import <IOSurface/IOSurfaceRef.h>
#import <Metal/Metal.h>
#import <stdatomic.h>
#if TARGET_OS_OSX
#import <OpenGL/OpenGL.h>
#import <OpenGL/gl.h>
#import <OpenGL/glext.h>
#endif
__asm__(".linker_option \"-framework\", \"CoreGraphics\"\n.linker_option \"-framework\", \"IOSurface\"\n.linker_option \"-framework\", \"Metal\"");
#if TARGET_OS_OSX
__asm__(".linker_option \"-framework\", \"OpenGL\"");
#endif
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
#pragma clang diagnostic ignored "-Wnonnull"

static int checks, failures;
#define CHECK(condition) \
    do { \
        checks++; \
        if (!(condition)) failures++, fprintf(stderr, "FAIL line %d: %s\n", __LINE__, #condition); \
    } while (0)

static CVPixelBufferRef Make(size_t width, size_t height, OSType code, NSDictionary *attributes) {
    CVPixelBufferRef buffer = NULL;
    CVPixelBufferCreate(NULL, width, height, code, (__bridge CFDictionaryRef)attributes, &buffer);
    return buffer;
}

static CVReturn Try(size_t width, size_t height, OSType code, NSDictionary *attributes) {
    CVPixelBufferRef buffer = NULL;
    CVReturn result = CVPixelBufferCreate(NULL, width, height, code, (__bridge CFDictionaryRef)attributes, &buffer);
    CVPixelBufferRelease(buffer);
    return result;
}

static NSDictionary *Attached(CVBufferRef buffer, CVAttachmentMode mode) { return CFBridgingRelease(CVBufferCopyAttachments(buffer, mode)); }
static BOOL IsType(CFTypeRef object, NSString *name) { return [CFBridgingRelease(CFCopyTypeIDDescription(CFGetTypeID(object))) isEqual:name]; }
static NSDictionary *const NoAttributes = nil;
#define SURFACE @{(id)kCVPixelBufferIOSurfacePropertiesKey : @{}}

static void testTypes(void) {
    CVPixelBufferRef buffer = Make(4, 4, kCVPixelFormatType_32BGRA, NoAttributes);
    CHECK(CFGetTypeID(buffer) == CVPixelBufferGetTypeID() && IsType(buffer, @"CVPixelBuffer"));
    CHECK(CFGetRetainCount(buffer) == 1 && CVPixelBufferRetain(buffer) == buffer && CFGetRetainCount(buffer) == 2);
    CVPixelBufferRelease(buffer);
    CVPixelBufferRelease(buffer);
    CVPixelBufferRelease(NULL);
    CHECK(CVPixelBufferRetain(NULL) == NULL);
}

static void testSizes(void) {
    CVPixelBufferRef buffer = Make(100, 50, kCVPixelFormatType_32BGRA, NoAttributes);
    CHECK(CVPixelBufferGetWidth(buffer) == 100 && CVPixelBufferGetHeight(buffer) == 50);
    CHECK(CVPixelBufferGetPixelFormatType(buffer) == kCVPixelFormatType_32BGRA);
    CHECK(CVPixelBufferGetBytesPerRow(buffer) == 448 && CVPixelBufferGetDataSize(buffer) == 22400);
    CHECK(!CVPixelBufferIsPlanar(buffer) && CVPixelBufferGetPlaneCount(buffer) == 0 && !CVPixelBufferGetIOSurface(buffer));
    CHECK(CVPixelBufferGetWidthOfPlane(buffer, 0) == 100 && CVPixelBufferGetWidthOfPlane(buffer, 1) == 0);
    CVPixelBufferRelease(buffer);

    buffer = Make(100, 50, kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange, NoAttributes);
    CHECK(CVPixelBufferIsPlanar(buffer) && CVPixelBufferGetPlaneCount(buffer) == 2);
    CHECK(CVPixelBufferGetBytesPerRow(buffer) == 228 && CVPixelBufferGetDataSize(buffer) == 11400);
    CHECK(CVPixelBufferGetWidthOfPlane(buffer, 1) == 50 && CVPixelBufferGetHeightOfPlane(buffer, 1) == 25);
    CHECK(CVPixelBufferGetBytesPerRowOfPlane(buffer, 1) == 128 && CVPixelBufferGetHeightOfPlane(buffer, 2) == 0);
    CVPixelBufferLockBaseAddress(buffer, 0);
    uint8_t *base = CVPixelBufferGetBaseAddress(buffer);
    CHECK((uint8_t *)CVPixelBufferGetBaseAddressOfPlane(buffer, 0) == base + 512);
    CHECK((uint8_t *)CVPixelBufferGetBaseAddressOfPlane(buffer, 1) == base + 7680);
    CVPlanarPixelBufferInfo_YCbCrBiPlanar *header = (void *)base;
    CHECK(CFSwapInt32BigToHost(header->componentInfoCbCr.offset) == 7680 && CFSwapInt32BigToHost(header->componentInfoCbCr.rowBytes) == 128);
    CVPixelBufferUnlockBaseAddress(buffer, 0);
    CVPixelBufferRelease(buffer);
}

static void testCreationErrors(void) {
    CVPixelBufferRef buffer = (CVPixelBufferRef)1;
    CHECK(CVPixelBufferCreate(NULL, 0, 4, kCVPixelFormatType_32BGRA, NULL, &buffer) == kCVReturnInvalidArgument && buffer == (CVPixelBufferRef)1);
    CHECK(CVPixelBufferCreate(NULL, 4, 4, 'zzzz', NULL, &buffer) == kCVReturnInvalidPixelFormat && !buffer);
    CHECK(CVPixelBufferCreate(NULL, 4, 4, kCVPixelFormatType_32BGRA, NULL, NULL) == kCVReturnInvalidArgument);
    CHECK(Try(4, 4, kCVPixelFormatType_32BGRA, @{(id)kCVPixelBufferBytesPerRowAlignmentKey: @-1}) == kCVReturnAllocationFailed);
    CHECK(Try(4, 4, kCVPixelFormatType_32BGRA, @{(id)kCVPixelBufferBytesPerRowAlignmentKey: @0}) == kCVReturnSuccess);
    CHECK(Try(4, 3, 'bgg4', nil) == kCVReturnAllocationFailed && Try(4, 4, 'bgg4', nil) == kCVReturnSuccess);
}

static void testLocks(void) {
    for (NSDictionary *attributes in @[@{}, SURFACE]) {
        CVPixelBufferRef buffer = Make(4, 4, kCVPixelFormatType_32BGRA, attributes);
        CHECK(!CVPixelBufferGetBaseAddress(buffer) && CVPixelBufferUnlockBaseAddress(buffer, 0) == kCVReturnError);
        CHECK(CVPixelBufferLockBaseAddress(buffer, 0) == kCVReturnSuccess);
        CHECK(CVPixelBufferLockBaseAddress(buffer, kCVPixelBufferLock_ReadOnly) == kCVReturnSuccess);
        CHECK(CVPixelBufferGetBaseAddress(buffer) != NULL && !CVPixelBufferGetBaseAddressOfPlane(buffer, 0) == NO);
        CHECK(CVPixelBufferUnlockBaseAddress(buffer, kCVPixelBufferLock_ReadOnly) == kCVReturnSuccess && CVPixelBufferGetBaseAddress(buffer));
        CHECK(CVPixelBufferUnlockBaseAddress(buffer, 0) == kCVReturnSuccess && !CVPixelBufferGetBaseAddress(buffer));
        CVPixelBufferRelease(buffer);
    }
    CHECK(CVPixelBufferLockBaseAddress(NULL, 0) == kCVReturnInvalidArgument && CVPixelBufferGetWidth(NULL) == 0);
}

static void testSurfaces(void) {
    CVPixelBufferRef buffer = Make(16, 8, kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange, SURFACE);
    IOSurfaceRef surface = CVPixelBufferGetIOSurface(buffer);
    CHECK(surface && IOSurfaceGetPlaneCount(surface) == 2 && IOSurfaceGetPixelFormat(surface) == CVPixelBufferGetPixelFormatType(buffer));
    CHECK(IOSurfaceGetAllocSize(surface) == CVPixelBufferGetDataSize(buffer) + 64);
    CHECK(IOSurfaceGetBytesPerRowOfPlane(surface, 1) == CVPixelBufferGetBytesPerRowOfPlane(buffer, 1));
    CVPixelBufferLockBaseAddress(buffer, 0);
    CHECK(IOSurfaceGetBaseAddressOfPlane(surface, 1) == CVPixelBufferGetBaseAddressOfPlane(buffer, 1));
    CVPixelBufferUnlockBaseAddress(buffer, 0);
    CVPixelBufferRelease(buffer);

    surface = IOSurfaceCreate((__bridge CFDictionaryRef)@{
        (id)kIOSurfaceWidth: @16, (id)kIOSurfaceHeight: @8, (id)kIOSurfaceBytesPerElement: @4, (id)kIOSurfacePixelFormat: @(kCVPixelFormatType_32BGRA),
    });
    @autoreleasepool {
        CHECK(CVPixelBufferCreateWithIOSurface(NULL, surface, NULL, &buffer) == kCVReturnSuccess);
        CHECK(CVPixelBufferGetIOSurface(buffer) == surface && CVPixelBufferGetWidth(buffer) == 16 && IOSurfaceIsInUse(surface));
        CHECK(CVPixelBufferGetDataSize(buffer) == IOSurfaceGetAllocSize(surface));
        CVPixelBufferRelease(buffer);
    }
    CHECK(!IOSurfaceIsInUse(surface));
    CFRelease(surface);
    surface = IOSurfaceCreate((__bridge CFDictionaryRef)@{(id)kIOSurfaceWidth: @4, (id)kIOSurfaceHeight: @4, (id)kIOSurfaceBytesPerElement: @4});
    CHECK(CVPixelBufferCreateWithIOSurface(NULL, surface, NULL, &buffer) == kCVReturnInvalidPixelFormat);
    CFRelease(surface);
    CHECK(CVPixelBufferCreateWithIOSurface(NULL, NULL, NULL, &buffer) == kCVReturnInvalidArgument);
}

static int released;
static void Release(void *context, const void *base) { released += context == &released && base != NULL; }
static void ReleasePlanes(void *context, const void *data, size_t size, size_t count, const void *planes[]) {
    released += context == &released && data && size == 2000 && count == 2 && planes[1] == (const char *)data + 1024;
}

static void testBytes(void) {
    static char bytes[4096];
    CVPixelBufferRef buffer = NULL;
    released = 0;
    CHECK(CVPixelBufferCreateWithBytes(NULL, 10, 8, kCVPixelFormatType_32BGRA, bytes, 60, Release, &released, NULL, &buffer) == kCVReturnSuccess);
    CHECK(CVPixelBufferGetBytesPerRow(buffer) == 60 && CVPixelBufferGetDataSize(buffer) == 480);
    CVPixelBufferLockBaseAddress(buffer, 0);
    CHECK(CVPixelBufferGetBaseAddress(buffer) == bytes);
    CVPixelBufferUnlockBaseAddress(buffer, 0);
    CHECK(released == 0);
    CVPixelBufferRelease(buffer);
    CHECK(released == 1);
    CHECK(CVPixelBufferCreateWithBytes(NULL, 10, 8, kCVPixelFormatType_32BGRA, NULL, 60, NULL, NULL, NULL, &buffer) == kCVReturnInvalidArgument);
    CHECK(CVPixelBufferCreateWithBytes(NULL, 10, 8, 'zzzz', bytes, 60, NULL, NULL, NULL, &buffer) == kCVReturnInvalidPixelFormat);

    void *planes[] = {bytes, bytes + 1024};
    size_t widths[] = {10, 5}, heights[] = {8, 4}, rows[] = {64, 32};
    OSType code = kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange;
    CHECK(CVPixelBufferCreateWithPlanarBytes(NULL, 10, 8, code, bytes, 2000, 2, planes, widths, heights, rows, ReleasePlanes, &released, NULL, &buffer)
          == kCVReturnSuccess);
    CHECK(CVPixelBufferGetPlaneCount(buffer) == 2 && CVPixelBufferGetBytesPerRowOfPlane(buffer, 1) == 32 && CVPixelBufferGetBytesPerRow(buffer) == 250);
    CVPixelBufferRelease(buffer);
    CHECK(released == 2);
    CHECK(CVPixelBufferCreateWithPlanarBytes(NULL, 10, 8, code, bytes, 2000, 0, planes, widths, heights, rows, NULL, NULL, NULL, &buffer)
          == kCVReturnInvalidArgument);
}

static void testEdges(void) {
    CVPixelBufferRef buffer = Make(3, 2, kCVPixelFormatType_OneComponent8, @{
        (id)kCVPixelBufferExtendedPixelsLeftKey: @2, (id)kCVPixelBufferExtendedPixelsRightKey: @1,
        (id)kCVPixelBufferExtendedPixelsTopKey: @1, (id)kCVPixelBufferExtendedPixelsBottomKey: @2,
    });
    size_t left, right, top, bottom;
    CVPixelBufferGetExtendedPixels(buffer, &left, &right, &top, &bottom);
    CHECK(left == 2 && right == 1 && top == 1 && bottom == 2);
    CVPixelBufferLockBaseAddress(buffer, 0);
    uint8_t *base = CVPixelBufferGetBaseAddress(buffer);
    ptrdiff_t row = (ptrdiff_t)CVPixelBufferGetBytesPerRow(buffer);
    memcpy(base, "abc", 3);
    memcpy(base + row, "def", 3);
    CHECK(CVPixelBufferFillExtendedPixels(buffer) == kCVReturnSuccess);
    CHECK(!memcmp(base - row - 2, "aaabcc", 6) && !memcmp(base - 2, "aaabcc", 6) && !memcmp(base + 3 * row - 2, "dddeff", 6));
    CVPixelBufferUnlockBaseAddress(buffer, 0);
    CVPixelBufferRelease(buffer);
}

static void testAttachments(void) {
    CVPixelBufferRef buffer = Make(8, 6, kCVPixelFormatType_32BGRA, NoAttributes), other = Make(8, 6, kCVPixelFormatType_32BGRA, NoAttributes);
    CVAttachmentMode mode = 99;
    CHECK(!CVBufferCopyAttachment(buffer, CFSTR("a"), &mode) && mode == 99);
    CHECK([Attached(buffer, 0) isEqual:@{}] && !CVBufferCopyAttachments(buffer, 7));
    CVBufferSetAttachment(buffer, CFSTR("a"), CFSTR("1"), kCVAttachmentMode_ShouldNotPropagate);
    CVBufferSetAttachment(buffer, CFSTR("b"), CFSTR("2"), kCVAttachmentMode_ShouldPropagate);
    CHECK([(__bridge id)CVBufferGetAttachment(buffer, CFSTR("b"), &mode) isEqual:@"2"] && mode == kCVAttachmentMode_ShouldPropagate);
    CHECK(CVBufferHasAttachment(buffer, CFSTR("a")) && !CVBufferHasAttachment(buffer, CFSTR("z")));
    // The dictionary is the buffer's own.
    NSDictionary *live = (__bridge NSDictionary *)CVBufferGetAttachments(buffer, kCVAttachmentMode_ShouldPropagate);
    CVBufferSetAttachment(buffer, CFSTR("a"), CFSTR("9"), kCVAttachmentMode_ShouldPropagate);
    CHECK([live isEqual:(@{@"a": @"9", @"b": @"2"})] && [Attached(buffer, 0) isEqual:@{}]);
    CVBufferSetAttachment(buffer, CFSTR("c"), CFSTR("3"), 7);
    CHECK(!CVBufferHasAttachment(buffer, CFSTR("c")));

    CVBufferSetAttachment(other, CFSTR("b"), CFSTR("old"), kCVAttachmentMode_ShouldNotPropagate);
    CVBufferPropagateAttachments(buffer, other);
    CHECK([Attached(other, 0) isEqual:@{}] && [Attached(other, 1) isEqual:(@{@"a": @"9", @"b": @"2"})]);
    CVBufferSetAttachments(other, (__bridge CFDictionaryRef)@{@"x": @1, @"b": @2}, kCVAttachmentMode_ShouldNotPropagate);
    CHECK([Attached(other, 0) isEqual:(@{@"x": @1, @"b": @2})] && [Attached(other, 1) isEqual:@{@"a": @"9"}]);
    CVBufferRemoveAttachment(other, CFSTR("x"));
    CHECK([Attached(other, 0) isEqual:@{@"b": @2}]);
    CVBufferRemoveAllAttachments(other);
    CHECK([Attached(other, 0) isEqual:@{}] && [Attached(other, 1) isEqual:@{}]);
    CVPixelBufferRelease(buffer);
    CVPixelBufferRelease(other);

    buffer = Make(8, 6, kCVPixelFormatType_32BGRA, @{(id)kCVBufferPropagatedAttachmentsKey: @{@"p": @1}, @"other": @2});
    NSDictionary *attributes = CFBridgingRelease(CVPixelBufferCopyCreationAttributes(buffer));
    CHECK([Attached(buffer, 1) isEqual:@{}] && [attributes[@"other"] isEqual:@2] && attributes[@"PixelFormatDescription"]);
    CVPixelBufferRelease(buffer);
}

static void Attach(CVBufferRef buffer, CFStringRef key, NSDictionary *value) {
    CVBufferSetAttachment(buffer, key, (__bridge CFTypeRef)value, kCVAttachmentMode_ShouldPropagate);
}

static void testGeometry(void) {
    CVPixelBufferRef buffer = Make(720, 480, kCVPixelFormatType_32BGRA, NoAttributes);
    CHECK(CGSizeEqualToSize(CVImageBufferGetEncodedSize(buffer), CGSizeMake(720, 480)) && CVImageBufferIsFlipped(buffer));
    CHECK(CGRectEqualToRect(CVImageBufferGetCleanRect(buffer), CGRectMake(0, 0, 720, 480)) && !CVImageBufferGetColorSpace(buffer));
    NSString *width = (id)kCVImageBufferCleanApertureWidthKey, *height = (id)kCVImageBufferCleanApertureHeightKey;
    Attach(buffer, kCVImageBufferCleanApertureKey, @{width: @704, height: @470});
    CHECK(CGRectEqualToRect(CVImageBufferGetCleanRect(buffer), CGRectMake(0, 0, 720, 480)));
    Attach(buffer, kCVImageBufferCleanApertureKey, @{
        width: @704, height: @470, (id)kCVImageBufferCleanApertureHorizontalOffsetKey: @2, (id)kCVImageBufferCleanApertureVerticalOffsetKey: @3,
    });
    CHECK(CGRectEqualToRect(CVImageBufferGetCleanRect(buffer), CGRectMake(10, 2, 704, 470)));
    CHECK(CGSizeEqualToSize(CVImageBufferGetDisplaySize(buffer), CGSizeMake(704, 470)));
    Attach(buffer, kCVImageBufferDisplayDimensionsKey, @{(id)kCVImageBufferDisplayWidthKey: @1000, (id)kCVImageBufferDisplayHeightKey: @500});
    CHECK(CGSizeEqualToSize(CVImageBufferGetDisplaySize(buffer), CGSizeMake(1000, 500)));
    Attach(buffer, kCVImageBufferDisplayDimensionsKey, @{(id)kCVImageBufferDisplayWidthKey: @1000});
    CHECK(CGSizeEqualToSize(CVImageBufferGetDisplaySize(buffer), CGSizeZero));
    CVPixelBufferRelease(buffer);
}

static CGColorSpaceRef Space(CFStringRef primaries, CFStringRef function) CF_RETURNS_RETAINED {
    return CVImageBufferCreateColorSpaceFromAttachments((__bridge CFDictionaryRef)@{
        (id)kCVImageBufferColorPrimariesKey: (__bridge id)primaries, (id)kCVImageBufferTransferFunctionKey: (__bridge id)function,
    });
}

/// How light the middle gray of a space is.
static CGFloat Light(CGColorSpaceRef space) {
    CGColorSpaceRef linear = CGColorSpaceCreateWithName(kCGColorSpaceExtendedLinearSRGB);
    CGFloat middle[] = {0.5, 0.5, 0.5, 1};
    CGColorRef gray = CGColorCreate(space, middle), matched = CGColorCreateCopyByMatchingToColorSpace(linear, kCGRenderingIntentRelativeColorimetric, gray, NULL);
    CGFloat light = matched ? CGColorGetComponents(matched)[1] : -1;
    CGColorRelease(gray);
    CGColorRelease(matched);
    CGColorSpaceRelease(linear);
    return light;
}

static BOOL HasName(CGColorSpaceRef space, CFStringRef name) {
    NSString *own = CFBridgingRelease(CGColorSpaceCopyName(space));
    return [own isEqual:(__bridge id)name];
}

static void testColorSpaces(void) {
    CHECK(!CVImageBufferCreateColorSpaceFromAttachments((__bridge CFDictionaryRef)@{}));
    CHECK(!CVImageBufferCreateColorSpaceFromAttachments((__bridge CFDictionaryRef)@{(id)kCVImageBufferColorPrimariesKey: @"ITU_R_709_2"}));
    CGColorSpaceRef space = Space(kCVImageBufferColorPrimaries_ITU_R_709_2, kCVImageBufferTransferFunction_ITU_R_709_2);
    CHECK(HasName(space, CFSTR("kCGColorSpaceCoreMedia709")));
    CGColorSpaceRelease(space);
    space = Space(kCVImageBufferColorPrimaries_ITU_R_2020, kCVImageBufferTransferFunction_ITU_R_2100_HLG);
    CHECK(HasName(space, kCGColorSpaceITUR_2100_HLG));
    CGColorSpaceRelease(space);
    struct {
        CFStringRef primaries, function;
        CGFloat light;
    } made[] = {
        {kCVImageBufferColorPrimaries_SMPTE_C, kCVImageBufferTransferFunction_ITU_R_709_2, 0.2569},
        {kCVImageBufferColorPrimaries_SMPTE_C, kCVImageBufferTransferFunction_SMPTE_240M_1995, 0.2569},
        {kCVImageBufferColorPrimaries_ITU_R_709_2, kCVImageBufferTransferFunction_sRGB, 0.2140},
        {kCVImageBufferColorPrimaries_ITU_R_709_2, kCVImageBufferTransferFunction_UseGamma, 0.2872},
        {kCVImageBufferColorPrimaries_ITU_R_709_2, kCVImageBufferTransferFunction_SMPTE_ST_2084_PQ, 0.2872},
        {kCVImageBufferColorPrimaries_ITU_R_709_2, kCVImageBufferTransferFunction_Linear, 0.5},
        {CFSTR("foo"), kCVImageBufferTransferFunction_SMPTE_ST_428_1, 0.1648},
    };
    for (size_t index = 0; index < sizeof made / sizeof made[0]; index++) {
        space = Space(made[index].primaries, made[index].function);
        CHECK(space && fabs(Light(space) - made[index].light) < 0.001);
        CGColorSpaceRelease(space);
    }
}

static void testCodePoints(void) {
    CHECK(CVColorPrimariesGetIntegerCodePointForString(kCVImageBufferColorPrimaries_P3_D65) == 12);
    CHECK(CVTransferFunctionGetIntegerCodePointForString(kCVImageBufferTransferFunction_ITU_R_2100_HLG) == 18);
    CHECK(CVYCbCrMatrixGetIntegerCodePointForString(kCVImageBufferYCbCrMatrix_ITU_R_601_4) == 6);
    CHECK(CVColorPrimariesGetIntegerCodePointForString(CFSTR("foo")) == 2 && CVYCbCrMatrixGetIntegerCodePointForString(NULL) == 2);
    CHECK([(__bridge id)CVColorPrimariesGetStringForIntegerCodePoint(9) isEqual:@"ITU_R_2020"] && !CVColorPrimariesGetStringForIntegerCodePoint(2));
    CHECK([(__bridge id)CVTransferFunctionGetStringForIntegerCodePoint(4) isEqual:@"TransferFunction#4"]);
    CHECK(CVTransferFunctionGetIntegerCodePointForString(CFSTR("TransferFunction#4")) == 4);
    CHECK([(__bridge id)CVYCbCrMatrixGetStringForIntegerCodePoint(9) isEqual:@"ITU_R_2020"]);
}

static void testFormats(void) {
    NSArray *codes = CFBridgingRelease(CVPixelFormatDescriptionArrayCreateWithAllPixelFormatTypes(NULL));
    CHECK([codes containsObject:@(kCVPixelFormatType_32BGRA)] && [codes containsObject:@(kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange)]);
    NSDictionary *details = CFBridgingRelease(CVPixelFormatDescriptionCreateWithPixelFormatType(NULL, kCVPixelFormatType_32BGRA));
    CHECK([details[(id)kCVPixelFormatBitsPerBlock] isEqual:@32] && [details[(id)kCVPixelFormatCGBitmapInfo] isEqual:@8196]);
    details = CFBridgingRelease(CVPixelFormatDescriptionCreateWithPixelFormatType(NULL, kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange));
    CHECK([details[(id)kCVPixelFormatPlanes][1][(id)kCVPixelFormatVerticalSubsampling] isEqual:@2]);
    CHECK(!CVPixelFormatDescriptionCreateWithPixelFormatType(NULL, 'zzzz') && !CVIsCompressedPixelFormatAvailable('zzzz'));
    NSString *name = CFBridgingRelease(CVPixelFormatTypeCopyFourCharCodeString(kCVPixelFormatType_32BGRA));
    CHECK([name isEqual:@"BGRA"] && [CFBridgingRelease(CVPixelFormatTypeCopyFourCharCodeString(32)) isEqual:@"32"]);

    NSDictionary *own = @{(id)kCVPixelFormatBitsPerBlock: @24, (id)kCVPixelFormatName: @"mine"};
    CVPixelFormatDescriptionRegisterDescriptionWithPixelFormatType((__bridge CFDictionaryRef)own, 'myf1');
    CHECK([CFBridgingRelease(CVPixelFormatDescriptionCreateWithPixelFormatType(NULL, 'myf1')) isEqual:own]);
    CVPixelBufferRef buffer = Make(5, 5, 'myf1', NoAttributes);
    CHECK(CVPixelBufferGetBytesPerRow(buffer) == 192 && CVPixelBufferGetDataSize(buffer) == 960);
    CVPixelBufferRelease(buffer);
}

static NSDictionary *Resolve(NSArray *attributes, CVReturn *result) {
    CFDictionaryRef resolved = NULL;
    *result = CVPixelBufferCreateResolvedAttributesDictionary(NULL, (__bridge CFArrayRef)attributes, &resolved);
    return CFBridgingRelease(resolved);
}

static void testWishes(void) {
    CVReturn result;
    NSString *width = (id)kCVPixelBufferWidthKey, *format = (id)kCVPixelBufferPixelFormatTypeKey, *row = (id)kCVPixelBufferBytesPerRowAlignmentKey;
    NSNumber *bgra = @(kCVPixelFormatType_32BGRA), *planar = @(kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange);
    NSDictionary *both = Resolve(@[@{width: @10, row: @64, format: @[planar, bgra]}, @{row: @48, format: bgra}], &result);
    CHECK(result == kCVReturnSuccess && [both isEqual:(@{width: @10, row: @192, format: @[bgra]})]);
    CHECK(!Resolve(@[@{width: @1}, @{width: @2}], &result) && result == kCVReturnError);
    CHECK(!Resolve(@[@{width: @"x"}], &result) && result == kCVReturnInvalidArgument);

    CVPixelBufferRef buffer = Make(100, 50, kCVPixelFormatType_32BGRA, NoAttributes);
    BOOL (^allows)(NSDictionary *) = ^BOOL(NSDictionary *wishes) { return CVPixelBufferIsCompatibleWithAttributes(buffer, (__bridge CFDictionaryRef)wishes); };
    CHECK(allows(@{}) && allows(@{width: @100, format: @[planar, bgra], row: @64}) && !allows(@{width: @99}) && !allows(@{row: @256}));
    CHECK(!allows(@{(id)kCVPixelBufferMetalCompatibilityKey: @YES}) && !allows(@{(id)kCVPixelBufferExtendedPixelsLeftKey: @1}));
    CVPixelBufferRelease(buffer);
}

static void testPools(void) {
    NSDictionary *size = @{(id)kCVPixelBufferWidthKey: @8, (id)kCVPixelBufferHeightKey: @8};
    CVPixelBufferPoolRef pool = NULL;
    CHECK(CVPixelBufferPoolCreate(NULL, NULL, (__bridge CFDictionaryRef)size, &pool) == kCVReturnInvalidPixelBufferAttributes);
    NSMutableDictionary *attributes = [size mutableCopy];
    attributes[(id)kCVPixelBufferPixelFormatTypeKey] = @(kCVPixelFormatType_32BGRA);
    attributes[(id)kCVBufferPropagatedAttachmentsKey] = @{@"p": @1};
    CHECK(CVPixelBufferPoolCreate(NULL, NULL, (__bridge CFDictionaryRef)attributes, &pool) == kCVReturnSuccess);
    CHECK(CFGetTypeID(pool) == CVPixelBufferPoolGetTypeID() && IsType(pool, @"CVPixelBufferPool") && !CVPixelBufferPoolGetAttributes(pool));
    CHECK([(__bridge id)CVPixelBufferPoolGetPixelBufferAttributes(pool) isEqual:attributes]);

    CVPixelBufferRef first = NULL, second = NULL;
    CHECK(CVPixelBufferPoolCreatePixelBuffer(NULL, pool, &first) == kCVReturnSuccess && [Attached(first, 1) isEqual:@{@"p": @1}]);
    CVBufferSetAttachment(first, CFSTR("q"), CFSTR("r"), kCVAttachmentMode_ShouldPropagate);
    CVPixelBufferLockBaseAddress(first, 0);
    char *base = CVPixelBufferGetBaseAddress(first);
    *base = 77;
    CVPixelBufferUnlockBaseAddress(first, 0);
    NSDictionary *limit = @{(id)kCVPixelBufferPoolAllocationThresholdKey: @1};
    CHECK(CVPixelBufferPoolCreatePixelBufferWithAuxAttributes(NULL, pool, (__bridge CFDictionaryRef)limit, &second)
          == kCVReturnWouldExceedAllocationThreshold && !second);
    CVPixelBufferRelease(first);
    // The memory is used again, but nothing that was attached.
    CHECK(CVPixelBufferPoolCreatePixelBufferWithAuxAttributes(NULL, pool, (__bridge CFDictionaryRef)limit, &second) == kCVReturnSuccess);
    CVPixelBufferLockBaseAddress(second, 0);
    CHECK(CVPixelBufferGetBaseAddress(second) == base && *base == 77 && [Attached(second, 1) isEqual:@{@"p": @1}]);
    CVPixelBufferUnlockBaseAddress(second, 0);
    CVPixelBufferPoolFlush(pool, kCVPixelBufferPoolFlushExcessBuffers);
    // A buffer outlives its pool.
    CVPixelBufferPoolRelease(pool);
    CHECK(CVPixelBufferGetWidth(second) == 8);
    CVPixelBufferRelease(second);
}

static void testHostTime(void) {
    uint64_t start = CVGetCurrentHostTime();
    usleep(10000);
    double passed = (CVGetCurrentHostTime() - start) / CVGetHostClockFrequency();
    CHECK(passed >= 0.01 && passed < 1 && CVGetHostClockMinimumTimeDelta() == 1);
}

static void testMetalTextures(void) {
    id<MTLDevice> device = MTLCreateSystemDefaultDevice();
    if (!device) return;
    CVMetalTextureCacheRef cache = NULL;
    CHECK(CVMetalTextureCacheCreate(NULL, NULL, device, NULL, &cache) == kCVReturnSuccess && IsType(cache, @"CVMetalTextureCache"));
    CVPixelBufferRef buffer = Make(16, 8, kCVPixelFormatType_32BGRA, @{(id)kCVPixelBufferMetalCompatibilityKey: @YES});
    CVPixelBufferRef plain = Make(16, 8, kCVPixelFormatType_32BGRA, NoAttributes);
    CVPixelBufferLockBaseAddress(buffer, 0);
    memcpy(CVPixelBufferGetBaseAddress(buffer), "\1\2\3\4", 4);
    CVPixelBufferUnlockBaseAddress(buffer, 0);
    CVMetalTextureRef texture = NULL;
    CVReturn (^make)(CVImageBufferRef, MTLPixelFormat, size_t) = ^(CVImageBufferRef image, MTLPixelFormat format, size_t plane) {
        CVMetalTextureRef made = NULL;
        CVReturn result = CVMetalTextureCacheCreateTextureFromImage(NULL, cache, image, NULL, format, 16, 8, plane, &made);
        CVBufferRelease(made);
        return result;
    };
    CHECK(CVMetalTextureCacheCreateTextureFromImage(NULL, cache, buffer, NULL, MTLPixelFormatBGRA8Unorm, 16, 8, 0, &texture) == kCVReturnSuccess);
    CHECK(CFGetTypeID(texture) == CVMetalTextureGetTypeID() && CVMetalTextureIsFlipped(texture) && !CVBufferGetAttachments(texture, 1));
    id<MTLTexture> metal = CVMetalTextureGetTexture(texture);
    uint8_t pixel[4] = {0};
    [metal getBytes:pixel bytesPerRow:64 fromRegion:MTLRegionMake2D(0, 0, 1, 1) mipmapLevel:0];
    CHECK(metal.width == 16 && metal.iosurface == CVPixelBufferGetIOSurface(buffer) && !memcmp(pixel, "\1\2\3\4", 4));
    float corners[8];
    CVMetalTextureGetCleanTexCoords(texture, corners, corners + 2, corners + 4, corners + 6);
    CHECK(!memcmp(corners, ((float[]){0, 1, 1, 1, 1, 0, 0, 0}), sizeof corners));
    CVBufferRelease(texture);
    CHECK(make(plain, MTLPixelFormatBGRA8Unorm, 0) == kCVReturnError && make(buffer, MTLPixelFormatRGBA32Float, 0) == kCVReturnPixelBufferNotMetalCompatible);
    CHECK(make(buffer, MTLPixelFormatBGRA8Unorm, 1) == kCVReturnInvalidArgument);
    CVMetalTextureCacheFlush(cache, 0);
    CFRelease(cache);

    if (@available(macOS 15.0, iOS 18.0, macCatalyst 18.0, *)) {
        CVMetalBufferCacheRef buffers = NULL;
        CVMetalBufferRef made = NULL;
        CHECK(CVMetalBufferCacheCreate(NULL, NULL, device, &buffers) == kCVReturnSuccess);
        CHECK(CVMetalBufferCacheCreateBufferFromImage(NULL, buffers, buffer, &made) == kCVReturnSuccess && IsType(made, @"CVMetalBuffer"));
        // The processor may have no address for the buffer, so a copy of it is looked at.
        id<MTLBuffer> copy = [device newBufferWithLength:64 options:MTLResourceStorageModeShared];
        id<MTLCommandBuffer> commands = [[device newCommandQueue] commandBuffer];
        id<MTLBlitCommandEncoder> encoder = [commands blitCommandEncoder];
        [encoder copyFromBuffer:CVMetalBufferGetBuffer(made) sourceOffset:0 toBuffer:copy destinationOffset:0 size:64];
        [encoder endEncoding];
        [commands commit];
        [commands waitUntilCompleted];
        CHECK(CVMetalBufferGetBuffer(made).length >= CVPixelBufferGetDataSize(buffer) && !memcmp(copy.contents, "\1\2\3\4", 4));
        CVBufferRelease(made);
        CHECK(CVMetalBufferCacheCreateBufferFromImage(NULL, buffers, plain, &made) == kCVReturnPixelBufferNotMetalCompatible);
        CFRelease(buffers);
    }
    CVPixelBufferRelease(buffer);
    CVPixelBufferRelease(plain);
}

#if TARGET_OS_OSX
static void testOpenGLBuffers(void) {
    CGLPixelFormatObj format = NULL;
    CGLContextObj context = NULL;
    GLint count = 0;
    CGLPixelFormatAttribute attributes[] = {kCGLPFAColorSize, 24, 0};
    if (CGLChoosePixelFormat(attributes, &format, &count) || !format || CGLCreateContext(format, NULL, &context)) return;
    CVOpenGLTextureCacheRef cache = NULL;
    CHECK(CVOpenGLTextureCacheCreate(NULL, NULL, context, format, NULL, &cache) == kCVReturnSuccess);
    for (NSDictionary *wishes in @[@{}, SURFACE]) {
        CVPixelBufferRef buffer = Make(16, 1, kCVPixelFormatType_32BGRA, wishes);
        CVPixelBufferLockBaseAddress(buffer, 0);
        memcpy(CVPixelBufferGetBaseAddress(buffer), "\1\2\3\4", 4);
        CVPixelBufferUnlockBaseAddress(buffer, 0);
        CVOpenGLTextureRef texture = NULL;
        CHECK(CVOpenGLTextureCacheCreateTextureFromImage(NULL, cache, buffer, NULL, &texture) == kCVReturnSuccess);
        CHECK(CVOpenGLTextureGetTarget(texture) == GL_TEXTURE_RECTANGLE_ARB && CVOpenGLTextureIsFlipped(texture) && !CGLGetCurrentContext());
        float corners[8];
        CVOpenGLTextureGetCleanTexCoords(texture, corners, corners + 2, corners + 4, corners + 6);
        CHECK(!memcmp(corners, ((float[]){0, 1, 16, 1, 16, 0, 0, 0}), sizeof corners));
        CGLSetCurrentContext(context);
        uint8_t pixels[64] = {0};
        glBindTexture(GL_TEXTURE_RECTANGLE_ARB, CVOpenGLTextureGetName(texture));
        glGetTexImage(GL_TEXTURE_RECTANGLE_ARB, 0, GL_RGBA, GL_UNSIGNED_BYTE, pixels);
        CHECK(!memcmp(pixels, "\3\2\1\4", 4));
        CGLSetCurrentContext(NULL);
        CVOpenGLTextureRelease(texture);
        CVPixelBufferRelease(buffer);
    }
    CVPixelBufferRef planar = Make(16, 8, kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange, NoAttributes);
    CVOpenGLTextureRef none = NULL;
    CHECK(CVOpenGLTextureCacheCreateTextureFromImage(NULL, cache, planar, NULL, &none) == kCVReturnPixelBufferNotOpenGLCompatible && !none);
    CVPixelBufferRelease(planar);
    CVOpenGLTextureCacheRelease(cache);
    CGLReleaseContext(context);
    CGLReleasePixelFormat(format);

    NSDictionary *size = @{(id)kCVOpenGLBufferWidth: @16, (id)kCVOpenGLBufferHeight: @8};
    CVOpenGLBufferRef buffer = NULL;
    CVOpenGLBufferPoolRef pool = NULL;
    CHECK(CVOpenGLBufferCreate(NULL, 16, 8, NULL, &buffer) == kCVReturnError);
    CHECK(CVOpenGLBufferPoolCreate(NULL, NULL, (__bridge CFDictionaryRef)size, &pool) == kCVReturnSuccess);
    CHECK([(__bridge id)CVOpenGLBufferPoolGetOpenGLBufferAttributes(pool) isEqual:size]);
    CHECK(CVOpenGLBufferPoolCreateOpenGLBuffer(NULL, pool, &buffer) == kCVReturnError);
    CVOpenGLBufferPoolRelease(pool);
}

static _Atomic int calls, wrong;
static _Atomic BOOL isStopping;
static CVReturn Show(CVDisplayLinkRef link, const CVTimeStamp *now, const CVTimeStamp *output, CVOptionFlags in, CVOptionFlags *out, void *context) {
    calls++;
    uint64_t needed = kCVTimeStampVideoHostTimeValid | kCVTimeStampVideoRefreshPeriodValid | kCVTimeStampRateScalarValid;
    wrong += context != &calls || NSThread.isMainThread || (now->flags & needed) != needed || output->hostTime <= now->hostTime
        || output->videoTimeScale != (int32_t)CVGetHostClockFrequency() || (!CVDisplayLinkIsRunning(link) && !isStopping);
    return kCVReturnSuccess;
}

static void testDisplayLinks(void) {
    CVDisplayLinkRef link = NULL;
    // A machine without a display has no link.
    if (CVDisplayLinkCreateWithActiveCGDisplays(&link) != kCVReturnSuccess) return;
    CHECK(CFGetTypeID(link) == CVDisplayLinkGetTypeID() && IsType(link, @"CVDisplayLink") && !CVDisplayLinkIsRunning(link));
    CVTime period = CVDisplayLinkGetNominalOutputVideoRefreshPeriod(link);
    double seconds = (double)period.timeValue / period.timeScale;
    CHECK(seconds > 0.003 && seconds < 0.1 && CVDisplayLinkGetActualOutputVideoRefreshPeriod(link) == 0);
    CVTimeStamp time = {0};
    CHECK(CVDisplayLinkGetCurrentTime(link, &time) == kCVReturnDisplayLinkNotRunning);
    CHECK(CVDisplayLinkStart(link) == kCVReturnDisplayLinkCallbacksNotSet && CVDisplayLinkStop(link) == kCVReturnDisplayLinkNotRunning);
    CHECK(CVDisplayLinkSetOutputCallback(link, Show, &calls) == kCVReturnSuccess);
    // A busy machine sleeps for longer than it is asked to.
    uint64_t started = CVGetCurrentHostTime();
    CHECK(CVDisplayLinkStart(link) == kCVReturnSuccess);
    CHECK(CVDisplayLinkStart(link) == kCVReturnDisplayLinkAlreadyRunning);
    usleep(400000);
    CHECK(CVDisplayLinkGetCurrentTime(link, &time) == kCVReturnSuccess);
    CVTimeStamp video = {.flags = kCVTimeStampVideoTimeValid};
    CHECK(CVDisplayLinkTranslateTime(link, &time, &video) == kCVReturnSuccess && video.videoTimeScale == time.videoTimeScale && !video.hostTime);
    isStopping = YES;
    CHECK(CVDisplayLinkStop(link) == kCVReturnSuccess);
    int stopped = calls;
    double elapsed = (CVGetCurrentHostTime() - started) / CVGetHostClockFrequency();
    CHECK(stopped > 0.4 / seconds / 3);
    CHECK(stopped < elapsed / seconds * 2 + 5);
    CHECK(!wrong);
    usleep(100000);
    CHECK(calls == stopped);
    __block _Atomic int handled = 0;
    CHECK(CVDisplayLinkSetOutputHandler(link, ^CVReturn(CVDisplayLinkRef l, const CVTimeStamp *n, const CVTimeStamp *o, CVOptionFlags i, CVOptionFlags *f) {
        handled++;
        return kCVReturnSuccess;
    }) == kCVReturnSuccess);
    CVDisplayLinkStart(link);
    usleep(200000);
    CVDisplayLinkStop(link);
    CHECK(handled > 0 && calls == stopped);
    CVDisplayLinkRelease(link);

    CHECK(CVDisplayLinkCreateWithCGDisplay(0x7fffffff, &link) == kCVReturnInvalidDisplay);
    CHECK(CVDisplayLinkCreateWithCGDisplays(NULL, 0, &link) == kCVReturnInvalidArgument);
    CHECK(CVDisplayLinkCreateWithOpenGLDisplayMask(0, &link) == kCVReturnInvalidArgument && CVDisplayLinkStart(NULL) == kCVReturnInvalidArgument);
}
#endif

int main(void) {
    @autoreleasepool {
        testTypes();
        testSizes();
        testCreationErrors();
        testLocks();
        testSurfaces();
        testBytes();
        testEdges();
        testAttachments();
        testGeometry();
        testColorSpaces();
        testCodePoints();
        testFormats();
        testWishes();
        testPools();
        testHostTime();
        testMetalTextures();
#if TARGET_OS_OSX
        testOpenGLBuffers();
        testDisplayLinks();
#endif
    }
    printf("%d checks, %d failures\n", checks, failures);
    return failures != 0;
}
