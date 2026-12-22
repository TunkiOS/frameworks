#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(14.0), macos(11.0))
@interface PKStrokePoint : NSObject <NSCopying>
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithLocation:(CGPoint)location timeOffset:(NSTimeInterval)timeOffset size:(CGSize)size opacity:(CGFloat)opacity force:(CGFloat)force azimuth:(CGFloat)azimuth altitude:(CGFloat)altitude __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithLocation:(CGPoint)location timeOffset:(NSTimeInterval)timeOffset size:(CGSize)size opacity:(CGFloat)opacity force:(CGFloat)force azimuth:(CGFloat)azimuth altitude:(CGFloat)altitude secondaryScale:(CGFloat)secondaryScale API_AVAILABLE(ios(17.0), macos(14.0)) __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithLocation:(CGPoint)location timeOffset:(NSTimeInterval)timeOffset size:(CGSize)size opacity:(CGFloat)opacity force:(CGFloat)force azimuth:(CGFloat)azimuth altitude:(CGFloat)altitude secondaryScale:(CGFloat)secondaryScale threshold:(CGFloat)threshold API_AVAILABLE(ios(26.0), macos(26.0), visionos(26.0)) __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithLocation:(CGPoint)location timeOffset:(NSTimeInterval)timeOffset size:(CGSize)size opacity:(CGFloat)opacity force:(CGFloat)force azimuth:(CGFloat)azimuth altitude:(CGFloat)altitude secondaryScale:(CGFloat)secondaryScale threshold:(CGFloat)threshold lateralJitter:(CGFloat)lateralJitter API_AVAILABLE(ios(27.0), macos(27.0), visionos(27.0)) __attribute__((objc_designated_initializer));
@property (readonly, nonatomic) CGPoint location;
@property (readonly, nonatomic) NSTimeInterval timeOffset;
@property (readonly, nonatomic) CGSize size;
@property (readonly, nonatomic) CGFloat opacity;
@property (readonly, nonatomic) CGFloat force;
@property (readonly, nonatomic) CGFloat azimuth;
@property (readonly, nonatomic) CGFloat altitude;
@property (readonly, nonatomic) CGFloat secondaryScale API_AVAILABLE(ios(17.0), macos(14.0));
@property (readonly, nonatomic) CGFloat threshold API_AVAILABLE(ios(26.0), macos(26.0), visionos(26.0));
@property (readonly, nonatomic) CGFloat lateralJitter API_AVAILABLE(ios(27.0), macos(27.0), visionos(27.0));
@end

#ifdef __cplusplus
}
#endif
