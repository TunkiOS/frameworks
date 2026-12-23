#pragma once
#include <os/availability.h>
#import <AVFoundation/AVBase.h>
#import <Foundation/Foundation.h>

/// How metadata is stored.
typedef NSString *AVMetadataFormat __attribute__((swift_wrapper(enum)));
/// Where keys are from. The same key can mean something else in another space.
typedef NSString *AVMetadataKeySpace __attribute__((swift_wrapper(struct)));
/// The name of something that is known.
typedef NSString *AVMetadataKey __attribute__((swift_wrapper(struct)));

#ifdef __cplusplus
extern "C" {
#endif

/// The keys that mean the same in all formats.
extern const AVMetadataKeySpace _Nonnull AVMetadataKeySpaceCommon API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the title that all formats have in common.
extern const AVMetadataKey _Nonnull AVMetadataCommonKeyTitle API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the creator that all formats have in common.
extern const AVMetadataKey _Nonnull AVMetadataCommonKeyCreator API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the subject that all formats have in common.
extern const AVMetadataKey _Nonnull AVMetadataCommonKeySubject API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the description that all formats have in common.
extern const AVMetadataKey _Nonnull AVMetadataCommonKeyDescription API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the publisher that all formats have in common.
extern const AVMetadataKey _Nonnull AVMetadataCommonKeyPublisher API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the contributor that all formats have in common.
extern const AVMetadataKey _Nonnull AVMetadataCommonKeyContributor API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the creation date that all formats have in common.
extern const AVMetadataKey _Nonnull AVMetadataCommonKeyCreationDate API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the last modified date that all formats have in common.
extern const AVMetadataKey _Nonnull AVMetadataCommonKeyLastModifiedDate API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the type that all formats have in common.
extern const AVMetadataKey _Nonnull AVMetadataCommonKeyType API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the format that all formats have in common.
extern const AVMetadataKey _Nonnull AVMetadataCommonKeyFormat API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the identifier that all formats have in common.
extern const AVMetadataKey _Nonnull AVMetadataCommonKeyIdentifier API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the source that all formats have in common.
extern const AVMetadataKey _Nonnull AVMetadataCommonKeySource API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the language that all formats have in common.
extern const AVMetadataKey _Nonnull AVMetadataCommonKeyLanguage API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the relation that all formats have in common.
extern const AVMetadataKey _Nonnull AVMetadataCommonKeyRelation API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the location that all formats have in common.
extern const AVMetadataKey _Nonnull AVMetadataCommonKeyLocation API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the copyrights that all formats have in common.
extern const AVMetadataKey _Nonnull AVMetadataCommonKeyCopyrights API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the album name that all formats have in common.
extern const AVMetadataKey _Nonnull AVMetadataCommonKeyAlbumName API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the author that all formats have in common.
extern const AVMetadataKey _Nonnull AVMetadataCommonKeyAuthor API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the artist that all formats have in common.
extern const AVMetadataKey _Nonnull AVMetadataCommonKeyArtist API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the artwork that all formats have in common.
extern const AVMetadataKey _Nonnull AVMetadataCommonKeyArtwork API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the make that all formats have in common.
extern const AVMetadataKey _Nonnull AVMetadataCommonKeyMake API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the model that all formats have in common.
extern const AVMetadataKey _Nonnull AVMetadataCommonKeyModel API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the software that all formats have in common.
extern const AVMetadataKey _Nonnull AVMetadataCommonKeySoftware API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the accessibility description that all formats have in common.
extern const AVMetadataKey _Nonnull AVMetadataCommonKeyAccessibilityDescription API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0), watchos(7.0), visionos(1.0));
/// The format of this kind of metadata: quick time user data.
extern const AVMetadataFormat _Nonnull AVMetadataFormatQuickTimeUserData API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The keys of this kind of metadata: quick time user data.
extern const AVMetadataKeySpace _Nonnull AVMetadataKeySpaceQuickTimeUserData API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the album in a QuickTime movie.
extern const AVMetadataKey _Nonnull AVMetadataQuickTimeUserDataKeyAlbum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the arranger in a QuickTime movie.
extern const AVMetadataKey _Nonnull AVMetadataQuickTimeUserDataKeyArranger API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the artist in a QuickTime movie.
extern const AVMetadataKey _Nonnull AVMetadataQuickTimeUserDataKeyArtist API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the author in a QuickTime movie.
extern const AVMetadataKey _Nonnull AVMetadataQuickTimeUserDataKeyAuthor API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the chapter in a QuickTime movie.
extern const AVMetadataKey _Nonnull AVMetadataQuickTimeUserDataKeyChapter API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the comment in a QuickTime movie.
extern const AVMetadataKey _Nonnull AVMetadataQuickTimeUserDataKeyComment API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the composer in a QuickTime movie.
extern const AVMetadataKey _Nonnull AVMetadataQuickTimeUserDataKeyComposer API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the copyright in a QuickTime movie.
extern const AVMetadataKey _Nonnull AVMetadataQuickTimeUserDataKeyCopyright API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the creation date in a QuickTime movie.
extern const AVMetadataKey _Nonnull AVMetadataQuickTimeUserDataKeyCreationDate API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the description in a QuickTime movie.
extern const AVMetadataKey _Nonnull AVMetadataQuickTimeUserDataKeyDescription API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the director in a QuickTime movie.
extern const AVMetadataKey _Nonnull AVMetadataQuickTimeUserDataKeyDirector API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the disclaimer in a QuickTime movie.
extern const AVMetadataKey _Nonnull AVMetadataQuickTimeUserDataKeyDisclaimer API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the encoded by in a QuickTime movie.
extern const AVMetadataKey _Nonnull AVMetadataQuickTimeUserDataKeyEncodedBy API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the full name in a QuickTime movie.
extern const AVMetadataKey _Nonnull AVMetadataQuickTimeUserDataKeyFullName API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the genre in a QuickTime movie.
extern const AVMetadataKey _Nonnull AVMetadataQuickTimeUserDataKeyGenre API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the host computer in a QuickTime movie.
extern const AVMetadataKey _Nonnull AVMetadataQuickTimeUserDataKeyHostComputer API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the information in a QuickTime movie.
extern const AVMetadataKey _Nonnull AVMetadataQuickTimeUserDataKeyInformation API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the keywords in a QuickTime movie.
extern const AVMetadataKey _Nonnull AVMetadataQuickTimeUserDataKeyKeywords API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the make in a QuickTime movie.
extern const AVMetadataKey _Nonnull AVMetadataQuickTimeUserDataKeyMake API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the model in a QuickTime movie.
extern const AVMetadataKey _Nonnull AVMetadataQuickTimeUserDataKeyModel API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the original artist in a QuickTime movie.
extern const AVMetadataKey _Nonnull AVMetadataQuickTimeUserDataKeyOriginalArtist API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the original format in a QuickTime movie.
extern const AVMetadataKey _Nonnull AVMetadataQuickTimeUserDataKeyOriginalFormat API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the original source in a QuickTime movie.
extern const AVMetadataKey _Nonnull AVMetadataQuickTimeUserDataKeyOriginalSource API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the performers in a QuickTime movie.
extern const AVMetadataKey _Nonnull AVMetadataQuickTimeUserDataKeyPerformers API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the producer in a QuickTime movie.
extern const AVMetadataKey _Nonnull AVMetadataQuickTimeUserDataKeyProducer API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the publisher in a QuickTime movie.
extern const AVMetadataKey _Nonnull AVMetadataQuickTimeUserDataKeyPublisher API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the product in a QuickTime movie.
extern const AVMetadataKey _Nonnull AVMetadataQuickTimeUserDataKeyProduct API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the software in a QuickTime movie.
extern const AVMetadataKey _Nonnull AVMetadataQuickTimeUserDataKeySoftware API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the special playback requirements in a QuickTime movie.
extern const AVMetadataKey _Nonnull AVMetadataQuickTimeUserDataKeySpecialPlaybackRequirements API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the track in a QuickTime movie.
extern const AVMetadataKey _Nonnull AVMetadataQuickTimeUserDataKeyTrack API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the warning in a QuickTime movie.
extern const AVMetadataKey _Nonnull AVMetadataQuickTimeUserDataKeyWarning API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the writer in a QuickTime movie.
extern const AVMetadataKey _Nonnull AVMetadataQuickTimeUserDataKeyWriter API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the URL link in a QuickTime movie.
extern const AVMetadataKey _Nonnull AVMetadataQuickTimeUserDataKeyURLLink API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the location ISO6709 in a QuickTime movie.
extern const AVMetadataKey _Nonnull AVMetadataQuickTimeUserDataKeyLocationISO6709 API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the track name in a QuickTime movie.
extern const AVMetadataKey _Nonnull AVMetadataQuickTimeUserDataKeyTrackName API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the credits in a QuickTime movie.
extern const AVMetadataKey _Nonnull AVMetadataQuickTimeUserDataKeyCredits API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the phonogram rights in a QuickTime movie.
extern const AVMetadataKey _Nonnull AVMetadataQuickTimeUserDataKeyPhonogramRights API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the tagged characteristic in a QuickTime movie.
extern const AVMetadataKey _Nonnull AVMetadataQuickTimeUserDataKeyTaggedCharacteristic API_AVAILABLE(macos(10.8), ios(5.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the accessibility description in a QuickTime movie.
extern const AVMetadataKey _Nonnull AVMetadataQuickTimeUserDataKeyAccessibilityDescription API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0), watchos(7.0), visionos(1.0));
/// The format of this kind of metadata: ISO user data.
extern const AVMetadataFormat _Nonnull AVMetadataFormatISOUserData API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The keys of this kind of metadata: ISO user data.
extern const AVMetadataKeySpace _Nonnull AVMetadataKeySpaceISOUserData API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the copyright in an ISO media file.
extern const AVMetadataKey _Nonnull AVMetadataISOUserDataKeyCopyright API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the tagged characteristic in an ISO media file.
extern const AVMetadataKey _Nonnull AVMetadataISOUserDataKeyTaggedCharacteristic API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the date in an ISO media file.
extern const AVMetadataKey _Nonnull AVMetadataISOUserDataKeyDate API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0), visionos(1.0));
/// The key of the accessibility description in an ISO media file.
extern const AVMetadataKey _Nonnull AVMetadataISOUserDataKeyAccessibilityDescription API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0), watchos(7.0), visionos(1.0));
/// The key of the copyright in a 3GP file.
extern const AVMetadataKey _Nonnull AVMetadata3GPUserDataKeyCopyright API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the author in a 3GP file.
extern const AVMetadataKey _Nonnull AVMetadata3GPUserDataKeyAuthor API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the performer in a 3GP file.
extern const AVMetadataKey _Nonnull AVMetadata3GPUserDataKeyPerformer API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the genre in a 3GP file.
extern const AVMetadataKey _Nonnull AVMetadata3GPUserDataKeyGenre API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the recording year in a 3GP file.
extern const AVMetadataKey _Nonnull AVMetadata3GPUserDataKeyRecordingYear API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the location in a 3GP file.
extern const AVMetadataKey _Nonnull AVMetadata3GPUserDataKeyLocation API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the title in a 3GP file.
extern const AVMetadataKey _Nonnull AVMetadata3GPUserDataKeyTitle API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the description in a 3GP file.
extern const AVMetadataKey _Nonnull AVMetadata3GPUserDataKeyDescription API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the collection in a 3GP file.
extern const AVMetadataKey _Nonnull AVMetadata3GPUserDataKeyCollection API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the user rating in a 3GP file.
extern const AVMetadataKey _Nonnull AVMetadata3GPUserDataKeyUserRating API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the thumbnail in a 3GP file.
extern const AVMetadataKey _Nonnull AVMetadata3GPUserDataKeyThumbnail API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the album and track in a 3GP file.
extern const AVMetadataKey _Nonnull AVMetadata3GPUserDataKeyAlbumAndTrack API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the keyword list in a 3GP file.
extern const AVMetadataKey _Nonnull AVMetadata3GPUserDataKeyKeywordList API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the media classification in a 3GP file.
extern const AVMetadataKey _Nonnull AVMetadata3GPUserDataKeyMediaClassification API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the media rating in a 3GP file.
extern const AVMetadataKey _Nonnull AVMetadata3GPUserDataKeyMediaRating API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The format of this kind of metadata: quick time metadata.
extern const AVMetadataFormat _Nonnull AVMetadataFormatQuickTimeMetadata API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The keys of this kind of metadata: quick time metadata.
extern const AVMetadataKeySpace _Nonnull AVMetadataKeySpaceQuickTimeMetadata API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the author in a QuickTime movie.
extern const AVMetadataKey _Nonnull AVMetadataQuickTimeMetadataKeyAuthor API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the comment in a QuickTime movie.
extern const AVMetadataKey _Nonnull AVMetadataQuickTimeMetadataKeyComment API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the copyright in a QuickTime movie.
extern const AVMetadataKey _Nonnull AVMetadataQuickTimeMetadataKeyCopyright API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the creation date in a QuickTime movie.
extern const AVMetadataKey _Nonnull AVMetadataQuickTimeMetadataKeyCreationDate API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the director in a QuickTime movie.
extern const AVMetadataKey _Nonnull AVMetadataQuickTimeMetadataKeyDirector API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the display name in a QuickTime movie.
extern const AVMetadataKey _Nonnull AVMetadataQuickTimeMetadataKeyDisplayName API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the information in a QuickTime movie.
extern const AVMetadataKey _Nonnull AVMetadataQuickTimeMetadataKeyInformation API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the keywords in a QuickTime movie.
extern const AVMetadataKey _Nonnull AVMetadataQuickTimeMetadataKeyKeywords API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the producer in a QuickTime movie.
extern const AVMetadataKey _Nonnull AVMetadataQuickTimeMetadataKeyProducer API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the publisher in a QuickTime movie.
extern const AVMetadataKey _Nonnull AVMetadataQuickTimeMetadataKeyPublisher API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the album in a QuickTime movie.
extern const AVMetadataKey _Nonnull AVMetadataQuickTimeMetadataKeyAlbum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the artist in a QuickTime movie.
extern const AVMetadataKey _Nonnull AVMetadataQuickTimeMetadataKeyArtist API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the artwork in a QuickTime movie.
extern const AVMetadataKey _Nonnull AVMetadataQuickTimeMetadataKeyArtwork API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the description in a QuickTime movie.
extern const AVMetadataKey _Nonnull AVMetadataQuickTimeMetadataKeyDescription API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the software in a QuickTime movie.
extern const AVMetadataKey _Nonnull AVMetadataQuickTimeMetadataKeySoftware API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the year in a QuickTime movie.
extern const AVMetadataKey _Nonnull AVMetadataQuickTimeMetadataKeyYear API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the genre in a QuickTime movie.
extern const AVMetadataKey _Nonnull AVMetadataQuickTimeMetadataKeyGenre API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the i XML in a QuickTime movie.
extern const AVMetadataKey _Nonnull AVMetadataQuickTimeMetadataKeyiXML API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the location ISO6709 in a QuickTime movie.
extern const AVMetadataKey _Nonnull AVMetadataQuickTimeMetadataKeyLocationISO6709 API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the make in a QuickTime movie.
extern const AVMetadataKey _Nonnull AVMetadataQuickTimeMetadataKeyMake API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the model in a QuickTime movie.
extern const AVMetadataKey _Nonnull AVMetadataQuickTimeMetadataKeyModel API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the arranger in a QuickTime movie.
extern const AVMetadataKey _Nonnull AVMetadataQuickTimeMetadataKeyArranger API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the encoded by in a QuickTime movie.
extern const AVMetadataKey _Nonnull AVMetadataQuickTimeMetadataKeyEncodedBy API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the original artist in a QuickTime movie.
extern const AVMetadataKey _Nonnull AVMetadataQuickTimeMetadataKeyOriginalArtist API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the performer in a QuickTime movie.
extern const AVMetadataKey _Nonnull AVMetadataQuickTimeMetadataKeyPerformer API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the composer in a QuickTime movie.
extern const AVMetadataKey _Nonnull AVMetadataQuickTimeMetadataKeyComposer API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the credits in a QuickTime movie.
extern const AVMetadataKey _Nonnull AVMetadataQuickTimeMetadataKeyCredits API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the phonogram rights in a QuickTime movie.
extern const AVMetadataKey _Nonnull AVMetadataQuickTimeMetadataKeyPhonogramRights API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the camera identifier in a QuickTime movie.
extern const AVMetadataKey _Nonnull AVMetadataQuickTimeMetadataKeyCameraIdentifier API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the camera frame readout time in a QuickTime movie.
extern const AVMetadataKey _Nonnull AVMetadataQuickTimeMetadataKeyCameraFrameReadoutTime API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the title in a QuickTime movie.
extern const AVMetadataKey _Nonnull AVMetadataQuickTimeMetadataKeyTitle API_AVAILABLE(macos(10.7), ios(4.3), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the collection user in a QuickTime movie.
extern const AVMetadataKey _Nonnull AVMetadataQuickTimeMetadataKeyCollectionUser API_AVAILABLE(macos(10.7), ios(4.3), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the rating user in a QuickTime movie.
extern const AVMetadataKey _Nonnull AVMetadataQuickTimeMetadataKeyRatingUser API_AVAILABLE(macos(10.7), ios(4.3), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the location name in a QuickTime movie.
extern const AVMetadataKey _Nonnull AVMetadataQuickTimeMetadataKeyLocationName API_AVAILABLE(macos(10.7), ios(4.3), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the location body in a QuickTime movie.
extern const AVMetadataKey _Nonnull AVMetadataQuickTimeMetadataKeyLocationBody API_AVAILABLE(macos(10.7), ios(4.3), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the location note in a QuickTime movie.
extern const AVMetadataKey _Nonnull AVMetadataQuickTimeMetadataKeyLocationNote API_AVAILABLE(macos(10.7), ios(4.3), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the location role in a QuickTime movie.
extern const AVMetadataKey _Nonnull AVMetadataQuickTimeMetadataKeyLocationRole API_AVAILABLE(macos(10.7), ios(4.3), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the location date in a QuickTime movie.
extern const AVMetadataKey _Nonnull AVMetadataQuickTimeMetadataKeyLocationDate API_AVAILABLE(macos(10.7), ios(4.3), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the direction facing in a QuickTime movie.
extern const AVMetadataKey _Nonnull AVMetadataQuickTimeMetadataKeyDirectionFacing API_AVAILABLE(macos(10.7), ios(4.3), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the direction motion in a QuickTime movie.
extern const AVMetadataKey _Nonnull AVMetadataQuickTimeMetadataKeyDirectionMotion API_AVAILABLE(macos(10.7), ios(4.3), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the content identifier in a QuickTime movie.
extern const AVMetadataKey _Nonnull AVMetadataQuickTimeMetadataKeyContentIdentifier API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(2.0), visionos(1.0));
/// The key of the accessibility description in a QuickTime movie.
extern const AVMetadataKey _Nonnull AVMetadataQuickTimeMetadataKeyAccessibilityDescription API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0), watchos(7.0), visionos(1.0));
/// The key of the is montage in a QuickTime movie.
extern const AVMetadataKey _Nonnull AVMetadataQuickTimeMetadataKeyIsMontage API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0));
/// The key of the full frame rate playback intent in a QuickTime movie.
extern const AVMetadataKey _Nonnull AVMetadataQuickTimeMetadataKeyFullFrameRatePlaybackIntent API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), watchos(11.0), visionos(2.0));
/// The key of the cinematic video intent in a QuickTime movie.
extern const AVMetadataKey _Nonnull AVMetadataQuickTimeMetadataKeyCinematicVideoIntent API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// The key of the camera ISO sensitivity in a QuickTime movie.
extern const AVMetadataKey _Nonnull AVMetadataQuickTimeMetadataKeyCameraISOSensitivity API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// The key of the camera white balance in a QuickTime movie.
extern const AVMetadataKey _Nonnull AVMetadataQuickTimeMetadataKeyCameraWhiteBalance API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// The key of the white balance by CCT white balance factors in a QuickTime movie.
extern const AVMetadataKey _Nonnull AVMetadataQuickTimeMetadataKeyWhiteBalanceByCCTWhiteBalanceFactors API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// The key of the white balance by CCT color matrices in a QuickTime movie.
extern const AVMetadataKey _Nonnull AVMetadataQuickTimeMetadataKeyWhiteBalanceByCCTColorMatrices API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// The key of the camera shutter speed angle in a QuickTime movie.
extern const AVMetadataKey _Nonnull AVMetadataQuickTimeMetadataKeyCameraShutterSpeedAngle API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// The key of the camera shutter speed time in a QuickTime movie.
extern const AVMetadataKey _Nonnull AVMetadataQuickTimeMetadataKeyCameraShutterSpeedTime API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// The key of the camera lens iris f number in a QuickTime movie.
extern const AVMetadataKey _Nonnull AVMetadataQuickTimeMetadataKeyCameraLensIrisFNumber API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// The key of the camera lens model in a QuickTime movie.
extern const AVMetadataKey _Nonnull AVMetadataQuickTimeMetadataKeyCameraLensModel API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// The key of the camera focal length35mm equivalent in a QuickTime movie.
extern const AVMetadataKey _Nonnull AVMetadataQuickTimeMetadataKeyCameraFocalLength35mmEquivalent API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// The format of this kind of metadata: i tunes metadata.
extern const AVMetadataFormat _Nonnull AVMetadataFormatiTunesMetadata API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The keys of this kind of metadata: i tunes.
extern const AVMetadataKeySpace _Nonnull AVMetadataKeySpaceiTunes API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the album in an iTunes file.
extern const AVMetadataKey _Nonnull AVMetadataiTunesMetadataKeyAlbum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the artist in an iTunes file.
extern const AVMetadataKey _Nonnull AVMetadataiTunesMetadataKeyArtist API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the user comment in an iTunes file.
extern const AVMetadataKey _Nonnull AVMetadataiTunesMetadataKeyUserComment API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the cover art in an iTunes file.
extern const AVMetadataKey _Nonnull AVMetadataiTunesMetadataKeyCoverArt API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the copyright in an iTunes file.
extern const AVMetadataKey _Nonnull AVMetadataiTunesMetadataKeyCopyright API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the release date in an iTunes file.
extern const AVMetadataKey _Nonnull AVMetadataiTunesMetadataKeyReleaseDate API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the encoded by in an iTunes file.
extern const AVMetadataKey _Nonnull AVMetadataiTunesMetadataKeyEncodedBy API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the predefined genre in an iTunes file.
extern const AVMetadataKey _Nonnull AVMetadataiTunesMetadataKeyPredefinedGenre API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the user genre in an iTunes file.
extern const AVMetadataKey _Nonnull AVMetadataiTunesMetadataKeyUserGenre API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the song name in an iTunes file.
extern const AVMetadataKey _Nonnull AVMetadataiTunesMetadataKeySongName API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the track sub title in an iTunes file.
extern const AVMetadataKey _Nonnull AVMetadataiTunesMetadataKeyTrackSubTitle API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the encoding tool in an iTunes file.
extern const AVMetadataKey _Nonnull AVMetadataiTunesMetadataKeyEncodingTool API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the composer in an iTunes file.
extern const AVMetadataKey _Nonnull AVMetadataiTunesMetadataKeyComposer API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the album artist in an iTunes file.
extern const AVMetadataKey _Nonnull AVMetadataiTunesMetadataKeyAlbumArtist API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the account kind in an iTunes file.
extern const AVMetadataKey _Nonnull AVMetadataiTunesMetadataKeyAccountKind API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the apple ID in an iTunes file.
extern const AVMetadataKey _Nonnull AVMetadataiTunesMetadataKeyAppleID API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the artist ID in an iTunes file.
extern const AVMetadataKey _Nonnull AVMetadataiTunesMetadataKeyArtistID API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the song ID in an iTunes file.
extern const AVMetadataKey _Nonnull AVMetadataiTunesMetadataKeySongID API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the disc compilation in an iTunes file.
extern const AVMetadataKey _Nonnull AVMetadataiTunesMetadataKeyDiscCompilation API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the disc number in an iTunes file.
extern const AVMetadataKey _Nonnull AVMetadataiTunesMetadataKeyDiscNumber API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the genre ID in an iTunes file.
extern const AVMetadataKey _Nonnull AVMetadataiTunesMetadataKeyGenreID API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the grouping in an iTunes file.
extern const AVMetadataKey _Nonnull AVMetadataiTunesMetadataKeyGrouping API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the playlist ID in an iTunes file.
extern const AVMetadataKey _Nonnull AVMetadataiTunesMetadataKeyPlaylistID API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the content rating in an iTunes file.
extern const AVMetadataKey _Nonnull AVMetadataiTunesMetadataKeyContentRating API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the beats per min in an iTunes file.
extern const AVMetadataKey _Nonnull AVMetadataiTunesMetadataKeyBeatsPerMin API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the track number in an iTunes file.
extern const AVMetadataKey _Nonnull AVMetadataiTunesMetadataKeyTrackNumber API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the art director in an iTunes file.
extern const AVMetadataKey _Nonnull AVMetadataiTunesMetadataKeyArtDirector API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the arranger in an iTunes file.
extern const AVMetadataKey _Nonnull AVMetadataiTunesMetadataKeyArranger API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the author in an iTunes file.
extern const AVMetadataKey _Nonnull AVMetadataiTunesMetadataKeyAuthor API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the lyrics in an iTunes file.
extern const AVMetadataKey _Nonnull AVMetadataiTunesMetadataKeyLyrics API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the acknowledgement in an iTunes file.
extern const AVMetadataKey _Nonnull AVMetadataiTunesMetadataKeyAcknowledgement API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the conductor in an iTunes file.
extern const AVMetadataKey _Nonnull AVMetadataiTunesMetadataKeyConductor API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the description in an iTunes file.
extern const AVMetadataKey _Nonnull AVMetadataiTunesMetadataKeyDescription API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the director in an iTunes file.
extern const AVMetadataKey _Nonnull AVMetadataiTunesMetadataKeyDirector API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the EQ in an iTunes file.
extern const AVMetadataKey _Nonnull AVMetadataiTunesMetadataKeyEQ API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the liner notes in an iTunes file.
extern const AVMetadataKey _Nonnull AVMetadataiTunesMetadataKeyLinerNotes API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the record company in an iTunes file.
extern const AVMetadataKey _Nonnull AVMetadataiTunesMetadataKeyRecordCompany API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the original artist in an iTunes file.
extern const AVMetadataKey _Nonnull AVMetadataiTunesMetadataKeyOriginalArtist API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the phonogram rights in an iTunes file.
extern const AVMetadataKey _Nonnull AVMetadataiTunesMetadataKeyPhonogramRights API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the producer in an iTunes file.
extern const AVMetadataKey _Nonnull AVMetadataiTunesMetadataKeyProducer API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the performer in an iTunes file.
extern const AVMetadataKey _Nonnull AVMetadataiTunesMetadataKeyPerformer API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the publisher in an iTunes file.
extern const AVMetadataKey _Nonnull AVMetadataiTunesMetadataKeyPublisher API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the sound engineer in an iTunes file.
extern const AVMetadataKey _Nonnull AVMetadataiTunesMetadataKeySoundEngineer API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the soloist in an iTunes file.
extern const AVMetadataKey _Nonnull AVMetadataiTunesMetadataKeySoloist API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the credits in an iTunes file.
extern const AVMetadataKey _Nonnull AVMetadataiTunesMetadataKeyCredits API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the thanks in an iTunes file.
extern const AVMetadataKey _Nonnull AVMetadataiTunesMetadataKeyThanks API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the online extras in an iTunes file.
extern const AVMetadataKey _Nonnull AVMetadataiTunesMetadataKeyOnlineExtras API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the exec producer in an iTunes file.
extern const AVMetadataKey _Nonnull AVMetadataiTunesMetadataKeyExecProducer API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The format of this kind of metadata: ID3 metadata.
extern const AVMetadataFormat _Nonnull AVMetadataFormatID3Metadata API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The keys of this kind of metadata: ID3.
extern const AVMetadataKeySpace _Nonnull AVMetadataKeySpaceID3 API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the audio encryption in an ID3 tag.
extern const AVMetadataKey _Nonnull AVMetadataID3MetadataKeyAudioEncryption API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the attached picture in an ID3 tag.
extern const AVMetadataKey _Nonnull AVMetadataID3MetadataKeyAttachedPicture API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the audio seek point index in an ID3 tag.
extern const AVMetadataKey _Nonnull AVMetadataID3MetadataKeyAudioSeekPointIndex API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the comments in an ID3 tag.
extern const AVMetadataKey _Nonnull AVMetadataID3MetadataKeyComments API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the commercial in an ID3 tag.
extern const AVMetadataKey _Nonnull AVMetadataID3MetadataKeyCommercial API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(2.0), visionos(1.0));
/// The key of the commerical in an ID3 tag.
extern const AVMetadataKey _Nonnull AVMetadataID3MetadataKeyCommerical API_DEPRECATED("No longer supported.", macos(10.7, 10.11), ios(4.0, 9.0), tvos(9.0, 9.0), watchos(1.0, 1.0)) API_UNAVAILABLE(visionos);
/// The key of the encryption in an ID3 tag.
extern const AVMetadataKey _Nonnull AVMetadataID3MetadataKeyEncryption API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the equalization in an ID3 tag.
extern const AVMetadataKey _Nonnull AVMetadataID3MetadataKeyEqualization API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the equalization2 in an ID3 tag.
extern const AVMetadataKey _Nonnull AVMetadataID3MetadataKeyEqualization2 API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the event timing codes in an ID3 tag.
extern const AVMetadataKey _Nonnull AVMetadataID3MetadataKeyEventTimingCodes API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the general encapsulated object in an ID3 tag.
extern const AVMetadataKey _Nonnull AVMetadataID3MetadataKeyGeneralEncapsulatedObject API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the group identifier in an ID3 tag.
extern const AVMetadataKey _Nonnull AVMetadataID3MetadataKeyGroupIdentifier API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the involved people list_v23 in an ID3 tag.
extern const AVMetadataKey _Nonnull AVMetadataID3MetadataKeyInvolvedPeopleList_v23 API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the link in an ID3 tag.
extern const AVMetadataKey _Nonnull AVMetadataID3MetadataKeyLink API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the music CD identifier in an ID3 tag.
extern const AVMetadataKey _Nonnull AVMetadataID3MetadataKeyMusicCDIdentifier API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the MPEG location lookup table in an ID3 tag.
extern const AVMetadataKey _Nonnull AVMetadataID3MetadataKeyMPEGLocationLookupTable API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the ownership in an ID3 tag.
extern const AVMetadataKey _Nonnull AVMetadataID3MetadataKeyOwnership API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the private in an ID3 tag.
extern const AVMetadataKey _Nonnull AVMetadataID3MetadataKeyPrivate API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the play counter in an ID3 tag.
extern const AVMetadataKey _Nonnull AVMetadataID3MetadataKeyPlayCounter API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the popularimeter in an ID3 tag.
extern const AVMetadataKey _Nonnull AVMetadataID3MetadataKeyPopularimeter API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the position synchronization in an ID3 tag.
extern const AVMetadataKey _Nonnull AVMetadataID3MetadataKeyPositionSynchronization API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the recommended buffer size in an ID3 tag.
extern const AVMetadataKey _Nonnull AVMetadataID3MetadataKeyRecommendedBufferSize API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the relative volume adjustment in an ID3 tag.
extern const AVMetadataKey _Nonnull AVMetadataID3MetadataKeyRelativeVolumeAdjustment API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the relative volume adjustment2 in an ID3 tag.
extern const AVMetadataKey _Nonnull AVMetadataID3MetadataKeyRelativeVolumeAdjustment2 API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the reverb in an ID3 tag.
extern const AVMetadataKey _Nonnull AVMetadataID3MetadataKeyReverb API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the seek in an ID3 tag.
extern const AVMetadataKey _Nonnull AVMetadataID3MetadataKeySeek API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the signature in an ID3 tag.
extern const AVMetadataKey _Nonnull AVMetadataID3MetadataKeySignature API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the synchronized lyric in an ID3 tag.
extern const AVMetadataKey _Nonnull AVMetadataID3MetadataKeySynchronizedLyric API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the synchronized tempo codes in an ID3 tag.
extern const AVMetadataKey _Nonnull AVMetadataID3MetadataKeySynchronizedTempoCodes API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the album title in an ID3 tag.
extern const AVMetadataKey _Nonnull AVMetadataID3MetadataKeyAlbumTitle API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the beats per minute in an ID3 tag.
extern const AVMetadataKey _Nonnull AVMetadataID3MetadataKeyBeatsPerMinute API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the composer in an ID3 tag.
extern const AVMetadataKey _Nonnull AVMetadataID3MetadataKeyComposer API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the content type in an ID3 tag.
extern const AVMetadataKey _Nonnull AVMetadataID3MetadataKeyContentType API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the copyright in an ID3 tag.
extern const AVMetadataKey _Nonnull AVMetadataID3MetadataKeyCopyright API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the date in an ID3 tag.
extern const AVMetadataKey _Nonnull AVMetadataID3MetadataKeyDate API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the encoding time in an ID3 tag.
extern const AVMetadataKey _Nonnull AVMetadataID3MetadataKeyEncodingTime API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the playlist delay in an ID3 tag.
extern const AVMetadataKey _Nonnull AVMetadataID3MetadataKeyPlaylistDelay API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the original release time in an ID3 tag.
extern const AVMetadataKey _Nonnull AVMetadataID3MetadataKeyOriginalReleaseTime API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the recording time in an ID3 tag.
extern const AVMetadataKey _Nonnull AVMetadataID3MetadataKeyRecordingTime API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the release time in an ID3 tag.
extern const AVMetadataKey _Nonnull AVMetadataID3MetadataKeyReleaseTime API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the tagging time in an ID3 tag.
extern const AVMetadataKey _Nonnull AVMetadataID3MetadataKeyTaggingTime API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the encoded by in an ID3 tag.
extern const AVMetadataKey _Nonnull AVMetadataID3MetadataKeyEncodedBy API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the lyricist in an ID3 tag.
extern const AVMetadataKey _Nonnull AVMetadataID3MetadataKeyLyricist API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the file type in an ID3 tag.
extern const AVMetadataKey _Nonnull AVMetadataID3MetadataKeyFileType API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the time in an ID3 tag.
extern const AVMetadataKey _Nonnull AVMetadataID3MetadataKeyTime API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the involved people list_v24 in an ID3 tag.
extern const AVMetadataKey _Nonnull AVMetadataID3MetadataKeyInvolvedPeopleList_v24 API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the content group description in an ID3 tag.
extern const AVMetadataKey _Nonnull AVMetadataID3MetadataKeyContentGroupDescription API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the title description in an ID3 tag.
extern const AVMetadataKey _Nonnull AVMetadataID3MetadataKeyTitleDescription API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the sub title in an ID3 tag.
extern const AVMetadataKey _Nonnull AVMetadataID3MetadataKeySubTitle API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the initial key in an ID3 tag.
extern const AVMetadataKey _Nonnull AVMetadataID3MetadataKeyInitialKey API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the language in an ID3 tag.
extern const AVMetadataKey _Nonnull AVMetadataID3MetadataKeyLanguage API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the length in an ID3 tag.
extern const AVMetadataKey _Nonnull AVMetadataID3MetadataKeyLength API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the musician credits list in an ID3 tag.
extern const AVMetadataKey _Nonnull AVMetadataID3MetadataKeyMusicianCreditsList API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the media type in an ID3 tag.
extern const AVMetadataKey _Nonnull AVMetadataID3MetadataKeyMediaType API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the mood in an ID3 tag.
extern const AVMetadataKey _Nonnull AVMetadataID3MetadataKeyMood API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the original album title in an ID3 tag.
extern const AVMetadataKey _Nonnull AVMetadataID3MetadataKeyOriginalAlbumTitle API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the original filename in an ID3 tag.
extern const AVMetadataKey _Nonnull AVMetadataID3MetadataKeyOriginalFilename API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the original lyricist in an ID3 tag.
extern const AVMetadataKey _Nonnull AVMetadataID3MetadataKeyOriginalLyricist API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the original artist in an ID3 tag.
extern const AVMetadataKey _Nonnull AVMetadataID3MetadataKeyOriginalArtist API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the original release year in an ID3 tag.
extern const AVMetadataKey _Nonnull AVMetadataID3MetadataKeyOriginalReleaseYear API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the file owner in an ID3 tag.
extern const AVMetadataKey _Nonnull AVMetadataID3MetadataKeyFileOwner API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the lead performer in an ID3 tag.
extern const AVMetadataKey _Nonnull AVMetadataID3MetadataKeyLeadPerformer API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the band in an ID3 tag.
extern const AVMetadataKey _Nonnull AVMetadataID3MetadataKeyBand API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the conductor in an ID3 tag.
extern const AVMetadataKey _Nonnull AVMetadataID3MetadataKeyConductor API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the modified by in an ID3 tag.
extern const AVMetadataKey _Nonnull AVMetadataID3MetadataKeyModifiedBy API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the part of a set in an ID3 tag.
extern const AVMetadataKey _Nonnull AVMetadataID3MetadataKeyPartOfASet API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the produced notice in an ID3 tag.
extern const AVMetadataKey _Nonnull AVMetadataID3MetadataKeyProducedNotice API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the publisher in an ID3 tag.
extern const AVMetadataKey _Nonnull AVMetadataID3MetadataKeyPublisher API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the track number in an ID3 tag.
extern const AVMetadataKey _Nonnull AVMetadataID3MetadataKeyTrackNumber API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the recording dates in an ID3 tag.
extern const AVMetadataKey _Nonnull AVMetadataID3MetadataKeyRecordingDates API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the internet radio station name in an ID3 tag.
extern const AVMetadataKey _Nonnull AVMetadataID3MetadataKeyInternetRadioStationName API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the internet radio station owner in an ID3 tag.
extern const AVMetadataKey _Nonnull AVMetadataID3MetadataKeyInternetRadioStationOwner API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the size in an ID3 tag.
extern const AVMetadataKey _Nonnull AVMetadataID3MetadataKeySize API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the album sort order in an ID3 tag.
extern const AVMetadataKey _Nonnull AVMetadataID3MetadataKeyAlbumSortOrder API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the performer sort order in an ID3 tag.
extern const AVMetadataKey _Nonnull AVMetadataID3MetadataKeyPerformerSortOrder API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the title sort order in an ID3 tag.
extern const AVMetadataKey _Nonnull AVMetadataID3MetadataKeyTitleSortOrder API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the international standard recording code in an ID3 tag.
extern const AVMetadataKey _Nonnull AVMetadataID3MetadataKeyInternationalStandardRecordingCode API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the encoded with in an ID3 tag.
extern const AVMetadataKey _Nonnull AVMetadataID3MetadataKeyEncodedWith API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the set subtitle in an ID3 tag.
extern const AVMetadataKey _Nonnull AVMetadataID3MetadataKeySetSubtitle API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the year in an ID3 tag.
extern const AVMetadataKey _Nonnull AVMetadataID3MetadataKeyYear API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the user text in an ID3 tag.
extern const AVMetadataKey _Nonnull AVMetadataID3MetadataKeyUserText API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the unique file identifier in an ID3 tag.
extern const AVMetadataKey _Nonnull AVMetadataID3MetadataKeyUniqueFileIdentifier API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the terms of use in an ID3 tag.
extern const AVMetadataKey _Nonnull AVMetadataID3MetadataKeyTermsOfUse API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the unsynchronized lyric in an ID3 tag.
extern const AVMetadataKey _Nonnull AVMetadataID3MetadataKeyUnsynchronizedLyric API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the commercial information in an ID3 tag.
extern const AVMetadataKey _Nonnull AVMetadataID3MetadataKeyCommercialInformation API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the copyright information in an ID3 tag.
extern const AVMetadataKey _Nonnull AVMetadataID3MetadataKeyCopyrightInformation API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the official audio file webpage in an ID3 tag.
extern const AVMetadataKey _Nonnull AVMetadataID3MetadataKeyOfficialAudioFileWebpage API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the official artist webpage in an ID3 tag.
extern const AVMetadataKey _Nonnull AVMetadataID3MetadataKeyOfficialArtistWebpage API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the official audio source webpage in an ID3 tag.
extern const AVMetadataKey _Nonnull AVMetadataID3MetadataKeyOfficialAudioSourceWebpage API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the official internet radio station homepage in an ID3 tag.
extern const AVMetadataKey _Nonnull AVMetadataID3MetadataKeyOfficialInternetRadioStationHomepage API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the payment in an ID3 tag.
extern const AVMetadataKey _Nonnull AVMetadataID3MetadataKeyPayment API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the official publisher webpage in an ID3 tag.
extern const AVMetadataKey _Nonnull AVMetadataID3MetadataKeyOfficialPublisherWebpage API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the user URL in an ID3 tag.
extern const AVMetadataKey _Nonnull AVMetadataID3MetadataKeyUserURL API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The keys of this kind of metadata: icy.
extern const AVMetadataKeySpace _Nonnull AVMetadataKeySpaceIcy API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the stream title of an internet radio stream.
extern const AVMetadataKey _Nonnull AVMetadataIcyMetadataKeyStreamTitle API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of the stream URL of an internet radio stream.
extern const AVMetadataKey _Nonnull AVMetadataIcyMetadataKeyStreamURL API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The format of this kind of metadata: HLS metadata.
extern const AVMetadataFormat _Nonnull AVMetadataFormatHLSMetadata API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The keys of this kind of metadata: HLS date range.
extern const AVMetadataKeySpace _Nonnull AVMetadataKeySpaceHLSDateRange API_AVAILABLE(macos(10.11.3), ios(9.3), tvos(9.2), watchos(2.3), visionos(1.0));
/// The keys of this kind of metadata: audio file.
extern const AVMetadataKeySpace _Nonnull AVMetadataKeySpaceAudioFile API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0), visionos(1.0));
/// A format that isn't known.
extern const AVMetadataFormat _Nonnull AVMetadataFormatUnknown API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0), visionos(1.0));
/// What else can belong to an item.
typedef NSString *AVMetadataExtraAttributeKey __attribute__((swift_wrapper(struct)));
/// The address that the value is found at.
extern const AVMetadataExtraAttributeKey _Nonnull AVMetadataExtraAttributeValueURIKey API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The address that others are relative to.
extern const AVMetadataExtraAttributeKey _Nonnull AVMetadataExtraAttributeBaseURIKey API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// More about the value.
extern const AVMetadataExtraAttributeKey _Nonnull AVMetadataExtraAttributeInfoKey API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(2.0), visionos(1.0));

#ifdef __cplusplus
}
#endif
