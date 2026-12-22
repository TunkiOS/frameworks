// Placeholder bodies for what MPSFunctions declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <MPSFunctions/MPSFunctions.h>
#import <MPSFunctions/MPSFColorConversion.h>
#import <MPSFunctions/MPSFColorConversionKernel.h>
#import <MPSFunctions/MPSFunction.h>
#import <MPSFunctions/MPSFunctionTypes.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreGraphics\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"Metal\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "MPSFunctions: %s is not implemented\n", name);
    abort();
}


@implementation MPSFColorConversion
- (nullable instancetype)initWithDevice:(nonnull id<MTLDevice>)device startColorSpace:(CGColorSpaceRef _Nonnull)start endColorSpace:(CGColorSpaceRef _Nonnull)end functionName:(NSString * _Nonnull)name sourceRange:(const MPSFunctions_AABB * _Nullable)sourceRange options:(MPSFColorConversionOptions)options error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nullable instancetype)initWithDevice:(nonnull id<MTLDevice>)device conversion:(CGColorConversionInfoRef _Nullable)conversion functionName:(NSString * _Nonnull)name sourceRange:(const MPSFunctions_AABB * _Nullable)sourceRange options:(MPSFColorConversionOptions)options error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (MPSFColorConversionOptions)options { Stop(__func__); }
- (NSUInteger)inputColorChannels { Stop(__func__); }
- (NSUInteger)outputColorChannels { Stop(__func__); }
- (MPSFunctions_AABB)effectiveRange:(MPSFunctions_AABB)inputRange { Stop(__func__); }
- (MTLTextureDescriptor * _Nullable)descriptorFor1DTexture1 { Stop(__func__); }
- (MTLTextureDescriptor * _Nullable)descriptorFor3DTexture1 { Stop(__func__); }
- (MTLTextureDescriptor * _Nullable)descriptorFor3DTexture2 { Stop(__func__); }
- (void)initialize1DTexture1:(id<MTLTexture> _Nullable)tex { Stop(__func__); }
- (void)initialize3DTexture1:(id<MTLTexture> _Nullable)tex { Stop(__func__); }
- (void)initialize3DTexture2:(id<MTLTexture> _Nullable)tex { Stop(__func__); }
@end

@implementation MPSFunction
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder { Stop(__func__); }
- (nonnull instancetype)copyWithZone:(nullable NSZone *)zone device:(nullable id<MTLDevice>)device { Stop(__func__); }
- (NSString *)name { Stop(__func__); }
- (id<MTLDevice>)device { Stop(__func__); }
- (id<MTLFunction>)function { Stop(__func__); }
- (NSError *)error { Stop(__func__); }
- (NSString * _Nonnull)functionPrototype { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
@end
