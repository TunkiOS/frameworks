#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@protocol INSpeakable;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INVocabularyStringType : NSInteger;
typedef enum INVocabularyStringType INVocabularyStringType;

/// What a word can be the name of.
enum API_AVAILABLE(ios(10.0), watchos(6.0), tvos(14.0)) API_UNAVAILABLE(macos) INVocabularyStringType : NSInteger {
    /// Contact name.
    INVocabularyStringTypeContactName = 1,
    /// Contact group name.
    INVocabularyStringTypeContactGroupName,
    /// Photo tag.
    INVocabularyStringTypePhotoTag = 100,
    /// Photo album name.
    INVocabularyStringTypePhotoAlbumName,
    /// Workout activity name.
    INVocabularyStringTypeWorkoutActivityName = 200,
    /// Car profile name.
    INVocabularyStringTypeCarProfileName = 300,
    /// Car name.
    INVocabularyStringTypeCarName API_AVAILABLE(ios(10.3), watchos(6.0)),
    /// Payments organization name.
    INVocabularyStringTypePaymentsOrganizationName API_AVAILABLE(ios(10.3), watchos(6.0)) = 400,
    /// Payments account nickname.
    INVocabularyStringTypePaymentsAccountNickname API_AVAILABLE(ios(10.3), watchos(6.0)),
    /// Notebook item title.
    INVocabularyStringTypeNotebookItemTitle API_AVAILABLE(ios(11.0), watchos(6.0)) = 500,
    /// Notebook item group name.
    INVocabularyStringTypeNotebookItemGroupName API_AVAILABLE(ios(11.0), watchos(6.0)),
    /// Media playlist title.
    INVocabularyStringTypeMediaPlaylistTitle API_AVAILABLE(ios(13.0), watchos(6.0)) = 700,
    /// Media music artist name.
    INVocabularyStringTypeMediaMusicArtistName API_AVAILABLE(ios(13.0), watchos(6.0)),
    /// Media audiobook title.
    INVocabularyStringTypeMediaAudiobookTitle API_AVAILABLE(ios(13.0), watchos(6.0)),
    /// Media audiobook author name.
    INVocabularyStringTypeMediaAudiobookAuthorName API_AVAILABLE(ios(13.0), watchos(6.0)),
    /// Media show title.
    INVocabularyStringTypeMediaShowTitle API_AVAILABLE(ios(13.0), watchos(6.0))
};

/// Names that the user may say.
API_AVAILABLE(ios(10.0), watchos(6.0), tvos(14.0)) API_UNAVAILABLE(macos)
@interface INVocabulary : NSObject
/// The one there is.
+ (nonnull instancetype)sharedVocabulary;
/// Sets the names of a kind, the most important first.
- (void)setVocabularyStrings:(nonnull NSOrderedSet<NSString *> *)vocabulary ofType:(INVocabularyStringType)type;
/// Sets the names of a kind and how they are said.
- (void)setVocabulary:(nonnull NSOrderedSet<id<INSpeakable>> *)vocabulary ofType:(INVocabularyStringType)type API_AVAILABLE(ios(11.0), watchos(6.0));
/// Removes all names.
- (void)removeAllVocabularyStrings;
@end

#ifdef __cplusplus
}
#endif
