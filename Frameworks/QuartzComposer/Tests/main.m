// Checks the functions that no header declares. Compiled with -DSYSTEM it runs against Apple's framework, on macOS 27.0.
#import <CoreGraphics/CoreGraphics.h>
#import <CoreVideo/CoreVideo.h>
#import <Foundation/Foundation.h>

__asm__(".linker_option \"-framework\", \"CoreGraphics\"");
__asm__(".linker_option \"-framework\", \"CoreVideo\"");

typedef struct { uint8_t bytes[16]; } QCMD5;
extern QCMD5 QCMD5WithString(NSString *string);
extern CGColorSpaceRef QCGetIndexedColorSpace(int index);
extern void GFSetLogMessageCallback(void (*callback)(void));
extern void QCProFXRegisterAllocationCallbacks(void *(*allocate)(size_t), void (*deallocate)(void *));

static int checks, failures;
#define CHECK(condition) do { checks++; if (!(condition)) { failures++; printf("FAIL %s:%d %s\n", __FILE__, __LINE__, #condition); } } while (0)

static BOOL gives(NSString *string, const char *digits) {
    QCMD5 digest = QCMD5WithString(string);
    char text[33];
    for (int index = 0; index < 16; index++) snprintf(text + index * 2, 3, "%02x", digest.bytes[index]);
    return strcmp(text, digits) == 0;
}

static void test_digests(void) {
    CHECK(gives(nil, "00000000000000000000000000000000"));
    CHECK(gives(@"", "00000000000000000000000000000000"));
    CHECK(gives(@"abc", "61006200630000000000000000000000"));
    CHECK(gives(@"é€😀", "e900ac203dd800de0000000000000000"));
    CHECK(gives(@"abcdefgh", "61006200630064006500660067006800"));
    CHECK(gives(@"abcdefghi", "ee9b83728020239908f76e28de6cfcfe"));
    CHECK(gives([@"abcdefghij" mutableCopy], "b6210a7aba7a8645a52d4bbbb61b4ade"));
    CHECK(gives(@"some longer string with é€😀", "40671ff282429acdefef0366a4ae7174"));
}

static BOOL is_named(int index, CFStringRef name) {
    CGColorSpaceRef space = CGColorSpaceCreateWithName(name);
    BOOL same = space && CFEqual(space, QCGetIndexedColorSpace(index));
    CGColorSpaceRelease(space);
    return same;
}

static BOOL is_video(int index, CFStringRef primaries) {
    CGColorSpaceRef space = CVImageBufferCreateColorSpaceFromAttachments((__bridge CFDictionaryRef)@{
        (id)kCVImageBufferColorPrimariesKey: (__bridge id)primaries,
        (id)kCVImageBufferTransferFunctionKey: (id)kCVImageBufferTransferFunction_ITU_R_709_2,
        (id)kCVImageBufferYCbCrMatrixKey: (id)kCVImageBufferYCbCrMatrix_ITU_R_601_4,
    });
    BOOL same = space && CFEqual(space, QCGetIndexedColorSpace(index));
    CGColorSpaceRelease(space);
    return same;
}

static void test_color_spaces(void) {
    CHECK(is_named(1, kCGColorSpaceGenericGray));
    CHECK(is_named(2, kCGColorSpaceGenericRGB));
    CHECK(is_named(3, kCGColorSpaceGenericCMYK));
    CGColorSpaceRef device = CGColorSpaceCreateDeviceGray();
    CHECK(CFEqual(QCGetIndexedColorSpace(4), device));
    CGColorSpaceRelease(device);
    device = CGColorSpaceCreateDeviceRGB();
    CHECK(CFEqual(QCGetIndexedColorSpace(5), device));
    CGColorSpaceRelease(device);
    device = CGColorSpaceCreateDeviceCMYK();
    CHECK(CFEqual(QCGetIndexedColorSpace(6), device));
    CGColorSpaceRelease(device);
    CHECK(CGColorSpaceGetModel(QCGetIndexedColorSpace(7)) == kCGColorSpaceModelRGB);
    CHECK(is_named(8, kCGColorSpaceGenericRGBLinear));
    CHECK(is_video(9, kCVImageBufferColorPrimaries_SMPTE_C));
    CHECK(is_video(10, kCVImageBufferColorPrimaries_EBU_3213));
    CHECK(is_video(11, kCVImageBufferColorPrimaries_ITU_R_709_2));
    // Always the same one.
    for (int index = 1; index <= 11; index++) CHECK(QCGetIndexedColorSpace(index) == QCGetIndexedColorSpace(index));
    for (NSNumber *index in @[@-1, @0, @12, @1000]) {
        NSString *reason = nil;
        @try {
            QCGetIndexedColorSpace(index.intValue);
        } @catch (NSException *exception) {
            CHECK([exception.name isEqual:NSInvalidArgumentException]);
            reason = exception.reason;
        }
        CHECK([reason isEqual:([NSString stringWithFormat:@"Colorspace index (%@) is not valid", index])]);
    }
}

static void quiet(void) {}
static void *take(size_t size) { return malloc(size); }
static void give(void *memory) { free(memory); }

/// There is nothing to see of these but that they return.
static void test_callbacks(void) {
    GFSetLogMessageCallback(quiet);
    GFSetLogMessageCallback(NULL);
    QCProFXRegisterAllocationCallbacks(take, give);
    QCProFXRegisterAllocationCallbacks(NULL, NULL);
    CHECK(YES);
}

int main(void) {
    @autoreleasepool {
        test_digests();
        test_color_spaces();
        test_callbacks();
        printf("%d checks, %d failures\n", checks, failures);
        return failures != 0;
    }
}
