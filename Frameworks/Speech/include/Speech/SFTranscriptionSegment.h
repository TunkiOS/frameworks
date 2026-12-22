#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class SFVoiceAnalytics;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(10.0), macos(10.15)) API_UNAVAILABLE(tvos)
@interface SFTranscriptionSegment : NSObject <NSCopying, NSSecureCoding>
@property (readonly, copy, nonatomic) NSString * _Nonnull substring;
@property (readonly, nonatomic) NSRange substringRange;
@property (readonly, nonatomic) NSTimeInterval timestamp;
@property (readonly, nonatomic) NSTimeInterval duration;
@property (readonly, nonatomic) float confidence;
@property (readonly, nonatomic) NSArray<NSString *> * _Nonnull alternativeSubstrings;
@property (readonly, nonatomic, nullable) SFVoiceAnalytics *voiceAnalytics API_DEPRECATED("No longer supported.", macos(10.15, 11.3));
@end

#ifdef __cplusplus
}
#endif
