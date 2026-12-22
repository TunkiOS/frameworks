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

/// A voice that a program offers to others.
API_AVAILABLE(ios(16.0), macos(13.0), watchos(9.0), tvos(16.0))
@interface AVSpeechSynthesisProviderVoice : NSObject <NSSecureCoding, NSCopying>
/// What it is called.
@property (readonly, nonatomic) NSString * _Nonnull name;
/// A name for programs.
@property (readonly, nonatomic) NSString * _Nonnull identifier;
/// The languages it is made for.
@property (readonly, nonatomic) NSArray<NSString *> * _Nonnull primaryLanguages;
/// All it can speak.
@property (readonly, nonatomic) NSArray<NSString *> * _Nonnull supportedLanguages;
/// How many bytes it takes.
@property (readwrite, nonatomic) int64_t voiceSize;
/// Its version.
@property (nonatomic, strong) NSString * _Nonnull version;
/// What it sounds like.
@property (readwrite, nonatomic) AVSpeechSynthesisVoiceGender gender;
/// How old it sounds, in years.
@property (assign, nonatomic) NSInteger age;
/// Makes a voice for some languages.
- (nonnull instancetype)initWithName:(nonnull NSString *)name identifier:(nonnull NSString *)identifier primaryLanguages:(nonnull NSArray<NSString *> *)primaryLanguages supportedLanguages:(nonnull NSArray<NSString *> *)supportedLanguages;
/// Not for use: a voice needs a name.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: there is one already, or it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
/// Says that the program's voices changed. Nobody else keeps a list of them here.
+ (void)updateSpeechVoices;
@end

/// A text that a program is to speak for others.
API_AVAILABLE(ios(16.0), macos(13.0), watchos(9.0), tvos(16.0))
@interface AVSpeechSynthesisProviderRequest : NSObject <NSSecureCoding, NSCopying>
/// The text and how it is spoken, in SSML.
@property (readonly, nonatomic) NSString * _Nonnull ssmlRepresentation;
/// The voice that is to speak it.
@property (readonly, nonatomic) AVSpeechSynthesisProviderVoice * _Nonnull voice;
/// Makes a request.
- (nonnull instancetype)initWithSSMLRepresentation:(nonnull NSString *)text voice:(nonnull AVSpeechSynthesisProviderVoice *)voice;
/// Not for use: a request needs a text.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: there is one already, or it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
@end

@class AVSpeechSynthesisProviderAudioUnit;
/// Gets where words and the like begin in the speech for a request.
typedef void (^AVSpeechSynthesisProviderOutputBlock)(NSArray<AVSpeechSynthesisMarker *> * _Nonnull __strong, AVSpeechSynthesisProviderRequest * _Nonnull) API_AVAILABLE(ios(16.0), macos(13.0), watchos(9.0), tvos(16.0));

/// What a program inherits from to speak for others.
API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0)) API_UNAVAILABLE(watchos)
@interface AVSpeechSynthesisProviderAudioUnit : AUAudioUnit
/// The voices it offers.
@property (nonatomic, strong) NSArray<AVSpeechSynthesisProviderVoice *> * _Nonnull speechVoices;
/// What is told where words begin.
@property (copy, nonatomic, nullable) AVSpeechSynthesisProviderOutputBlock speechSynthesisOutputMetadataBlock;
/// Speaks a text. It is up to the class that inherits.
- (void)synthesizeSpeechRequest:(nonnull AVSpeechSynthesisProviderRequest *)speechRequest;
/// Stops. It is up to the class that inherits.
- (void)cancelSpeechRequest;
@end

#ifdef __cplusplus
}
#endif
