#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>

@protocol NSSpeechSynthesizerDelegate;

NS_ASSUME_NONNULL_BEGIN

/// Speaks text aloud, or into a sound file, in one of the system's voices.
@interface NSSpeechSynthesizer : NSObject

/// A synthesizer of a voice; nil takes the default voice.
- (nullable instancetype)initWithVoice:(nullable NSSpeechSynthesizerVoiceName)voice;
/// Starts speaking the text aloud; NO when it cannot.
- (BOOL)startSpeakingString:(NSString *)string;
/// Starts speaking the text into a sound file at the URL; NO when it cannot.
- (BOOL)startSpeakingString:(NSString *)string toURL:(NSURL *)url;
/// Whether the synthesizer is speaking.
@property (getter=isSpeaking, readonly) BOOL speaking;
/// Stops speaking at once.
- (void)stopSpeaking;
/// Stops speaking at once, at the end of a word or at the end of a sentence.
- (void)stopSpeakingAtBoundary:(NSSpeechBoundary)boundary;
/// Pauses at once, at the end of a word or at the end of a sentence.
- (void)pauseSpeakingAtBoundary:(NSSpeechBoundary)boundary;
/// Goes on speaking after a pause.
- (void)continueSpeaking;
/// The object told of the words spoken and of the end.
@property (nullable, weak) id<NSSpeechSynthesizerDelegate> delegate;
/// The voice spoken in.
- (nullable NSSpeechSynthesizerVoiceName)voice;
/// Changes the voice; nil goes back to the default one.
- (BOOL)setVoice:(nullable NSSpeechSynthesizerVoiceName)voice;
/// The speed, in words a minute.
@property float rate;
/// The loudness, from 0 to 1.
@property float volume;
/// Whether the speech feedback window is used.
@property BOOL usesFeedbackWindow;
/// Adds words and the way to say them.
- (void)addSpeechDictionary:(NSDictionary<NSSpeechDictionaryKey, id> *)speechDictionary;
/// The phonemes of the text; empty when they cannot be given.
- (NSString *)phonemesFromText:(NSString *)text NS_SWIFT_NAME(phonemes(from:));
/// A property of the speech channel.
- (nullable id)objectForProperty:(NSSpeechPropertyKey)property error:(NSError **)outError;
/// Sets a property of the speech channel.
- (BOOL)setObject:(nullable id)object forProperty:(NSSpeechPropertyKey)property error:(NSError **)outError;
/// Whether any synthesizer of the application is speaking.
@property (class, readonly, getter=isAnyApplicationSpeaking) BOOL anyApplicationSpeaking;
/// The voice of the user's language.
@property (class, readonly, copy) NSSpeechSynthesizerVoiceName defaultVoice;
/// The identifiers of every voice, by name.
@property (class, readonly, copy) NSArray<NSSpeechSynthesizerVoiceName> *availableVoices;
/// The name, language, gender and identifier of a voice.
+ (NSDictionary<NSVoiceAttributeKey, id> *)attributesForVoice:(NSSpeechSynthesizerVoiceName)voice;

@end

NS_ASSUME_NONNULL_END
