#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@protocol INSpeakable;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INVocabularyStringType : NSInteger;
typedef enum INVocabularyStringType INVocabularyStringType;

enum API_AVAILABLE(ios(10.0), watchos(6.0), tvos(14.0)) API_UNAVAILABLE(macos) INVocabularyStringType : NSInteger {
    INVocabularyStringTypeContactName = 1,
    INVocabularyStringTypeContactGroupName,
    INVocabularyStringTypePhotoTag = 100,
    INVocabularyStringTypePhotoAlbumName,
    INVocabularyStringTypeWorkoutActivityName = 200,
    INVocabularyStringTypeCarProfileName = 300,
    INVocabularyStringTypeCarName API_AVAILABLE(ios(10.3), watchos(6.0)),
    INVocabularyStringTypePaymentsOrganizationName API_AVAILABLE(ios(10.3), watchos(6.0)) = 400,
    INVocabularyStringTypePaymentsAccountNickname API_AVAILABLE(ios(10.3), watchos(6.0)),
    INVocabularyStringTypeNotebookItemTitle API_AVAILABLE(ios(11.0), watchos(6.0)) = 500,
    INVocabularyStringTypeNotebookItemGroupName API_AVAILABLE(ios(11.0), watchos(6.0)),
    INVocabularyStringTypeMediaPlaylistTitle API_AVAILABLE(ios(13.0), watchos(6.0)) = 700,
    INVocabularyStringTypeMediaMusicArtistName API_AVAILABLE(ios(13.0), watchos(6.0)),
    INVocabularyStringTypeMediaAudiobookTitle API_AVAILABLE(ios(13.0), watchos(6.0)),
    INVocabularyStringTypeMediaAudiobookAuthorName API_AVAILABLE(ios(13.0), watchos(6.0)),
    INVocabularyStringTypeMediaShowTitle API_AVAILABLE(ios(13.0), watchos(6.0))
};

API_AVAILABLE(ios(10.0), watchos(6.0), tvos(14.0)) API_UNAVAILABLE(macos)
@interface INVocabulary : NSObject
+ (nonnull instancetype)sharedVocabulary;
- (void)setVocabularyStrings:(nonnull NSOrderedSet<NSString *> *)vocabulary ofType:(INVocabularyStringType)type;
- (void)setVocabulary:(nonnull NSOrderedSet<id<INSpeakable>> *)vocabulary ofType:(INVocabularyStringType)type API_AVAILABLE(ios(11.0), watchos(6.0));
- (void)removeAllVocabularyStrings;
@end

#ifdef __cplusplus
}
#endif
