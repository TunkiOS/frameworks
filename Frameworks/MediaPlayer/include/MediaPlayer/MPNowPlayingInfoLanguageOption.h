#pragma once
#include <os/availability.h>
#import <MediaPlayer/MediaPlayerDefines.h>
#import <Foundation/Foundation.h>
#import <MediaPlayer/AVFoundation+MPNowPlayingInfoLanguageOptionAdditions.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern NSString *const _Nonnull MPLanguageOptionCharacteristicIsMainProgramContent API_AVAILABLE(ios(9.0), macos(10.12.2), watchos(5.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPLanguageOptionCharacteristicIsAuxiliaryContent API_AVAILABLE(ios(9.0), macos(10.12.2), watchos(5.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPLanguageOptionCharacteristicContainsOnlyForcedSubtitles API_AVAILABLE(ios(9.0), macos(10.12.2), watchos(5.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPLanguageOptionCharacteristicTranscribesSpokenDialog API_AVAILABLE(ios(9.0), macos(10.12.2), watchos(5.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPLanguageOptionCharacteristicDescribesMusicAndSound API_AVAILABLE(ios(9.0), macos(10.12.2), watchos(5.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPLanguageOptionCharacteristicEasyToRead API_AVAILABLE(ios(9.0), macos(10.12.2), watchos(5.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPLanguageOptionCharacteristicDescribesVideo API_AVAILABLE(ios(9.0), macos(10.12.2), watchos(5.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPLanguageOptionCharacteristicLanguageTranslation API_AVAILABLE(ios(9.0), macos(10.12.2), watchos(5.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPLanguageOptionCharacteristicDubbedTranslation API_AVAILABLE(ios(9.0), macos(10.12.2), watchos(5.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPLanguageOptionCharacteristicVoiceOverTranslation API_AVAILABLE(ios(9.0), macos(10.12.2), watchos(5.0));
enum __attribute__((enum_extensibility(open))) MPNowPlayingInfoLanguageOptionType : NSUInteger;
typedef enum MPNowPlayingInfoLanguageOptionType MPNowPlayingInfoLanguageOptionType;

enum API_AVAILABLE(ios(9.0), macos(10.12.2), watchos(5.0)) __attribute__((visibility("default"))) MPNowPlayingInfoLanguageOptionType : NSUInteger {
    MPNowPlayingInfoLanguageOptionTypeAudible,
    MPNowPlayingInfoLanguageOptionTypeLegible
};

API_AVAILABLE(ios(9.0), tvos(9.0), macos(10.12.2), watchos(5.0)) __attribute__((visibility("default")))
@interface MPNowPlayingInfoLanguageOption : NSObject
- (nonnull instancetype)initWithType:(MPNowPlayingInfoLanguageOptionType)languageOptionType languageTag:(nonnull NSString *)languageTag characteristics:(nullable NSArray<NSString *> *)languageOptionCharacteristics displayName:(nonnull NSString *)displayName identifier:(nonnull NSString *)identifier;
- (BOOL)isAutomaticLegibleLanguageOption;
- (BOOL)isAutomaticAudibleLanguageOption;
@property (readonly, nonatomic) MPNowPlayingInfoLanguageOptionType languageOptionType;
@property (readonly, nonatomic, nullable) NSString *languageTag;
@property (readonly, nonatomic, nullable) NSArray<NSString *> *languageOptionCharacteristics;
@property (readonly, nonatomic, nullable) NSString *displayName;
@property (readonly, nonatomic, nullable) NSString *identifier;
@end

API_AVAILABLE(ios(9.0), tvos(9.0), macos(10.12.2), watchos(5.0)) __attribute__((visibility("default")))
@interface MPNowPlayingInfoLanguageOptionGroup : NSObject
- (nonnull instancetype)initWithLanguageOptions:(nonnull NSArray<MPNowPlayingInfoLanguageOption *> *)languageOptions defaultLanguageOption:(nullable MPNowPlayingInfoLanguageOption *)defaultLanguageOption allowEmptySelection:(BOOL)allowEmptySelection;
@property (readonly, nonatomic) NSArray<MPNowPlayingInfoLanguageOption *> * _Nonnull languageOptions;
@property (readonly, nonatomic, nullable) MPNowPlayingInfoLanguageOption *defaultLanguageOption;
@property (readonly, nonatomic) BOOL allowEmptySelection;
@end

#ifdef __cplusplus
}
#endif
