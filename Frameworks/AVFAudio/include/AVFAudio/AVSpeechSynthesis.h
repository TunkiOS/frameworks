#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class AVAudioSession;
@class AVAudioSessionChannelDescription;
@class AVAudioBuffer;
@class AVSpeechSynthesisMarker;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) AVSpeechBoundary : NSInteger;
typedef enum AVSpeechBoundary AVSpeechBoundary;

enum API_AVAILABLE(macos(10.14)) AVSpeechBoundary : NSInteger {
    AVSpeechBoundaryImmediate,
    AVSpeechBoundaryWord
};
enum __attribute__((enum_extensibility(open))) AVSpeechSynthesisVoiceQuality : NSInteger;
typedef enum AVSpeechSynthesisVoiceQuality AVSpeechSynthesisVoiceQuality;

enum API_AVAILABLE(macos(10.14)) AVSpeechSynthesisVoiceQuality : NSInteger {
    AVSpeechSynthesisVoiceQualityDefault = 1,
    AVSpeechSynthesisVoiceQualityEnhanced,
    AVSpeechSynthesisVoiceQualityPremium API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0), watchos(9.0))
};
enum __attribute__((enum_extensibility(open))) AVSpeechSynthesisVoiceGender : NSInteger;
typedef enum AVSpeechSynthesisVoiceGender AVSpeechSynthesisVoiceGender;

enum API_AVAILABLE(macos(10.15)) AVSpeechSynthesisVoiceGender : NSInteger {
    AVSpeechSynthesisVoiceGenderUnspecified,
    AVSpeechSynthesisVoiceGenderMale,
    AVSpeechSynthesisVoiceGenderFemale
};
enum __attribute__((enum_extensibility(open))) AVSpeechSynthesisMarkerMark : NSInteger;
typedef enum AVSpeechSynthesisMarkerMark AVSpeechSynthesisMarkerMark;

enum API_AVAILABLE(macos(13.0)) __attribute__((swift_name("AVSpeechSynthesisMarker.Mark"))) AVSpeechSynthesisMarkerMark : NSInteger {
    AVSpeechSynthesisMarkerMarkPhoneme,
    AVSpeechSynthesisMarkerMarkWord,
    AVSpeechSynthesisMarkerMarkSentence,
    AVSpeechSynthesisMarkerMarkParagraph,
    AVSpeechSynthesisMarkerMarkBookmark
};
extern const float AVSpeechUtteranceMinimumSpeechRate API_AVAILABLE(ios(7.0), watchos(1.0), tvos(7.0), macos(10.14));
extern const float AVSpeechUtteranceMaximumSpeechRate API_AVAILABLE(ios(7.0), watchos(1.0), tvos(7.0), macos(10.14));
extern const float AVSpeechUtteranceDefaultSpeechRate API_AVAILABLE(ios(7.0), watchos(1.0), tvos(7.0), macos(10.14));
extern NSString *const _Nonnull AVSpeechSynthesisVoiceIdentifierAlex API_AVAILABLE(ios(9.0), watchos(2.0), tvos(9.0), macos(10.14));
extern NSString *const _Nonnull AVSpeechSynthesisIPANotationAttribute API_AVAILABLE(ios(10.0), watchos(3.0), tvos(10.0), macos(10.14));
typedef void (^AVSpeechSynthesizerBufferCallback)(AVAudioBuffer * _Nonnull) __attribute__((swift_name("AVSpeechSynthesizer.BufferCallback")));
typedef void (^AVSpeechSynthesizerMarkerCallback)(NSArray<AVSpeechSynthesisMarker *> * _Nonnull) __attribute__((swift_name("AVSpeechSynthesizer.MarkerCallback"))) API_AVAILABLE(ios(16.0), macos(13.0), watchos(9.0), tvos(16.0));
enum __attribute__((enum_extensibility(open))) AVSpeechSynthesisPersonalVoiceAuthorizationStatus : NSUInteger;
typedef enum AVSpeechSynthesisPersonalVoiceAuthorizationStatus AVSpeechSynthesisPersonalVoiceAuthorizationStatus;

enum __attribute__((swift_name("AVSpeechSynthesizer.PersonalVoiceAuthorizationStatus"))) API_AVAILABLE(ios(17.0), tvos(17.0), watchos(10.0), macos(14.0)) AVSpeechSynthesisPersonalVoiceAuthorizationStatus : NSUInteger {
    AVSpeechSynthesisPersonalVoiceAuthorizationStatusNotDetermined,
    AVSpeechSynthesisPersonalVoiceAuthorizationStatusDenied,
    AVSpeechSynthesisPersonalVoiceAuthorizationStatusUnsupported,
    AVSpeechSynthesisPersonalVoiceAuthorizationStatusAuthorized
};
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) AVSpeechSynthesisVoiceTraits : NSUInteger;
typedef enum AVSpeechSynthesisVoiceTraits AVSpeechSynthesisVoiceTraits;

enum __attribute__((swift_name("AVSpeechSynthesisVoice.Traits"))) API_AVAILABLE(ios(17.0), tvos(17.0), watchos(10.0), macos(14.0)) AVSpeechSynthesisVoiceTraits : NSUInteger {
    AVSpeechSynthesisVoiceTraitNone = 0,
    AVSpeechSynthesisVoiceTraitIsNoveltyVoice = 1 << 0,
    AVSpeechSynthesisVoiceTraitIsPersonalVoice = 1 << 1
};
__attribute__((swift_name("AVSpeechSynthesizer.availableVoicesDidChangeNotification"))) extern NSNotificationName _Nonnull AVSpeechSynthesisAvailableVoicesDidChangeNotification API_AVAILABLE(ios(17.0), tvos(17.0), watchos(10.0), macos(14.0));
@protocol AVSpeechSynthesizerDelegate;

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.14))
@interface AVSpeechSynthesisVoice : NSObject <NSSecureCoding>
+ (nonnull NSArray<AVSpeechSynthesisVoice *> *)speechVoices;
+ (nonnull NSString *)currentLanguageCode;
+ (nullable AVSpeechSynthesisVoice *)voiceWithLanguage:(nullable NSString *)languageCode;
+ (nullable AVSpeechSynthesisVoice *)voiceWithIdentifier:(nonnull NSString *)identifier API_AVAILABLE(ios(9.0), watchos(2.0), tvos(9.0), macos(10.14));
@property (readonly, nonatomic) NSString * _Nonnull language;
@property (readonly, nonatomic) NSString * _Nonnull identifier API_AVAILABLE(ios(9.0), macos(10.14), tvos(9.0), watchos(2.0));
@property (readonly, nonatomic) NSString * _Nonnull name API_AVAILABLE(ios(9.0), macos(10.14), tvos(9.0), watchos(2.0));
@property (readonly, nonatomic) AVSpeechSynthesisVoiceQuality quality API_AVAILABLE(ios(9.0), macos(10.14), tvos(9.0), watchos(2.0));
@property (readonly, nonatomic) AVSpeechSynthesisVoiceGender gender API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
@property (readonly, nonatomic) NSDictionary<NSString *,id> * _Nonnull audioFileSettings API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
@property (readonly, nonatomic) AVSpeechSynthesisVoiceTraits voiceTraits API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0));
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.14))
@interface AVSpeechUtterance : NSObject <NSCopying, NSSecureCoding>
+ (nonnull instancetype)speechUtteranceWithString:(nonnull NSString *)string;
+ (nonnull instancetype)speechUtteranceWithAttributedString:(nonnull NSAttributedString *)string API_AVAILABLE(ios(10.0), watchos(3.0), tvos(10.0), macos(10.14));
+ (nullable instancetype)speechUtteranceWithSSMLRepresentation:(nonnull NSString *)string API_AVAILABLE(ios(16.0), macos(13.0), watchos(9.0), tvos(16.0));
- (nonnull instancetype)initWithString:(nonnull NSString *)string;
- (nonnull instancetype)initWithAttributedString:(nonnull NSAttributedString *)string API_AVAILABLE(ios(10.0), watchos(3.0), tvos(10.0), macos(10.14));
- (nullable instancetype)initWithSSMLRepresentation:(nonnull NSString *)string API_AVAILABLE(ios(16.0), macos(13.0), watchos(9.0), tvos(16.0));
@property (retain, nonatomic, nullable) AVSpeechSynthesisVoice *voice;
@property (readonly, nonatomic) NSString * _Nonnull speechString;
@property (readonly, nonatomic) NSAttributedString * _Nonnull attributedSpeechString API_AVAILABLE(ios(10.0), macos(10.14), tvos(10.0), watchos(3.0));
@property (nonatomic) float rate;
@property (nonatomic) float pitchMultiplier;
@property (nonatomic) float volume;
@property (nonatomic) BOOL prefersAssistiveTechnologySettings API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0), watchos(7.0));
@property (nonatomic) NSTimeInterval preUtteranceDelay;
@property (nonatomic) NSTimeInterval postUtteranceDelay;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.14))
@interface AVSpeechSynthesizer : NSObject
@property (nonatomic, weak, nullable) id<AVSpeechSynthesizerDelegate> delegate;
@property (readonly, getter=isSpeaking, nonatomic) BOOL speaking;
@property (readonly, getter=isPaused, nonatomic) BOOL paused;
- (void)speakUtterance:(nonnull AVSpeechUtterance *)utterance;
- (void)writeUtterance:(nonnull AVSpeechUtterance *)utterance toBufferCallback:(nonnull AVSpeechSynthesizerBufferCallback)bufferCallback API_AVAILABLE(ios(13.0), watchos(6.0), tvos(13.0), macos(10.15));
- (void)writeUtterance:(nonnull AVSpeechUtterance *)utterance toBufferCallback:(nonnull AVSpeechSynthesizerBufferCallback)bufferCallback toMarkerCallback:(nonnull AVSpeechSynthesizerMarkerCallback)markerCallback API_AVAILABLE(ios(16.0), macos(13.0), watchos(9.0), tvos(16.0));
- (BOOL)stopSpeakingAtBoundary:(AVSpeechBoundary)boundary;
- (BOOL)pauseSpeakingAtBoundary:(AVSpeechBoundary)boundary;
- (BOOL)continueSpeaking;
@property (retain, nonatomic, nullable) NSArray<AVAudioSessionChannelDescription *> *outputChannels API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0)) API_UNAVAILABLE(macos);
@property (assign, nonatomic) BOOL usesApplicationAudioSession API_AVAILABLE(ios(13.0), macCatalyst(14.0), tvos(13.0), watchos(6.0)) API_UNAVAILABLE(macos);
@property (assign, nonatomic) BOOL mixToTelephonyUplink API_AVAILABLE(ios(13.0), watchos(6.0)) API_UNAVAILABLE(macos, tvos);
+ (void)requestPersonalVoiceAuthorizationWithCompletionHandler:(nonnull void (^)(AVSpeechSynthesisPersonalVoiceAuthorizationStatus))handler API_AVAILABLE(ios(17.0), tvos(17.0), watchos(10.0), macos(14.0));
@property (readonly, nonatomic, class) AVSpeechSynthesisPersonalVoiceAuthorizationStatus personalVoiceAuthorizationStatus API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0));
@end

@protocol AVSpeechSynthesizerDelegate <NSObject>
@optional
- (void)speechSynthesizer:(nonnull AVSpeechSynthesizer *)synthesizer didStartSpeechUtterance:(nonnull AVSpeechUtterance *)utterance API_AVAILABLE(ios(7.0), watchos(1.0), tvos(7.0), macos(10.14));
- (void)speechSynthesizer:(nonnull AVSpeechSynthesizer *)synthesizer didFinishSpeechUtterance:(nonnull AVSpeechUtterance *)utterance API_AVAILABLE(ios(7.0), watchos(1.0), tvos(7.0), macos(10.14));
- (void)speechSynthesizer:(nonnull AVSpeechSynthesizer *)synthesizer didPauseSpeechUtterance:(nonnull AVSpeechUtterance *)utterance API_AVAILABLE(ios(7.0), watchos(1.0), tvos(7.0), macos(10.14));
- (void)speechSynthesizer:(nonnull AVSpeechSynthesizer *)synthesizer didContinueSpeechUtterance:(nonnull AVSpeechUtterance *)utterance API_AVAILABLE(ios(7.0), watchos(1.0), tvos(7.0), macos(10.14));
- (void)speechSynthesizer:(nonnull AVSpeechSynthesizer *)synthesizer didCancelSpeechUtterance:(nonnull AVSpeechUtterance *)utterance API_AVAILABLE(ios(7.0), watchos(1.0), tvos(7.0), macos(10.14));
- (void)speechSynthesizer:(nonnull AVSpeechSynthesizer *)synthesizer willSpeakRangeOfSpeechString:(NSRange)characterRange utterance:(nonnull AVSpeechUtterance *)utterance API_AVAILABLE(ios(7.0), watchos(1.0), tvos(7.0), macos(10.14));
- (void)speechSynthesizer:(nonnull AVSpeechSynthesizer *)synthesizer willSpeakMarker:(nonnull AVSpeechSynthesisMarker *)marker utterance:(nonnull AVSpeechUtterance *)utterance API_AVAILABLE(ios(17.0), watchos(10.0), tvos(17.0), macos(14.0));
@end

API_AVAILABLE(ios(16.0), macos(13.0), watchos(9.0), tvos(16.0))
@interface AVSpeechSynthesisMarker : NSObject <NSSecureCoding, NSCopying>
@property (assign, nonatomic) AVSpeechSynthesisMarkerMark mark;
@property (assign, nonatomic) NSUInteger byteSampleOffset;
@property (assign, nonatomic) NSRange textRange;
@property (copy, nonatomic) NSString *bookmarkName API_AVAILABLE(macos(14.0));
@property (copy, nonatomic) NSString *phoneme API_AVAILABLE(macos(14.0));
- (nonnull instancetype)initWithMarkerType:(AVSpeechSynthesisMarkerMark)type forTextRange:(NSRange)range atByteSampleOffset:(NSUInteger)byteSampleOffset;
- (nonnull instancetype)initWithWordRange:(NSRange)range atByteSampleOffset:(NSInteger)byteSampleOffset API_AVAILABLE(macos(14.0));
- (nonnull instancetype)initWithSentenceRange:(NSRange)range atByteSampleOffset:(NSInteger)byteSampleOffset API_AVAILABLE(macos(14.0));
- (nonnull instancetype)initWithParagraphRange:(NSRange)range atByteSampleOffset:(NSInteger)byteSampleOffset API_AVAILABLE(macos(14.0));
- (nonnull instancetype)initWithPhonemeString:(nonnull NSString *)phoneme atByteSampleOffset:(NSInteger)byteSampleOffset API_AVAILABLE(macos(14.0));
- (nonnull instancetype)initWithBookmarkName:(nonnull NSString *)mark atByteSampleOffset:(NSInteger)byteSampleOffset API_AVAILABLE(macos(14.0));
@end

#ifdef __cplusplus
}
#endif
