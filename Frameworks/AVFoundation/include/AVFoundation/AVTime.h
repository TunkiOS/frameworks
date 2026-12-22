#pragma once
#include <os/availability.h>
#import <AVFoundation/AVBase.h>
#import <Foundation/Foundation.h>
#import <CoreMedia/CMTime.h>
#import <CoreMedia/CMTimeRange.h>

@interface NSValue(NSValueAVFoundationExtensions)
+ (nonnull NSValue *)valueWithCMTime:(CMTime)time API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
@property (readonly) CMTime CMTimeValue API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), watchos(1.0), visionos(1.0));
+ (nonnull NSValue *)valueWithCMTimeRange:(CMTimeRange)timeRange API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
@property (readonly) CMTimeRange CMTimeRangeValue API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), watchos(1.0), visionos(1.0));
+ (nonnull NSValue *)valueWithCMTimeMapping:(CMTimeMapping)timeMapping API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
@property (readonly) CMTimeMapping CMTimeMappingValue API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), watchos(1.0), visionos(1.0));
@end

@interface NSCoder(AVTimeCoding)
- (void)encodeCMTime:(CMTime)time forKey:(nonnull NSString *)key API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
- (CMTime)decodeCMTimeForKey:(nonnull NSString *)key API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
- (void)encodeCMTimeRange:(CMTimeRange)timeRange forKey:(nonnull NSString *)key API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
- (CMTimeRange)decodeCMTimeRangeForKey:(nonnull NSString *)key API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
- (void)encodeCMTimeMapping:(CMTimeMapping)timeMapping forKey:(nonnull NSString *)key API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
- (CMTimeMapping)decodeCMTimeMappingForKey:(nonnull NSString *)key API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
@end
