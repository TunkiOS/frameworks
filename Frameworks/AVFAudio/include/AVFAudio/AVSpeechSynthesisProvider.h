#pragma once
#include <os/availability.h>
#import <TargetConditionals.h>
#import <AVFAudio/AVSpeechSynthesis.h>
#import <AudioToolbox/AUAudioUnit.h>

@class AVSpeechSynthesisProviderRequest;
@class AVSpeechSynthesisMarker;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(16.0), macos(13.0), watchos(9.0), tvos(16.0))
@interface AVSpeechSynthesisProviderVoice : NSObject <NSSecureCoding, NSCopying>
@property (readonly, nonatomic) NSString * _Nonnull name;
@property (readonly, nonatomic) NSString * _Nonnull identifier;
@property (readonly, nonatomic) NSArray<NSString *> * _Nonnull primaryLanguages;
@property (readonly, nonatomic) NSArray<NSString *> * _Nonnull supportedLanguages;
@property (readwrite, nonatomic) int64_t voiceSize;
@property (nonatomic, strong) NSString * _Nonnull version;
@property (readwrite, nonatomic) AVSpeechSynthesisVoiceGender gender;
@property (assign, nonatomic) NSInteger age;
- (nonnull instancetype)initWithName:(nonnull NSString *)name identifier:(nonnull NSString *)identifier primaryLanguages:(nonnull NSArray<NSString *> *)primaryLanguages supportedLanguages:(nonnull NSArray<NSString *> *)supportedLanguages;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
+ (void)updateSpeechVoices;
@end

API_AVAILABLE(ios(16.0), macos(13.0), watchos(9.0), tvos(16.0))
@interface AVSpeechSynthesisProviderRequest : NSObject <NSSecureCoding, NSCopying>
@property (readonly, nonatomic) NSString * _Nonnull ssmlRepresentation;
@property (readonly, nonatomic) AVSpeechSynthesisProviderVoice * _Nonnull voice;
- (nonnull instancetype)initWithSSMLRepresentation:(nonnull NSString *)text voice:(nonnull AVSpeechSynthesisProviderVoice *)voice;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

@class AVSpeechSynthesisProviderAudioUnit;
typedef void (^AVSpeechSynthesisProviderOutputBlock)(NSArray<AVSpeechSynthesisMarker *> * _Nonnull __strong, AVSpeechSynthesisProviderRequest * _Nonnull) API_AVAILABLE(ios(16.0), macos(13.0), watchos(9.0), tvos(16.0));

API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0)) API_UNAVAILABLE(watchos)
@interface AVSpeechSynthesisProviderAudioUnit : AUAudioUnit
@property (nonatomic, strong) NSArray<AVSpeechSynthesisProviderVoice *> * _Nonnull speechVoices;
@property (copy, nonatomic, nullable) AVSpeechSynthesisProviderOutputBlock speechSynthesisOutputMetadataBlock;
- (void)synthesizeSpeechRequest:(nonnull AVSpeechSynthesisProviderRequest *)speechRequest;
- (void)cancelSpeechRequest;
@end

#ifdef __cplusplus
}
#endif
