// RBShader.h
// RenderBox

#pragma once

#include <RenderBox/RBColor.h>

#if RB_OBJC_FOUNDATION
#import <Foundation/Foundation.h>
#import <RenderBox/RBDecodable.h>
#import <RenderBox/RBDecoderDelegate.h>
#import <RenderBox/RBEncodable.h>
#import <RenderBox/RBEncoderDelegate.h>

RB_ASSUME_NONNULL_BEGIN

@interface RBShaderLibrary : NSObject
@property (class, nonatomic, readonly) RBShaderLibrary *defaultLibrary NS_SWIFT_NAME(standard);
+ (RBShaderLibrary *)defaultLibraryWithBundle:(NSBundle *)bundle NS_SWIFT_NAME(inBundle(_:));
+ (RBShaderLibrary *)libraryWithData:(NSData *)data NS_SWIFT_NAME(from(data:));
+ (RBShaderLibrary *)libraryWithContentsOfURL:(NSURL *)url NS_SWIFT_NAME(from(url:));
@end

typedef struct {
    uint32_t type;
    uint32_t flags;
    NSUInteger count;
    void *_Nullable bytes;
    int32_t colorSpace;
} RBShaderArgument;

@interface RBShader : NSObject <NSCopying, RBEncodable, RBDecodable>
@property (nonatomic) int32_t type;
@property (nonatomic, readonly) NSUInteger numberOfArguments;

- (instancetype)initWithLibrary:(RBShaderLibrary *)library function:(NSString *)function;
- (RBShaderArgument)argumentAtIndex:(NSUInteger)index;
- (void)setArgumentBytes:(const void *_Nullable)bytes atIndex:(NSUInteger)index type:(uint32_t)type count:(NSUInteger)count flags:(uint32_t)flags NS_SWIFT_NAME(setBytes(_:at:type:count:flags:));
- (void)setArgumentData:(NSData *)data atIndex:(NSUInteger)index type:(uint32_t)type flags:(uint32_t)flags NS_SWIFT_NAME(setData(_:at:type:flags:));
- (void)setArgumentColorSpace:(RBColorSpace)space atIndex:(NSUInteger)index NS_SWIFT_NAME(setColorSpace(_:at:));
@end

RB_EXTERN_C_BEGIN
RB_EXPORT id<RBEncoderDelegate, RBDecoderDelegate> RBArchiveDelegate(uint32_t flags);
RB_EXTERN_C_END

RB_ASSUME_NONNULL_END
#endif
