// Placeholder bodies for what Speech declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <Speech/Speech.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AVFoundation\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "Speech: %s is not implemented\n", name);
    abort();
}


@implementation SFAcousticFeature
- (NSArray<NSNumber *> *)acousticFeatureValuePerFrame { Stop(__func__); }
- (NSTimeInterval)frameDuration { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation SFSpeechAudioBufferRecognitionRequest
- (AVAudioFormat *)nativeAudioFormat { Stop(__func__); }
- (void)appendAudioPCMBuffer:(nonnull AVAudioPCMBuffer *)audioPCMBuffer { Stop(__func__); }
- (void)appendAudioSampleBuffer:(nonnull CMSampleBufferRef)sampleBuffer { Stop(__func__); }
- (void)endAudio { Stop(__func__); }
@end

@implementation SFSpeechLanguageModel
+ (void)prepareCustomLanguageModelForUrl:(nonnull NSURL *)asset clientIdentifier:(nonnull NSString *)clientIdentifier configuration:(nonnull SFSpeechLanguageModelConfiguration *)configuration completion:(nonnull void (^)(NSError * _Nullable))completion { Stop(__func__); }
+ (void)prepareCustomLanguageModelForUrl:(nonnull NSURL *)asset clientIdentifier:(nonnull NSString *)clientIdentifier configuration:(nonnull SFSpeechLanguageModelConfiguration *)configuration ignoresCache:(BOOL)ignoresCache completion:(nonnull void (^)(NSError * _Nullable))completion { Stop(__func__); }
+ (void)prepareCustomLanguageModelForUrl:(nonnull NSURL *)asset configuration:(nonnull SFSpeechLanguageModelConfiguration *)configuration completion:(nonnull void (^)(NSError * _Nullable))completion { Stop(__func__); }
+ (void)prepareCustomLanguageModelForUrl:(nonnull NSURL *)asset configuration:(nonnull SFSpeechLanguageModelConfiguration *)configuration ignoresCache:(BOOL)ignoresCache completion:(nonnull void (^)(NSError * _Nullable))completion { Stop(__func__); }
@end

@implementation SFSpeechLanguageModelConfiguration
- (NSURL *)languageModel { Stop(__func__); }
- (NSURL *)vocabulary { Stop(__func__); }
- (NSNumber *)weight { Stop(__func__); }
- (nonnull instancetype)initWithLanguageModel:(nonnull NSURL *)languageModel { Stop(__func__); }
- (nonnull instancetype)initWithLanguageModel:(nonnull NSURL *)languageModel vocabulary:(NSURL * _Nullable)vocabulary { Stop(__func__); }
- (nonnull instancetype)initWithLanguageModel:(nonnull NSURL *)languageModel vocabulary:(NSURL * _Nullable)vocabulary weight:(NSNumber * _Nullable)weight { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation SFSpeechRecognitionMetadata
- (double)speakingRate { Stop(__func__); }
- (NSTimeInterval)averagePauseDuration { Stop(__func__); }
- (NSTimeInterval)speechStartTimestamp { Stop(__func__); }
- (NSTimeInterval)speechDuration { Stop(__func__); }
- (SFVoiceAnalytics *)voiceAnalytics { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation SFSpeechRecognitionRequest
- (SFSpeechRecognitionTaskHint)taskHint { Stop(__func__); }
- (void)setTaskHint:(SFSpeechRecognitionTaskHint)value { Stop(__func__); }
- (BOOL)shouldReportPartialResults { Stop(__func__); }
- (void)setShouldReportPartialResults:(BOOL)value { Stop(__func__); }
- (NSArray<NSString *> *)contextualStrings { Stop(__func__); }
- (void)setContextualStrings:(NSArray<NSString *> *)value { Stop(__func__); }
- (NSString *)interactionIdentifier { Stop(__func__); }
- (void)setInteractionIdentifier:(NSString *)value { Stop(__func__); }
- (BOOL)requiresOnDeviceRecognition { Stop(__func__); }
- (void)setRequiresOnDeviceRecognition:(BOOL)value { Stop(__func__); }
- (BOOL)addsPunctuation { Stop(__func__); }
- (void)setAddsPunctuation:(BOOL)value { Stop(__func__); }
- (SFSpeechLanguageModelConfiguration *)customizedLanguageModel { Stop(__func__); }
- (void)setCustomizedLanguageModel:(SFSpeechLanguageModelConfiguration *)value { Stop(__func__); }
@end

@implementation SFSpeechRecognitionResult
- (SFTranscription *)bestTranscription { Stop(__func__); }
- (NSArray<SFTranscription *> *)transcriptions { Stop(__func__); }
- (BOOL)isFinal { Stop(__func__); }
- (SFSpeechRecognitionMetadata *)speechRecognitionMetadata { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation SFSpeechRecognitionTask
- (SFSpeechRecognitionTaskState)state { Stop(__func__); }
- (BOOL)isFinishing { Stop(__func__); }
- (void)finish { Stop(__func__); }
- (BOOL)isCancelled { Stop(__func__); }
- (void)cancel { Stop(__func__); }
- (NSError *)error { Stop(__func__); }
@end

@implementation SFSpeechRecognizer
+ (nonnull NSSet<NSLocale *> *)supportedLocales { Stop(__func__); }
+ (SFSpeechRecognizerAuthorizationStatus)authorizationStatus { Stop(__func__); }
+ (void)requestAuthorization:(nonnull void (^)(SFSpeechRecognizerAuthorizationStatus))handler { Stop(__func__); }
- (nullable instancetype)init { Stop(__func__); }
- (nullable instancetype)initWithLocale:(nonnull NSLocale *)locale { Stop(__func__); }
- (BOOL)isAvailable { Stop(__func__); }
- (NSLocale *)locale { Stop(__func__); }
- (BOOL)supportsOnDeviceRecognition { Stop(__func__); }
- (void)setSupportsOnDeviceRecognition:(BOOL)value { Stop(__func__); }
- (id<SFSpeechRecognizerDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<SFSpeechRecognizerDelegate>)value { Stop(__func__); }
- (SFSpeechRecognitionTaskHint)defaultTaskHint { Stop(__func__); }
- (void)setDefaultTaskHint:(SFSpeechRecognitionTaskHint)value { Stop(__func__); }
- (nonnull SFSpeechRecognitionTask *)recognitionTaskWithRequest:(nonnull SFSpeechRecognitionRequest *)request resultHandler:(nonnull void (^)(SFSpeechRecognitionResult * _Nullable __strong, NSError * _Nullable))resultHandler { Stop(__func__); }
- (nonnull SFSpeechRecognitionTask *)recognitionTaskWithRequest:(nonnull SFSpeechRecognitionRequest *)request delegate:(nonnull id<SFSpeechRecognitionTaskDelegate>)delegate { Stop(__func__); }
- (NSOperationQueue *)queue { Stop(__func__); }
- (void)setQueue:(NSOperationQueue *)value { Stop(__func__); }
@end

@implementation SFSpeechURLRecognitionRequest
- (nonnull instancetype)initWithURL:(nonnull NSURL *)URL { Stop(__func__); }
- (NSURL *)URL { Stop(__func__); }
@end

@implementation SFTranscription
- (NSString *)formattedString { Stop(__func__); }
- (NSArray<SFTranscriptionSegment *> *)segments { Stop(__func__); }
- (double)speakingRate { Stop(__func__); }
- (NSTimeInterval)averagePauseDuration { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation SFTranscriptionSegment
- (NSString *)substring { Stop(__func__); }
- (NSRange)substringRange { Stop(__func__); }
- (NSTimeInterval)timestamp { Stop(__func__); }
- (NSTimeInterval)duration { Stop(__func__); }
- (float)confidence { Stop(__func__); }
- (NSArray<NSString *> *)alternativeSubstrings { Stop(__func__); }
- (SFVoiceAnalytics *)voiceAnalytics { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation SFVoiceAnalytics
- (SFAcousticFeature *)jitter { Stop(__func__); }
- (SFAcousticFeature *)shimmer { Stop(__func__); }
- (SFAcousticFeature *)pitch { Stop(__func__); }
- (SFAcousticFeature *)voicing { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end
