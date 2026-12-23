#pragma once
#include <os/availability.h>
#import <AVFoundation/AVBase.h>
#import <Foundation/Foundation.h>
#import <CoreMedia/CMTime.h>
#import <CoreMedia/CMTimeRange.h>

/// Media times in objects.
@interface NSValue(NSValueAVFoundationExtensions)
/// An object with a time.
+ (nonnull NSValue *)valueWithCMTime:(CMTime)time API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The time in it, or an invalid one.
@property (readonly) CMTime CMTimeValue API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), watchos(1.0), visionos(1.0));
/// An object with a range.
+ (nonnull NSValue *)valueWithCMTimeRange:(CMTimeRange)timeRange API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The range in it, or an invalid one.
@property (readonly) CMTimeRange CMTimeRangeValue API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), watchos(1.0), visionos(1.0));
/// An object with two ranges.
+ (nonnull NSValue *)valueWithCMTimeMapping:(CMTimeMapping)timeMapping API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The two ranges in it, or invalid ones.
@property (readonly) CMTimeMapping CMTimeMappingValue API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), watchos(1.0), visionos(1.0));
@end

/// Media times in archives.
@interface NSCoder(AVTimeCoding)
/// Writes a time.
- (void)encodeCMTime:(CMTime)time forKey:(nonnull NSString *)key API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Reads a time. It is invalid if there is none.
- (CMTime)decodeCMTimeForKey:(nonnull NSString *)key API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Writes a range.
- (void)encodeCMTimeRange:(CMTimeRange)timeRange forKey:(nonnull NSString *)key API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Reads a range. It is invalid if there is none.
- (CMTimeRange)decodeCMTimeRangeForKey:(nonnull NSString *)key API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Writes two ranges.
- (void)encodeCMTimeMapping:(CMTimeMapping)timeMapping forKey:(nonnull NSString *)key API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Reads two ranges. They are invalid if there are none.
- (CMTimeMapping)decodeCMTimeMappingForKey:(nonnull NSString *)key API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
@end
