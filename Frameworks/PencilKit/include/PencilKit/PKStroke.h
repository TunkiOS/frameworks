#pragma once
#include <os/availability.h>
#import <PencilKit/PKContentVersion.h>
#import <Cocoa/Cocoa.h>

@class PKInk;
@class PKStrokePath;
@class PKFloatRange;
@class PKStrokeRenderState;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(14.0), macos(11.0))
@interface PKStroke : NSObject <NSCopying>
- (nonnull instancetype)initWithInk:(nonnull PKInk *)ink strokePath:(nonnull PKStrokePath *)strokePath transform:(CGAffineTransform)transform mask:(nullable NSBezierPath *)mask;
- (nonnull instancetype)initWithInk:(nonnull PKInk *)ink strokePath:(nonnull PKStrokePath *)strokePath transform:(CGAffineTransform)transform mask:(nullable NSBezierPath *)mask randomSeed:(uint32_t)randomSeed API_AVAILABLE(ios(16.0), macos(13.0));
- (nonnull instancetype)initWithInk:(nonnull PKInk *)ink strokePath:(nonnull PKStrokePath *)strokePath transform:(CGAffineTransform)transform mask:(nullable NSBezierPath *)mask randomSeed:(uint32_t)randomSeed strokeID:(nonnull NSUUID *)strokeID renderGroupID:(nullable NSUUID *)renderGroupID renderState:(nullable PKStrokeRenderState *)renderState __attribute__((swift_name("init(ink:strokePath:transform:mask:randomSeed:strokeID:renderGroupID:renderState:)"))) API_AVAILABLE(ios(27.0), macos(27.0), visionos(27.0));
@property (readonly, nonatomic) PKContentVersion requiredContentVersion API_AVAILABLE(ios(17.0), macos(14.0));
@property (readonly, nonatomic) PKInk * _Nonnull ink;
@property (readonly, nonatomic) NSUUID * _Nonnull strokeID API_AVAILABLE(ios(27.0), macos(27.0), visionos(27.0));
@property (readonly, nonatomic) CGAffineTransform transform;
@property (readonly, nonatomic) PKStrokePath * _Nonnull path;
@property (readonly, nonatomic, nullable) NSBezierPath *mask;
@property (readonly, nonatomic) CGRect renderBounds;
@property (readonly, nonatomic) NSArray<PKFloatRange *> * _Nonnull maskedPathRanges;
@property (readonly, nonatomic) uint32_t randomSeed API_AVAILABLE(ios(16.0), macos(13.0));
@property (readonly, nonatomic, nullable) NSUUID *renderGroupID API_AVAILABLE(ios(27.0), macos(27.0), visionos(27.0));
@property (readonly, nonatomic, nullable) PKStrokeRenderState *renderState API_AVAILABLE(ios(27.0), macos(27.0), visionos(27.0));
- (nonnull PKStroke *)substrokeWithRange:(nonnull PKFloatRange *)range API_AVAILABLE(ios(27.0), macos(27.0), visionos(27.0));
@end

#ifdef __cplusplus
}
#endif
