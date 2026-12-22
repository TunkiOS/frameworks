#pragma once
#include <os/availability.h>
#import <AVFoundation/AVFoundation.h>
#import <Metal/Metal.h>
#import <Cinematic/CNRenderingSession.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(watchos)
@interface CNImageRenderingSessionConfiguration : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithQuality:(CNRenderingQuality)quality;
- (instancetype _Nullable)initWithQuality:(CNRenderingQuality)quality renderingVersion:(NSInteger)renderingVersion;
@property (readonly) CNRenderingQuality quality;
@property (readonly) NSInteger renderingVersion;
@property (readonly, class) NSInteger latestRenderingVersion;
+ (BOOL)isRenderingVersionSupported:(NSInteger)renderingVersion;
@end

API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(watchos)
@interface CNImageRenderingSession : NSObject
@property (readonly, strong) CNImageRenderingSessionConfiguration * _Nonnull configuration;
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithConfiguration:(nonnull CNImageRenderingSessionConfiguration *)configuration;
- (BOOL)encodeRenderToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceRGBA:(nonnull id<MTLTexture>)sourceRGBA sourceDisparity:(nonnull id<MTLTexture>)sourceDisparity destinationRGBA:(nonnull id<MTLTexture>)destinationRGBA fNumber:(float)fNumber focusDisparity:(float)focusDisparity;
- (BOOL)encodeTileRenderToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceTileRGBA:(nonnull id<MTLTexture>)sourceTileRGBA sourceDisparity:(nonnull id<MTLTexture>)sourceDisparity destinationTileRGBA:(nonnull id<MTLTexture>)destinationTileRGBA fNumber:(float)fNumber focusDisparity:(float)focusDisparity sourceRGBASize:(CGSize)sourceRGBASize tileOffset:(CGPoint)tileOffset tileExtendOffset:(CGPoint)tileExtendOffset __attribute__((swift_name("encodeTileRender(to:sourceTileRGBA:sourceDisparity:destinationTileRGBA:fNumber:focusDisparity:sourceRGBASize:tileOffset:tileExtendOffset:)")));
+ (CGRect)minimumTileExtendRectForTileRect:(CGRect)tileRect sourceRGBASize:(CGSize)sourceRGBASize;
@end

#ifdef __cplusplus
}
#endif
