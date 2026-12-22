#pragma once
#include <os/availability.h>
#import <AVFoundation/AVFoundation.h>
#import <Foundation/Foundation.h>

@class SFVoiceAnalytics;
@class SFSpeechRecognitionResult;
@class SFTranscription;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) SFSpeechRecognitionTaskState : NSInteger;
typedef enum SFSpeechRecognitionTaskState SFSpeechRecognitionTaskState;

enum API_AVAILABLE(ios(10.0), macos(10.15)) API_UNAVAILABLE(tvos) SFSpeechRecognitionTaskState : NSInteger {
    SFSpeechRecognitionTaskStateStarting = 0,
    SFSpeechRecognitionTaskStateRunning = 1,
    SFSpeechRecognitionTaskStateFinishing = 2,
    SFSpeechRecognitionTaskStateCanceling = 3,
    SFSpeechRecognitionTaskStateCompleted = 4
};

API_AVAILABLE(ios(10.0), macos(10.15)) API_UNAVAILABLE(tvos)
@interface SFSpeechRecognitionTask : NSObject
@property (readonly, nonatomic) SFSpeechRecognitionTaskState state;
@property (readonly, getter=isFinishing, nonatomic) BOOL finishing;
- (void)finish;
@property (readonly, getter=isCancelled, nonatomic) BOOL cancelled;
- (void)cancel;
@property (readonly, copy, nonatomic, nullable) NSError *error;
@end

API_AVAILABLE(ios(10.0), macos(10.15)) API_UNAVAILABLE(tvos)
@protocol SFSpeechRecognitionTaskDelegate <NSObject>
@optional
- (void)speechRecognitionDidDetectSpeech:(nonnull SFSpeechRecognitionTask *)task;
- (void)speechRecognitionTask:(nonnull SFSpeechRecognitionTask *)task didHypothesizeTranscription:(nonnull SFTranscription *)transcription;
- (void)speechRecognitionTask:(nonnull SFSpeechRecognitionTask *)task didFinishRecognition:(nonnull SFSpeechRecognitionResult *)recognitionResult;
- (void)speechRecognitionTaskFinishedReadingAudio:(nonnull SFSpeechRecognitionTask *)task;
- (void)speechRecognitionTaskWasCancelled:(nonnull SFSpeechRecognitionTask *)task;
- (void)speechRecognitionTask:(nonnull SFSpeechRecognitionTask *)task didFinishSuccessfully:(BOOL)successfully;
- (void)speechRecognitionTask:(nonnull SFSpeechRecognitionTask *)task didProcessAudioDuration:(NSTimeInterval)duration API_AVAILABLE(ios(10.0), macos(10.15));
@end

#ifdef __cplusplus
}
#endif
