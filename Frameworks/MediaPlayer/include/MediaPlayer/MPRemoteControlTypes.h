#pragma once
#include <os/availability.h>
#import <MediaPlayer/MediaPlayerDefines.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MPShuffleType : NSInteger;
typedef enum MPShuffleType MPShuffleType;

/// What is played in a random order.
enum API_AVAILABLE(ios(3.0), macos(10.12.2), watchos(5.0)) __attribute__((visibility("default"))) MPShuffleType : NSInteger {
    /// Nothing.
    MPShuffleTypeOff,
    /// Songs.
    MPShuffleTypeItems,
    /// Albums and the like, each in its own order.
    MPShuffleTypeCollections
};
enum __attribute__((enum_extensibility(open))) MPRepeatType : NSInteger;
typedef enum MPRepeatType MPRepeatType;

/// What is played again.
enum API_AVAILABLE(ios(3.0), macos(10.12.2), watchos(5.0)) __attribute__((visibility("default"))) MPRepeatType : NSInteger {
    /// Nothing.
    MPRepeatTypeOff,
    /// The song.
    MPRepeatTypeOne,
    /// Everything.
    MPRepeatTypeAll
};
enum __attribute__((enum_extensibility(open))) MPChangeLanguageOptionSetting : NSInteger;
typedef enum MPChangeLanguageOptionSetting MPChangeLanguageOptionSetting;

/// For how long a language is used.
enum API_AVAILABLE(ios(9.3), macos(10.12.2), watchos(5.0)) __attribute__((visibility("default"))) MPChangeLanguageOptionSetting : NSInteger {
    /// Not at all.
    MPChangeLanguageOptionSettingNone,
    /// For what plays now.
    MPChangeLanguageOptionSettingNowPlayingItemOnly,
    /// From now on.
    MPChangeLanguageOptionSettingPermanent
};

#ifdef __cplusplus
}
#endif
