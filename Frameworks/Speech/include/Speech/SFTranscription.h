#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class SFTranscriptionSegment;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(10.0), macos(10.15)) API_UNAVAILABLE(tvos)
@interface SFTranscription : NSObject <NSCopying, NSSecureCoding>
@property (readonly, copy, nonatomic) NSString * _Nonnull formattedString;
@property (readonly, copy, nonatomic) NSArray<SFTranscriptionSegment *> * _Nonnull segments;
@property (readonly, nonatomic) double speakingRate API_DEPRECATED("No longer supported.", macos(10.15, 11.3));
@property (readonly, nonatomic) NSTimeInterval averagePauseDuration API_DEPRECATED("No longer supported.", macos(10.15, 11.3));
@end

#ifdef __cplusplus
}
#endif
