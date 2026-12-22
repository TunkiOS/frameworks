#pragma once
#include <os/availability.h>
#import <MediaPlayer/MediaPlayerDefines.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MPShuffleType : NSInteger;
typedef enum MPShuffleType MPShuffleType;

enum API_AVAILABLE(ios(3.0), macos(10.12.2), watchos(5.0)) __attribute__((visibility("default"))) MPShuffleType : NSInteger {
    MPShuffleTypeOff,
    MPShuffleTypeItems,
    MPShuffleTypeCollections
};
enum __attribute__((enum_extensibility(open))) MPRepeatType : NSInteger;
typedef enum MPRepeatType MPRepeatType;

enum API_AVAILABLE(ios(3.0), macos(10.12.2), watchos(5.0)) __attribute__((visibility("default"))) MPRepeatType : NSInteger {
    MPRepeatTypeOff,
    MPRepeatTypeOne,
    MPRepeatTypeAll
};
enum __attribute__((enum_extensibility(open))) MPChangeLanguageOptionSetting : NSInteger;
typedef enum MPChangeLanguageOptionSetting MPChangeLanguageOptionSetting;

enum API_AVAILABLE(ios(9.3), macos(10.12.2), watchos(5.0)) __attribute__((visibility("default"))) MPChangeLanguageOptionSetting : NSInteger {
    MPChangeLanguageOptionSettingNone,
    MPChangeLanguageOptionSettingNowPlayingItemOnly,
    MPChangeLanguageOptionSettingPermanent
};

#ifdef __cplusplus
}
#endif
