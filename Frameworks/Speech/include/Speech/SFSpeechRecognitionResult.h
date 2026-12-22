#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class SFTranscription;
@class SFSpeechRecognitionMetadata;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(10.0), macos(10.15)) API_UNAVAILABLE(tvos)
@interface SFSpeechRecognitionResult : NSObject <NSCopying, NSSecureCoding>
@property (readonly, copy, nonatomic) SFTranscription * _Nonnull bestTranscription;
@property (readonly, copy, nonatomic) NSArray<SFTranscription *> * _Nonnull transcriptions;
@property (readonly, getter=isFinal, nonatomic) BOOL final;
@property (readonly, nonatomic, nullable) SFSpeechRecognitionMetadata *speechRecognitionMetadata API_AVAILABLE(ios(14.0), macos(11.0));
@end

#ifdef __cplusplus
}
#endif
