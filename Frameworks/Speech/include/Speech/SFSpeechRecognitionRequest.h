#pragma once
#include <os/availability.h>
#import <AVFoundation/AVFoundation.h>
#import <Foundation/Foundation.h>
#import <Speech/SFSpeechRecognitionTaskHint.h>
#import <Speech/SFSpeechLanguageModel.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(10.0), macos(10.15)) API_UNAVAILABLE(tvos)
@interface SFSpeechRecognitionRequest : NSObject
@property (nonatomic) SFSpeechRecognitionTaskHint taskHint;
@property (nonatomic) BOOL shouldReportPartialResults;
@property (copy, nonatomic) NSArray<NSString *> * _Nonnull contextualStrings;
@property (copy, nonatomic, nullable) NSString *interactionIdentifier API_DEPRECATED("No longer supported.", macos(10.15, 12.0));
@property (nonatomic) BOOL requiresOnDeviceRecognition API_AVAILABLE(ios(13.0), macos(10.15));
@property (nonatomic) BOOL addsPunctuation API_AVAILABLE(ios(16.0), macos(13.0));
@property (copy, nonatomic, nullable) SFSpeechLanguageModelConfiguration *customizedLanguageModel API_AVAILABLE(ios(17.0), macos(14.0));
@end

API_AVAILABLE(ios(10.0), macos(10.15)) API_UNAVAILABLE(tvos)
@interface SFSpeechURLRecognitionRequest : SFSpeechRecognitionRequest
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithURL:(nonnull NSURL *)URL __attribute__((objc_designated_initializer));
@property (readonly, copy, nonatomic) NSURL * _Nonnull URL;
@end

API_AVAILABLE(ios(10.0), macos(10.15)) API_UNAVAILABLE(tvos)
@interface SFSpeechAudioBufferRecognitionRequest : SFSpeechRecognitionRequest
@property (readonly, nonatomic) AVAudioFormat * _Nonnull nativeAudioFormat;
- (void)appendAudioPCMBuffer:(nonnull AVAudioPCMBuffer *)audioPCMBuffer;
- (void)appendAudioSampleBuffer:(nonnull CMSampleBufferRef)sampleBuffer;
- (void)endAudio;
@end

#ifdef __cplusplus
}
#endif
