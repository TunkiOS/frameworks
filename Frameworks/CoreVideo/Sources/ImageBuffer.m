// CVImageBuffer: the sizes and the colors of pictures.
#import "Internal.h"
#import <CoreGraphics/CoreGraphics.h>

@implementation CVXImage
- (CGSize)encodedSize { return CGSizeZero; }
- (BOOL)isFlipped { return YES; }
@end

static id Attachment(CVImageBufferRef image, CFStringRef key) { return (__bridge id)CVBufferGetAttachment(image, key, NULL); }

CGSize CVImageBufferGetEncodedSize(CVImageBufferRef image) {
    CVXImage *object = CVXImageOf(image);
    return object ? object.encodedSize : CGSizeZero;
}

CGRect CVImageBufferGetCleanRect(CVImageBufferRef image) {
    return [CVXRules cleanRectOfSize:CVImageBufferGetEncodedSize(image) aperture:Attachment(image, kCVImageBufferCleanApertureKey)];
}

CGSize CVImageBufferGetDisplaySize(CVImageBufferRef image) {
    return [CVXRules displaySizeOfSize:CVImageBufferGetEncodedSize(image)
                              aperture:Attachment(image, kCVImageBufferCleanApertureKey)
                           pixelAspect:Attachment(image, kCVImageBufferPixelAspectRatioKey)
                            dimensions:Attachment(image, kCVImageBufferDisplayDimensionsKey)];
}

Boolean CVImageBufferIsFlipped(CVImageBufferRef image) { return CVXImageOf(image).isFlipped; }

CGColorSpaceRef CVImageBufferGetColorSpace(CVImageBufferRef image) {
    CFTypeRef space = CVBufferGetAttachment(image, kCVImageBufferCGColorSpaceKey, NULL);
    return space && CFGetTypeID(space) == CGColorSpaceGetTypeID() ? (CGColorSpaceRef)space : NULL;
}

/// The name Core Graphics has for the colors of a picture, or NULL.
static CFStringRef SpaceName(NSInteger primaries, NSInteger function) {
    BOOL is709 = primaries == 1, isP3 = primaries == 12, is2020 = primaries == 9;
    if (@available(macOS 11.0, iOS 14.0, macCatalyst 14.0, *)) {
        switch (function) {
        case 1: return is709 ? kCGColorSpaceCoreMedia709 : NULL;
        case 8: return isP3 ? kCGColorSpaceExtendedLinearDisplayP3 : is2020 ? kCGColorSpaceExtendedLinearITUR_2020 : NULL;
        case 14: return is2020 ? kCGColorSpaceITUR_2020 : NULL;
        case 16: return isP3 ? kCGColorSpaceDisplayP3_PQ : is2020 ? kCGColorSpaceITUR_2100_PQ : NULL;
        case 18: return isP3 ? kCGColorSpaceDisplayP3_HLG : is2020 ? kCGColorSpaceITUR_2100_HLG : NULL;
        }
    }
    return NULL;
}

CGColorSpaceRef CVImageBufferCreateColorSpaceFromAttachments(CFDictionaryRef attachments) {
    NSDictionary *values = (__bridge NSDictionary *)attachments;
    if (![values isKindOfClass:NSDictionary.class]) return NULL;
    NSData *profile = values[(id)kCVImageBufferICCProfileKey];
    if (![profile isKindOfClass:NSData.class]) {
        NSString *primaries = values[(id)kCVImageBufferColorPrimariesKey], *function = values[(id)kCVImageBufferTransferFunctionKey];
        if (![primaries isKindOfClass:NSString.class] || ![function isKindOfClass:NSString.class]) return NULL;
        NSInteger primariesNumber = [CVXRules codePointOfName:primaries kind:0], functionNumber = [CVXRules codePointOfName:function kind:1];
        CFStringRef name = SpaceName(primariesNumber, functionNumber);
        if (name) return CGColorSpaceCreateWithName(name);
        id gamma = values[(id)kCVImageBufferGammaLevelKey];
        profile = [CVXRules profileForPrimaries:primariesNumber
                               transferFunction:functionNumber
                                          gamma:[gamma isKindOfClass:NSNumber.class] ? gamma : nil];
    }
    return profile ? CGColorSpaceCreateWithICCData((__bridge CFDataRef)profile) : NULL;
}

int CVColorPrimariesGetIntegerCodePointForString(CFStringRef name) { return (int)[CVXRules codePointOfName:(__bridge id)name kind:0]; }
int CVTransferFunctionGetIntegerCodePointForString(CFStringRef name) { return (int)[CVXRules codePointOfName:(__bridge id)name kind:1]; }
int CVYCbCrMatrixGetIntegerCodePointForString(CFStringRef name) { return (int)[CVXRules codePointOfName:(__bridge id)name kind:2]; }

/// The name for a number. The caller doesn't own it, so it is kept for good.
static CFStringRef Name(int number, NSInteger kind) {
    static os_unfair_lock lock = OS_UNFAIR_LOCK_INIT;
    static NSMutableDictionary<NSNumber *, NSString *> *names;
    NSNumber *key = @((int64_t)number * 4 + kind);
    os_unfair_lock_lock(&lock);
    if (!names) names = [NSMutableDictionary dictionary];
    NSString *name = names[key];
    if (!name && (name = [CVXRules nameOfCodePoint:number kind:kind])) names[key] = name;
    os_unfair_lock_unlock(&lock);
    return (__bridge CFStringRef)name;
}

CFStringRef CVColorPrimariesGetStringForIntegerCodePoint(int number) { return Name(number, 0); }
CFStringRef CVTransferFunctionGetStringForIntegerCodePoint(int number) { return Name(number, 1); }
CFStringRef CVYCbCrMatrixGetStringForIntegerCodePoint(int number) { return Name(number, 2); }
