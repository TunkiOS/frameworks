#pragma once
#include <os/availability.h>
#import <MediaPlayer/MediaPlayerDefines.h>
#import <Foundation/Foundation.h>
#import <MediaPlayer/AVFoundation+MPNowPlayingInfoLanguageOptionAdditions.h>

#ifdef __cplusplus
extern "C" {
#endif

/// It is the program itself.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPLanguageOptionCharacteristicIsMainProgramContent API_AVAILABLE(ios(9.0), macos(10.12.2), watchos(5.0));
/// It is something besides the program.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPLanguageOptionCharacteristicIsAuxiliaryContent API_AVAILABLE(ios(9.0), macos(10.12.2), watchos(5.0));
/// It has only the subtitles that everyone needs.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPLanguageOptionCharacteristicContainsOnlyForcedSubtitles API_AVAILABLE(ios(9.0), macos(10.12.2), watchos(5.0));
/// It has what people say as text.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPLanguageOptionCharacteristicTranscribesSpokenDialog API_AVAILABLE(ios(9.0), macos(10.12.2), watchos(5.0));
/// It has music and sounds as text.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPLanguageOptionCharacteristicDescribesMusicAndSound API_AVAILABLE(ios(9.0), macos(10.12.2), watchos(5.0));
/// Its text is easy to read.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPLanguageOptionCharacteristicEasyToRead API_AVAILABLE(ios(9.0), macos(10.12.2), watchos(5.0));
/// It tells what can be seen.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPLanguageOptionCharacteristicDescribesVideo API_AVAILABLE(ios(9.0), macos(10.12.2), watchos(5.0));
/// It is translated.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPLanguageOptionCharacteristicLanguageTranslation API_AVAILABLE(ios(9.0), macos(10.12.2), watchos(5.0));
/// It is translated by other voices.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPLanguageOptionCharacteristicDubbedTranslation API_AVAILABLE(ios(9.0), macos(10.12.2), watchos(5.0));
/// It is translated by a voice over the others.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPLanguageOptionCharacteristicVoiceOverTranslation API_AVAILABLE(ios(9.0), macos(10.12.2), watchos(5.0));
enum __attribute__((enum_extensibility(open))) MPNowPlayingInfoLanguageOptionType : NSUInteger;
typedef enum MPNowPlayingInfoLanguageOptionType MPNowPlayingInfoLanguageOptionType;

/// What a language is for.
enum API_AVAILABLE(ios(9.0), macos(10.12.2), watchos(5.0)) __attribute__((visibility("default"))) MPNowPlayingInfoLanguageOptionType : NSUInteger {
    /// To listen to.
    MPNowPlayingInfoLanguageOptionTypeAudible,
    /// To read.
    MPNowPlayingInfoLanguageOptionTypeLegible
};

/// A language to listen to or to read.
API_AVAILABLE(ios(9.0), tvos(9.0), macos(10.12.2), watchos(5.0)) __attribute__((visibility("default")))
@interface MPNowPlayingInfoLanguageOption : NSObject
/// Makes one from its parts.
- (nonnull instancetype)initWithType:(MPNowPlayingInfoLanguageOptionType)languageOptionType languageTag:(nonnull NSString *)languageTag characteristics:(nullable NSArray<NSString *> *)languageOptionCharacteristics displayName:(nonnull NSString *)displayName identifier:(nonnull NSString *)identifier;
/// Whether it stands for the subtitles that fit best.
- (BOOL)isAutomaticLegibleLanguageOption;
/// Whether it stands for the sound that fits best.
- (BOOL)isAutomaticAudibleLanguageOption;
/// What it is for.
@property (readonly, nonatomic) MPNowPlayingInfoLanguageOptionType languageOptionType;
/// The language, as a BCP 47 tag.
@property (readonly, nonatomic, nullable) NSString *languageTag;
/// What is in it.
@property (readonly, nonatomic, nullable) NSArray<NSString *> *languageOptionCharacteristics;
/// Its name for people.
@property (readonly, nonatomic, nullable) NSString *displayName;
/// What tells it from others.
@property (readonly, nonatomic, nullable) NSString *identifier;
@end

/// Languages of which one can be used.
API_AVAILABLE(ios(9.0), tvos(9.0), macos(10.12.2), watchos(5.0)) __attribute__((visibility("default")))
@interface MPNowPlayingInfoLanguageOptionGroup : NSObject
/// Makes a group.
- (nonnull instancetype)initWithLanguageOptions:(nonnull NSArray<MPNowPlayingInfoLanguageOption *> *)languageOptions defaultLanguageOption:(nullable MPNowPlayingInfoLanguageOption *)defaultLanguageOption allowEmptySelection:(BOOL)allowEmptySelection;
/// The languages.
@property (readonly, nonatomic) NSArray<MPNowPlayingInfoLanguageOption *> * _Nonnull languageOptions;
/// The usual one.
@property (readonly, nonatomic, nullable) MPNowPlayingInfoLanguageOption *defaultLanguageOption;
/// Whether there can be none.
@property (readonly, nonatomic) BOOL allowEmptySelection;
@end

#ifdef __cplusplus
}
#endif
