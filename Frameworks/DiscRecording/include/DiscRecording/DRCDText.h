#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreServices/CoreServices.h>
#import <DiscRecording/DRCoreCDText.h>
#import <AvailabilityMacros.h>

@class DRCDTextBlock;

#ifdef __cplusplus
extern "C" {
#endif

enum {
    DRCDTextEncodingISOLatin1Modified = NSISOLatin1StringEncoding,
    DRCDTextEncodingASCII = NSASCIIStringEncoding
};

enum {
    DRCDTextGenreCodeUnknown = 1,
    DRCDTextGenreCodeAdultContemporary = 2,
    DRCDTextGenreCodeAlternativeRock = 3,
    DRCDTextGenreCodeChildrens = 4,
    DRCDTextGenreCodeClassical = 5,
    DRCDTextGenreCodeContemporaryChristian = 6,
    DRCDTextGenreCodeCountry = 7,
    DRCDTextGenreCodeDance = 8,
    DRCDTextGenreCodeEasyListening = 9,
    DRCDTextGenreCodeErotic = 10,
    DRCDTextGenreCodeFolk = 11,
    DRCDTextGenreCodeGospel = 12,
    DRCDTextGenreCodeHipHop = 13,
    DRCDTextGenreCodeJazz = 14,
    DRCDTextGenreCodeLatin = 15,
    DRCDTextGenreCodeMusical = 16,
    DRCDTextGenreCodeNewAge = 17,
    DRCDTextGenreCodeOpera = 18,
    DRCDTextGenreCodeOperetta = 19,
    DRCDTextGenreCodePop = 20,
    DRCDTextGenreCodeRap = 21,
    DRCDTextGenreCodeReggae = 22,
    DRCDTextGenreCodeRock = 23,
    DRCDTextGenreCodeRhythmAndBlues = 24,
    DRCDTextGenreCodeSoundEffects = 25,
    DRCDTextGenreCodeSoundtrack = 26,
    DRCDTextGenreCodeSpokenWord = 27,
    DRCDTextGenreCodeWorldMusic = 28
};

@interface DRCDTextBlock : NSObject {
@private
    void *_ref;
}
+ (NSArray *)arrayOfCDTextBlocksFromPacks:(NSData *)packs;
+ (DRCDTextBlock *)cdTextBlockWithLanguage:(NSString *)lang encoding:(NSStringEncoding)enc;
- (id)initWithLanguage:(NSString *)lang encoding:(NSStringEncoding)enc;
- (NSDictionary *)properties;
- (void)setProperties:(NSDictionary *)properties;
- (NSArray *)trackDictionaries;
- (void)setTrackDictionaries:(NSArray *)tracks;
- (id)objectForKey:(NSString *)key ofTrack:(NSUInteger)trackIndex;
- (void)setObject:(id)value forKey:(NSString *)key ofTrack:(NSUInteger)trackIndex;
- (NSUInteger)flatten;
@end

@interface DRCDTextBlock(PropertyConvenienceMethods)
- (NSString *)language;
- (NSStringEncoding)encoding;
@end

extern NSString *const DRCDTextLanguageKey API_AVAILABLE(macos(10.4));
extern NSString *const DRCDTextCharacterCodeKey API_AVAILABLE(macos(10.4));
extern NSString *const DRCDTextNSStringEncodingKey API_AVAILABLE(macos(10.4));
extern NSString *const DRCDTextCopyrightAssertedForSpecialMessagesKey API_AVAILABLE(macos(10.4));
extern NSString *const DRCDTextCopyrightAssertedForNamesKey API_AVAILABLE(macos(10.4));
extern NSString *const DRCDTextCopyrightAssertedForTitlesKey API_AVAILABLE(macos(10.4));
extern NSString *const DRCDTextTitleKey API_AVAILABLE(macos(10.4));
extern NSString *const DRCDTextPerformerKey API_AVAILABLE(macos(10.4));
extern NSString *const DRCDTextSongwriterKey API_AVAILABLE(macos(10.4));
extern NSString *const DRCDTextComposerKey API_AVAILABLE(macos(10.4));
extern NSString *const DRCDTextArrangerKey API_AVAILABLE(macos(10.4));
extern NSString *const DRCDTextSpecialMessageKey API_AVAILABLE(macos(10.4));
extern NSString *const DRCDTextDiscIdentKey API_AVAILABLE(macos(10.4));
extern NSString *const DRCDTextGenreKey API_AVAILABLE(macos(10.4));
extern NSString *const DRCDTextGenreCodeKey API_AVAILABLE(macos(10.4));
extern NSString *const DRCDTextClosedKey API_AVAILABLE(macos(10.4));
extern NSString *const DRCDTextMCNISRCKey API_AVAILABLE(macos(10.4));
extern NSString *const DRCDTextTOCKey API_AVAILABLE(macos(10.4));
extern NSString *const DRCDTextTOC2Key API_AVAILABLE(macos(10.4));
extern NSString *const DRCDTextSizeKey API_AVAILABLE(macos(10.4));

#ifdef __cplusplus
}
#endif
