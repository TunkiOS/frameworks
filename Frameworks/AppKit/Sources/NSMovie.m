#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>

#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-implementations"
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
#pragma clang diagnostic ignored "-Wobjc-designated-initializers"

// QUIRK: making a movie gives nil, except from an archive, which gives an
// empty movie; archiving one writes NSMovieData as nil (macOS 27.0.1; the
// SDK says the same of -initWithMovie: and -QTMovie). Pinned by
// DeprecatedServicesTests.
@implementation NSMovie

- (nullable instancetype)initWithCoder:(NSCoder *)coder {
    return [super init];
}

- (nullable instancetype)init {
    return nil;
}

- (nullable instancetype)initWithMovie:(QTMovie *)movie {
    return nil;
}

- (nullable QTMovie *)QTMovie {
    return nil;
}

- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeObject:nil forKey:@"NSMovieData"];
}

@end

#pragma clang diagnostic pop
#endif
