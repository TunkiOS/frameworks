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

/// Where speech may stop.
enum API_AVAILABLE(macos(10.14)) AVSpeechBoundary : NSInteger {
    /// At once.
    AVSpeechBoundaryImmediate,
    /// After the word.
    AVSpeechBoundaryWord
};
enum __attribute__((enum_extensibility(open))) AVSpeechSynthesisVoiceQuality : NSInteger;
typedef enum AVSpeechSynthesisVoiceQuality AVSpeechSynthesisVoiceQuality;

/// How good a voice is.
enum API_AVAILABLE(macos(10.14)) AVSpeechSynthesisVoiceQuality : NSInteger {
    /// As it comes with the system.
    AVSpeechSynthesisVoiceQualityDefault = 1,
    /// Better.
    AVSpeechSynthesisVoiceQualityEnhanced,
    /// The best.
    AVSpeechSynthesisVoiceQualityPremium API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0), watchos(9.0))
};
enum __attribute__((enum_extensibility(open))) AVSpeechSynthesisVoiceGender : NSInteger;
typedef enum AVSpeechSynthesisVoiceGender AVSpeechSynthesisVoiceGender;

/// What a voice sounds like.
enum API_AVAILABLE(macos(10.15)) AVSpeechSynthesisVoiceGender : NSInteger {
    /// It isn't said.
    AVSpeechSynthesisVoiceGenderUnspecified,
    /// Male.
    AVSpeechSynthesisVoiceGenderMale,
    /// Female.
    AVSpeechSynthesisVoiceGenderFemale
};
enum __attribute__((enum_extensibility(open))) AVSpeechSynthesisMarkerMark : NSInteger;
typedef enum AVSpeechSynthesisMarkerMark AVSpeechSynthesisMarkerMark;

/// What begins at a marker.
enum API_AVAILABLE(macos(13.0)) __attribute__((swift_name("AVSpeechSynthesisMarker.Mark"))) AVSpeechSynthesisMarkerMark : NSInteger {
    /// A sound of a word.
    AVSpeechSynthesisMarkerMarkPhoneme,
    /// A word.
    AVSpeechSynthesisMarkerMarkWord,
    /// A sentence.
    AVSpeechSynthesisMarkerMarkSentence,
    /// A paragraph.
    AVSpeechSynthesisMarkerMarkParagraph,
    /// What the text marked itself.
    AVSpeechSynthesisMarkerMarkBookmark
};
/// The slowest speech.
extern const float AVSpeechUtteranceMinimumSpeechRate API_AVAILABLE(ios(7.0), watchos(1.0), tvos(7.0), macos(10.14));
/// The fastest speech.
extern const float AVSpeechUtteranceMaximumSpeechRate API_AVAILABLE(ios(7.0), watchos(1.0), tvos(7.0), macos(10.14));
/// Speech as usual.
extern const float AVSpeechUtteranceDefaultSpeechRate API_AVAILABLE(ios(7.0), watchos(1.0), tvos(7.0), macos(10.14));
/// The identifier of the voice Alex, which isn't among those here.
extern NSString *const _Nonnull AVSpeechSynthesisVoiceIdentifierAlex API_AVAILABLE(ios(9.0), watchos(2.0), tvos(9.0), macos(10.14));
/// How a part of an attributed text is pronounced, in the letters of the IPA.
extern NSString *const _Nonnull AVSpeechSynthesisIPANotationAttribute API_AVAILABLE(ios(10.0), watchos(3.0), tvos(10.0), macos(10.14));
/// Gets speech piece by piece, and at last a buffer without frames.
typedef void (^AVSpeechSynthesizerBufferCallback)(AVAudioBuffer * _Nonnull) __attribute__((swift_name("AVSpeechSynthesizer.BufferCallback")));
/// Gets where words and the like begin in that speech.
typedef void (^AVSpeechSynthesizerMarkerCallback)(NSArray<AVSpeechSynthesisMarker *> * _Nonnull) __attribute__((swift_name("AVSpeechSynthesizer.MarkerCallback"))) API_AVAILABLE(ios(16.0), macos(13.0), watchos(9.0), tvos(16.0));
enum __attribute__((enum_extensibility(open))) AVSpeechSynthesisPersonalVoiceAuthorizationStatus : NSUInteger;
typedef enum AVSpeechSynthesisPersonalVoiceAuthorizationStatus AVSpeechSynthesisPersonalVoiceAuthorizationStatus;

/// Whether the program may use the voices that people made of their own.
enum __attribute__((swift_name("AVSpeechSynthesizer.PersonalVoiceAuthorizationStatus"))) API_AVAILABLE(ios(17.0), tvos(17.0), watchos(10.0), macos(14.0)) AVSpeechSynthesisPersonalVoiceAuthorizationStatus : NSUInteger {
    /// Nobody was asked yet.
    AVSpeechSynthesisPersonalVoiceAuthorizationStatusNotDetermined,
    /// It was refused.
    AVSpeechSynthesisPersonalVoiceAuthorizationStatusDenied,
    /// There are no such voices here.
    AVSpeechSynthesisPersonalVoiceAuthorizationStatusUnsupported,
    /// It may.
    AVSpeechSynthesisPersonalVoiceAuthorizationStatusAuthorized
};
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) AVSpeechSynthesisVoiceTraits : NSUInteger;
typedef enum AVSpeechSynthesisVoiceTraits AVSpeechSynthesisVoiceTraits;

/// What is special about a voice.
enum __attribute__((swift_name("AVSpeechSynthesisVoice.Traits"))) API_AVAILABLE(ios(17.0), tvos(17.0), watchos(10.0), macos(14.0)) AVSpeechSynthesisVoiceTraits : NSUInteger {
    /// Nothing.
    AVSpeechSynthesisVoiceTraitNone = 0,
    /// It is for fun.
    AVSpeechSynthesisVoiceTraitIsNoveltyVoice = 1 << 0,
    /// Somebody made it of their own.
    AVSpeechSynthesisVoiceTraitIsPersonalVoice = 1 << 1
};
/// Sent when there are other voices than before.
__attribute__((swift_name("AVSpeechSynthesizer.availableVoicesDidChangeNotification"))) extern NSNotificationName _Nonnull AVSpeechSynthesisAvailableVoicesDidChangeNotification API_AVAILABLE(ios(17.0), tvos(17.0), watchos(10.0), macos(14.0));
@protocol AVSpeechSynthesizerDelegate;

/// A voice for a language.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.14))
@interface AVSpeechSynthesisVoice : NSObject <NSSecureCoding>
/// The voices there are.
+ (nonnull NSArray<AVSpeechSynthesisVoice *> *)speechVoices;
/// The language and region of the user, such as en-US.
+ (nonnull NSString *)currentLanguageCode;
/// A voice for a language, or for that of the user; nil if there is none.
+ (nullable AVSpeechSynthesisVoice *)voiceWithLanguage:(nullable NSString *)languageCode;
/// The voice with an identifier; nil if there is none.
+ (nullable AVSpeechSynthesisVoice *)voiceWithIdentifier:(nonnull NSString *)identifier API_AVAILABLE(ios(9.0), watchos(2.0), tvos(9.0), macos(10.14));
/// Its language and region, such as en-US.
@property (readonly, nonatomic) NSString * _Nonnull language;
/// A name for programs.
@property (readonly, nonatomic) NSString * _Nonnull identifier API_AVAILABLE(ios(9.0), macos(10.14), tvos(9.0), watchos(2.0));
/// What it is called.
@property (readonly, nonatomic) NSString * _Nonnull name API_AVAILABLE(ios(9.0), macos(10.14), tvos(9.0), watchos(2.0));
/// How good it is.
@property (readonly, nonatomic) AVSpeechSynthesisVoiceQuality quality API_AVAILABLE(ios(9.0), macos(10.14), tvos(9.0), watchos(2.0));
/// What it sounds like.
@property (readonly, nonatomic) AVSpeechSynthesisVoiceGender gender API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
/// The settings for a file with its speech.
@property (readonly, nonatomic) NSDictionary<NSString *,id> * _Nonnull audioFileSettings API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
/// What is special about it.
@property (readonly, nonatomic) AVSpeechSynthesisVoiceTraits voiceTraits API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0));
@end

/// A text to be spoken, and how.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.14))
@interface AVSpeechUtterance : NSObject <NSCopying, NSSecureCoding>
/// Makes one for a text.
+ (nonnull instancetype)speechUtteranceWithString:(nonnull NSString *)string;
/// Makes one for a text that can say how parts are pronounced.
+ (nonnull instancetype)speechUtteranceWithAttributedString:(nonnull NSAttributedString *)string API_AVAILABLE(ios(10.0), watchos(3.0), tvos(10.0), macos(10.14));
/// Makes one for a text in SSML; nil if it isn't well formed.
+ (nullable instancetype)speechUtteranceWithSSMLRepresentation:(nonnull NSString *)string API_AVAILABLE(ios(16.0), macos(13.0), watchos(9.0), tvos(16.0));
/// Makes one for a text.
- (nonnull instancetype)initWithString:(nonnull NSString *)string;
/// Makes one for a text that can say how parts are pronounced.
- (nonnull instancetype)initWithAttributedString:(nonnull NSAttributedString *)string API_AVAILABLE(ios(10.0), watchos(3.0), tvos(10.0), macos(10.14));
/// Makes one for a text in SSML; nil if it isn't well formed.
- (nullable instancetype)initWithSSMLRepresentation:(nonnull NSString *)string API_AVAILABLE(ios(16.0), macos(13.0), watchos(9.0), tvos(16.0));
/// The voice; nil for that of the user's language.
@property (retain, nonatomic, nullable) AVSpeechSynthesisVoice *voice;
/// The text.
@property (readonly, nonatomic) NSString * _Nonnull speechString;
/// The text with its attributes, if it was made with them.
@property (readonly, nonatomic) NSAttributedString * _Nonnull attributedSpeechString API_AVAILABLE(ios(10.0), macos(10.14), tvos(10.0), watchos(3.0));
/// How fast it is spoken.
@property (nonatomic) float rate;
/// How high the voice is; 1 is as usual.
@property (nonatomic) float pitchMultiplier;
/// How loud it is, from 0 to 1.
@property (nonatomic) float volume;
/// Whether the user's settings for having the screen read come first.
@property (nonatomic) BOOL prefersAssistiveTechnologySettings API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0), watchos(7.0));
/// The seconds to wait before it.
@property (nonatomic) NSTimeInterval preUtteranceDelay;
/// The seconds to wait after it.
@property (nonatomic) NSTimeInterval postUtteranceDelay;
@end

/// Speaks texts, one after the other. Nothing here can speak: it takes the time, tells its delegate, and is silent.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.14))
@interface AVSpeechSynthesizer : NSObject
/// Who is told how it goes.
@property (nonatomic, weak, nullable) id<AVSpeechSynthesizerDelegate> delegate;
/// Whether there is something it speaks or is going to.
@property (readonly, getter=isSpeaking, nonatomic) BOOL speaking;
/// Whether it was paused.
@property (readonly, getter=isPaused, nonatomic) BOOL paused;
/// Speaks a text after those before it.
- (void)speakUtterance:(nonnull AVSpeechUtterance *)utterance;
/// Hands speech to a block instead of playing it. It is silence here.
- (void)writeUtterance:(nonnull AVSpeechUtterance *)utterance toBufferCallback:(nonnull AVSpeechSynthesizerBufferCallback)bufferCallback API_AVAILABLE(ios(13.0), watchos(6.0), tvos(13.0), macos(10.15));
/// The same, with another block for where words begin.
- (void)writeUtterance:(nonnull AVSpeechUtterance *)utterance toBufferCallback:(nonnull AVSpeechSynthesizerBufferCallback)bufferCallback toMarkerCallback:(nonnull AVSpeechSynthesizerMarkerCallback)markerCallback API_AVAILABLE(ios(16.0), macos(13.0), watchos(9.0), tvos(16.0));
/// Stops and drops all texts. No if there was none.
- (BOOL)stopSpeakingAtBoundary:(AVSpeechBoundary)boundary;
/// Pauses. No if it didn't speak.
- (BOOL)pauseSpeakingAtBoundary:(AVSpeechBoundary)boundary;
/// Goes on. No if it wasn't paused.
- (BOOL)continueSpeaking;
/// The channels of the device that are used. It is kept, and changes nothing here.
@property (retain, nonatomic, nullable) NSArray<AVAudioSessionChannelDescription *> *outputChannels API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0)) API_UNAVAILABLE(macos);
/// Whether it uses the session of the program. It is kept, and changes nothing here.
@property (assign, nonatomic) BOOL usesApplicationAudioSession API_AVAILABLE(ios(13.0), macCatalyst(14.0), tvos(13.0), watchos(6.0)) API_UNAVAILABLE(macos);
/// Whether others hear it in a call. It is kept, and changes nothing here.
@property (assign, nonatomic) BOOL mixToTelephonyUplink API_AVAILABLE(ios(13.0), watchos(6.0)) API_UNAVAILABLE(macos, tvos);
/// Asks to use the voices that people made of their own. There are none here.
+ (void)requestPersonalVoiceAuthorizationWithCompletionHandler:(nonnull void (^)(AVSpeechSynthesisPersonalVoiceAuthorizationStatus))handler API_AVAILABLE(ios(17.0), tvos(17.0), watchos(10.0), macos(14.0));
/// Whether the program may use them.
@property (readonly, nonatomic, class) AVSpeechSynthesisPersonalVoiceAuthorizationStatus personalVoiceAuthorizationStatus API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0));
@end

/// What a synthesizer tells.
@protocol AVSpeechSynthesizerDelegate <NSObject>
@optional
/// It began a text.
- (void)speechSynthesizer:(nonnull AVSpeechSynthesizer *)synthesizer didStartSpeechUtterance:(nonnull AVSpeechUtterance *)utterance API_AVAILABLE(ios(7.0), watchos(1.0), tvos(7.0), macos(10.14));
/// It came to the end of a text.
- (void)speechSynthesizer:(nonnull AVSpeechSynthesizer *)synthesizer didFinishSpeechUtterance:(nonnull AVSpeechUtterance *)utterance API_AVAILABLE(ios(7.0), watchos(1.0), tvos(7.0), macos(10.14));
/// It was paused.
- (void)speechSynthesizer:(nonnull AVSpeechSynthesizer *)synthesizer didPauseSpeechUtterance:(nonnull AVSpeechUtterance *)utterance API_AVAILABLE(ios(7.0), watchos(1.0), tvos(7.0), macos(10.14));
/// It goes on.
- (void)speechSynthesizer:(nonnull AVSpeechSynthesizer *)synthesizer didContinueSpeechUtterance:(nonnull AVSpeechUtterance *)utterance API_AVAILABLE(ios(7.0), watchos(1.0), tvos(7.0), macos(10.14));
/// A text was dropped.
- (void)speechSynthesizer:(nonnull AVSpeechSynthesizer *)synthesizer didCancelSpeechUtterance:(nonnull AVSpeechUtterance *)utterance API_AVAILABLE(ios(7.0), watchos(1.0), tvos(7.0), macos(10.14));
/// A word is next.
- (void)speechSynthesizer:(nonnull AVSpeechSynthesizer *)synthesizer willSpeakRangeOfSpeechString:(NSRange)characterRange utterance:(nonnull AVSpeechUtterance *)utterance API_AVAILABLE(ios(7.0), watchos(1.0), tvos(7.0), macos(10.14));
/// Something is next that a marker stands for.
- (void)speechSynthesizer:(nonnull AVSpeechSynthesizer *)synthesizer willSpeakMarker:(nonnull AVSpeechSynthesisMarker *)marker utterance:(nonnull AVSpeechUtterance *)utterance API_AVAILABLE(ios(17.0), watchos(10.0), tvos(17.0), macos(14.0));
@end

/// Where something begins in speech.
API_AVAILABLE(ios(16.0), macos(13.0), watchos(9.0), tvos(16.0))
@interface AVSpeechSynthesisMarker : NSObject <NSSecureCoding, NSCopying>
/// What begins.
@property (assign, nonatomic) AVSpeechSynthesisMarkerMark mark;
/// Where, in bytes of the samples.
@property (assign, nonatomic) NSUInteger byteSampleOffset;
/// Where it is in the text.
@property (assign, nonatomic) NSRange textRange;
/// What the text called it.
@property (nonnull, copy, nonatomic) NSString *bookmarkName API_AVAILABLE(macos(14.0));
/// The sound.
@property (nonnull, copy, nonatomic) NSString *phoneme API_AVAILABLE(macos(14.0));
/// Makes a marker for a part of the text.
- (nonnull instancetype)initWithMarkerType:(AVSpeechSynthesisMarkerMark)type forTextRange:(NSRange)range atByteSampleOffset:(NSUInteger)byteSampleOffset;
/// Makes one for a word.
- (nonnull instancetype)initWithWordRange:(NSRange)range atByteSampleOffset:(NSInteger)byteSampleOffset API_AVAILABLE(macos(14.0));
/// Makes one for a sentence.
- (nonnull instancetype)initWithSentenceRange:(NSRange)range atByteSampleOffset:(NSInteger)byteSampleOffset API_AVAILABLE(macos(14.0));
/// Makes one for a paragraph.
- (nonnull instancetype)initWithParagraphRange:(NSRange)range atByteSampleOffset:(NSInteger)byteSampleOffset API_AVAILABLE(macos(14.0));
/// Makes one for a sound.
- (nonnull instancetype)initWithPhonemeString:(nonnull NSString *)phoneme atByteSampleOffset:(NSInteger)byteSampleOffset API_AVAILABLE(macos(14.0));
/// Makes one for what the text marked itself.
- (nonnull instancetype)initWithBookmarkName:(nonnull NSString *)mark atByteSampleOffset:(NSInteger)byteSampleOffset API_AVAILABLE(macos(14.0));
@end

#ifdef __cplusplus
}
#endif
