//
//  RBShader.m
//  RenderBox

#include <RenderBox/RBShader.h>

#if RB_OBJC_FOUNDATION

@implementation RBShaderLibrary

+ (RBShaderLibrary *)defaultLibrary {
    static RBShaderLibrary *library;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ library = [[self alloc] init]; });
    return library;
}

+ (RBShaderLibrary *)defaultLibraryWithBundle:(NSBundle *)bundle { return [[self alloc] init]; }
+ (RBShaderLibrary *)libraryWithData:(NSData *)data { return [[self alloc] init]; }
+ (RBShaderLibrary *)libraryWithContentsOfURL:(NSURL *)url { return [[self alloc] init]; }

@end

@implementation RBShader

- (instancetype)initWithLibrary:(RBShaderLibrary *)library function:(NSString *)function {
    return [super init];
}

- (id)copyWithZone:(NSZone *)zone {
    RBShader *copy = [[[self class] allocWithZone:zone] init];
    copy.type = self.type;
    return copy;
}

- (NSUInteger)numberOfArguments { return 0; }
- (RBShaderArgument)argumentAtIndex:(NSUInteger)index { return (RBShaderArgument){0}; }
- (void)setArgumentBytes:(const void *)bytes atIndex:(NSUInteger)index type:(uint32_t)type count:(NSUInteger)count flags:(uint32_t)flags {}
- (void)setArgumentData:(NSData *)data atIndex:(NSUInteger)index type:(uint32_t)type flags:(uint32_t)flags {}
- (void)setArgumentColorSpace:(RBColorSpace)space atIndex:(NSUInteger)index {}

- (NSData *)encodedDataForDelegate:(id<RBEncoderDelegate>)delegate error:(NSError **)error {
    if (error) {
        *error = [NSError errorWithDomain:NSCocoaErrorDomain code:NSFeatureUnsupportedError userInfo:nil];
    }
    return nil;
}

+ (id)decodedObjectWithData:(NSData *)data delegate:(id<RBDecoderDelegate>)delegate error:(NSError **)error {
    if (error) {
        *error = [NSError errorWithDomain:NSCocoaErrorDomain code:NSFeatureUnsupportedError userInfo:nil];
    }
    return nil;
}

@end

@interface RBEmptyArchiveDelegate : NSObject <RBEncoderDelegate, RBDecoderDelegate>
@end

@implementation RBEmptyArchiveDelegate
@end

id<RBEncoderDelegate, RBDecoderDelegate> RBArchiveDelegate(uint32_t flags) {
    return [[RBEmptyArchiveDelegate alloc] init];
}

#endif /* RB_OBJC_FOUNDATION */
