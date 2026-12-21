#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>

NS_ASSUME_NONNULL_BEGIN

#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-implementations"
#pragma clang diagnostic ignored "-Wdeprecated-declarations"

/// PostScript is not read: as on macOS 14 and later, none can be made.
@implementation NSEPSImageRep

+ (nullable instancetype)imageRepWithData:(NSData *)epsData {
    return nil;
}

- (nullable instancetype)initWithData:(NSData *)epsData {
    return nil;
}

- (NSRect)boundingBox {
    return NSZeroRect;
}

- (NSData *)EPSRepresentation {
    return [NSData data];
}

- (void)prepareGState {
}

@end

#pragma clang diagnostic pop

NS_ASSUME_NONNULL_END
#endif
