#pragma once
#include <os/availability.h>
#import <AVFoundation/AVBase.h>
#import <Foundation/Foundation.h>

/// A key and its space in one.
typedef NSString *AVMetadataIdentifier __attribute__((swift_wrapper(struct)));

#ifdef __cplusplus
extern "C" {
#endif

/// Identifies the title, in whichever format it is.
extern const AVMetadataIdentifier _Nonnull AVMetadataCommonIdentifierTitle API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the creator, in whichever format it is.
extern const AVMetadataIdentifier _Nonnull AVMetadataCommonIdentifierCreator API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the subject, in whichever format it is.
extern const AVMetadataIdentifier _Nonnull AVMetadataCommonIdentifierSubject API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the description, in whichever format it is.
extern const AVMetadataIdentifier _Nonnull AVMetadataCommonIdentifierDescription API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the publisher, in whichever format it is.
extern const AVMetadataIdentifier _Nonnull AVMetadataCommonIdentifierPublisher API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the contributor, in whichever format it is.
extern const AVMetadataIdentifier _Nonnull AVMetadataCommonIdentifierContributor API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the creation date, in whichever format it is.
extern const AVMetadataIdentifier _Nonnull AVMetadataCommonIdentifierCreationDate API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the last modified date, in whichever format it is.
extern const AVMetadataIdentifier _Nonnull AVMetadataCommonIdentifierLastModifiedDate API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the type, in whichever format it is.
extern const AVMetadataIdentifier _Nonnull AVMetadataCommonIdentifierType API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the format, in whichever format it is.
extern const AVMetadataIdentifier _Nonnull AVMetadataCommonIdentifierFormat API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the asset identifier, in whichever format it is.
extern const AVMetadataIdentifier _Nonnull AVMetadataCommonIdentifierAssetIdentifier API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the source, in whichever format it is.
extern const AVMetadataIdentifier _Nonnull AVMetadataCommonIdentifierSource API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the language, in whichever format it is.
extern const AVMetadataIdentifier _Nonnull AVMetadataCommonIdentifierLanguage API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the relation, in whichever format it is.
extern const AVMetadataIdentifier _Nonnull AVMetadataCommonIdentifierRelation API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the location, in whichever format it is.
extern const AVMetadataIdentifier _Nonnull AVMetadataCommonIdentifierLocation API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the copyrights, in whichever format it is.
extern const AVMetadataIdentifier _Nonnull AVMetadataCommonIdentifierCopyrights API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the album name, in whichever format it is.
extern const AVMetadataIdentifier _Nonnull AVMetadataCommonIdentifierAlbumName API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the author, in whichever format it is.
extern const AVMetadataIdentifier _Nonnull AVMetadataCommonIdentifierAuthor API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the artist, in whichever format it is.
extern const AVMetadataIdentifier _Nonnull AVMetadataCommonIdentifierArtist API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the artwork, in whichever format it is.
extern const AVMetadataIdentifier _Nonnull AVMetadataCommonIdentifierArtwork API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the make, in whichever format it is.
extern const AVMetadataIdentifier _Nonnull AVMetadataCommonIdentifierMake API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the model, in whichever format it is.
extern const AVMetadataIdentifier _Nonnull AVMetadataCommonIdentifierModel API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the software, in whichever format it is.
extern const AVMetadataIdentifier _Nonnull AVMetadataCommonIdentifierSoftware API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the accessibility description, in whichever format it is.
extern const AVMetadataIdentifier _Nonnull AVMetadataCommonIdentifierAccessibilityDescription API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0), watchos(7.0), visionos(1.0));
/// Identifies the album in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeUserDataAlbum API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the arranger in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeUserDataArranger API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the artist in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeUserDataArtist API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the author in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeUserDataAuthor API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the chapter in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeUserDataChapter API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the comment in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeUserDataComment API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the composer in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeUserDataComposer API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the copyright in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeUserDataCopyright API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the creation date in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeUserDataCreationDate API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the description in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeUserDataDescription API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the director in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeUserDataDirector API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the disclaimer in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeUserDataDisclaimer API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the encoded by in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeUserDataEncodedBy API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the full name in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeUserDataFullName API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the genre in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeUserDataGenre API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the host computer in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeUserDataHostComputer API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the information in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeUserDataInformation API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the keywords in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeUserDataKeywords API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the make in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeUserDataMake API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the model in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeUserDataModel API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the original artist in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeUserDataOriginalArtist API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the original format in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeUserDataOriginalFormat API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the original source in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeUserDataOriginalSource API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the performers in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeUserDataPerformers API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the producer in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeUserDataProducer API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the publisher in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeUserDataPublisher API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the product in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeUserDataProduct API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the software in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeUserDataSoftware API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the special playback requirements in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeUserDataSpecialPlaybackRequirements API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the track in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeUserDataTrack API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the warning in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeUserDataWarning API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the writer in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeUserDataWriter API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the URL link in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeUserDataURLLink API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the location ISO6709 in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeUserDataLocationISO6709 API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the track name in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeUserDataTrackName API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the credits in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeUserDataCredits API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the phonogram rights in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeUserDataPhonogramRights API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the tagged characteristic in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeUserDataTaggedCharacteristic API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the accessibility description in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeUserDataAccessibilityDescription API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0), watchos(7.0), visionos(1.0));
/// Identifies the audio stream loudness in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeUserDataAudioStreamLoudness API_AVAILABLE(macos(27.3), ios(27.3), tvos(27.3), watchos(27.3), visionos(27.3));
/// Identifies the content type for loudness control in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeUserDataContentTypeForLoudnessControl API_AVAILABLE(macos(27.3), ios(27.3), tvos(27.3), watchos(27.3), visionos(27.3));
/// Identifies the copyright in an ISO media file.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierISOUserDataCopyright API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the date in an ISO media file.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierISOUserDataDate API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0), visionos(1.0));
/// Identifies the tagged characteristic in an ISO media file.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierISOUserDataTaggedCharacteristic API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the accessibility description in an ISO media file.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierISOUserDataAccessibilityDescription API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0), watchos(7.0), visionos(1.0));
/// Identifies the audio stream loudness in an ISO media file.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierISOUserDataAudioStreamLoudness API_AVAILABLE(macos(27.3), ios(27.3), tvos(27.3), watchos(27.3), visionos(27.3));
/// Identifies the content type for loudness control in an ISO media file.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierISOUserDataContentTypeForLoudnessControl API_AVAILABLE(macos(27.3), ios(27.3), tvos(27.3), watchos(27.3), visionos(27.3));
/// Identifies the copyright in a 3GP file.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifier3GPUserDataCopyright API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the author in a 3GP file.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifier3GPUserDataAuthor API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the performer in a 3GP file.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifier3GPUserDataPerformer API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the genre in a 3GP file.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifier3GPUserDataGenre API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the recording year in a 3GP file.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifier3GPUserDataRecordingYear API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the location in a 3GP file.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifier3GPUserDataLocation API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the title in a 3GP file.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifier3GPUserDataTitle API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the description in a 3GP file.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifier3GPUserDataDescription API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the collection in a 3GP file.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifier3GPUserDataCollection API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the user rating in a 3GP file.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifier3GPUserDataUserRating API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the thumbnail in a 3GP file.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifier3GPUserDataThumbnail API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the album and track in a 3GP file.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifier3GPUserDataAlbumAndTrack API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the keyword list in a 3GP file.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifier3GPUserDataKeywordList API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the media classification in a 3GP file.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifier3GPUserDataMediaClassification API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the media rating in a 3GP file.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifier3GPUserDataMediaRating API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the author in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeMetadataAuthor API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the comment in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeMetadataComment API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the copyright in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeMetadataCopyright API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the creation date in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeMetadataCreationDate API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the director in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeMetadataDirector API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the display name in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeMetadataDisplayName API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the information in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeMetadataInformation API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the keywords in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeMetadataKeywords API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the producer in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeMetadataProducer API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the publisher in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeMetadataPublisher API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the album in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeMetadataAlbum API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the artist in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeMetadataArtist API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the artwork in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeMetadataArtwork API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the description in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeMetadataDescription API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the software in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeMetadataSoftware API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the year in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeMetadataYear API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the genre in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeMetadataGenre API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the i XML in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeMetadataiXML API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the location ISO6709 in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeMetadataLocationISO6709 API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the make in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeMetadataMake API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the model in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeMetadataModel API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the arranger in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeMetadataArranger API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the encoded by in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeMetadataEncodedBy API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the original artist in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeMetadataOriginalArtist API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the performer in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeMetadataPerformer API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the composer in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeMetadataComposer API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the credits in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeMetadataCredits API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the phonogram rights in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeMetadataPhonogramRights API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the camera identifier in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeMetadataCameraIdentifier API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the camera frame readout time in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeMetadataCameraFrameReadoutTime API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the title in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeMetadataTitle API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the collection user in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeMetadataCollectionUser API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the rating user in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeMetadataRatingUser API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the location name in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeMetadataLocationName API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the location body in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeMetadataLocationBody API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the location note in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeMetadataLocationNote API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the location role in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeMetadataLocationRole API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the location date in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeMetadataLocationDate API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the direction facing in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeMetadataDirectionFacing API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the direction motion in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeMetadataDirectionMotion API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the preferred affine transform in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeMetadataPreferredAffineTransform API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the detected face in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeMetadataDetectedFace API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(2.0), visionos(1.0));
/// Identifies the detected human body in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeMetadataDetectedHumanBody API_AVAILABLE(macos(10.15), ios(13.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
/// Identifies the detected cat body in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeMetadataDetectedCatBody API_AVAILABLE(macos(10.15), ios(13.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
/// Identifies the detected dog body in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeMetadataDetectedDogBody API_AVAILABLE(macos(10.15), ios(13.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
/// Identifies the detected salient object in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeMetadataDetectedSalientObject API_AVAILABLE(macos(10.15), ios(13.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
/// Identifies the video orientation in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeMetadataVideoOrientation API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(2.0), visionos(1.0));
/// Identifies the content identifier in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeMetadataContentIdentifier API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(2.0), visionos(1.0));
/// Identifies the accessibility description in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeMetadataAccessibilityDescription API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0), watchos(7.0), visionos(1.0));
/// Identifies the is montage in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeMetadataIsMontage API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0));
/// Identifies the full frame rate playback intent in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeMetadataFullFrameRatePlaybackIntent API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), watchos(11.0), visionos(2.0));
/// Identifies the cinematic video intent in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeMetadataCinematicVideoIntent API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// Identifies the camera ISO sensitivity in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeMetadataCameraISOSensitivity API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// Identifies the camera white balance in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeMetadataCameraWhiteBalance API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// Identifies the white balance by CCT white balance factors in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeMetadataWhiteBalanceByCCTWhiteBalanceFactors API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// Identifies the white balance by CCT color matrices in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeMetadataWhiteBalanceByCCTColorMatrices API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// Identifies the camera shutter speed angle in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeMetadataCameraShutterSpeedAngle API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// Identifies the camera shutter speed time in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeMetadataCameraShutterSpeedTime API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// Identifies the camera lens iris f number in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeMetadataCameraLensIrisFNumber API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// Identifies the camera lens model in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeMetadataCameraLensModel API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// Identifies the camera focal length35mm equivalent in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeMetadataCameraFocalLength35mmEquivalent API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// Identifies the auto live photo in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeMetadataAutoLivePhoto API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0), visionos(1.0));
/// Identifies the live photo vitality score in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeMetadataLivePhotoVitalityScore API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0), visionos(1.0));
/// Identifies the live photo vitality scoring version in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeMetadataLivePhotoVitalityScoringVersion API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0), visionos(1.0));
/// Identifies the spatial over capture quality score in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeMetadataSpatialOverCaptureQualityScore API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0), visionos(1.0));
/// Identifies the spatial over capture quality scoring version in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeMetadataSpatialOverCaptureQualityScoringVersion API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0), visionos(1.0));
/// Identifies the location horizontal accuracy in meters in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeMetadataLocationHorizontalAccuracyInMeters API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0), watchos(7.0), visionos(1.0));
/// Identifies the AIME data in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeMetadataAIMEData API_AVAILABLE(macos(26.0), visionos(26.0), ios(26.0), tvos(26.0), watchos(26.0));
/// Identifies the presentation immersive media in a QuickTime movie.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierQuickTimeMetadataPresentationImmersiveMedia API_AVAILABLE(macos(26.0), visionos(26.0), ios(26.0), tvos(26.0), watchos(26.0));
/// Identifies the album in an iTunes file.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifieriTunesMetadataAlbum API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the artist in an iTunes file.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifieriTunesMetadataArtist API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the user comment in an iTunes file.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifieriTunesMetadataUserComment API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the cover art in an iTunes file.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifieriTunesMetadataCoverArt API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the copyright in an iTunes file.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifieriTunesMetadataCopyright API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the release date in an iTunes file.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifieriTunesMetadataReleaseDate API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the encoded by in an iTunes file.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifieriTunesMetadataEncodedBy API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the predefined genre in an iTunes file.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifieriTunesMetadataPredefinedGenre API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the user genre in an iTunes file.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifieriTunesMetadataUserGenre API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the song name in an iTunes file.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifieriTunesMetadataSongName API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the track sub title in an iTunes file.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifieriTunesMetadataTrackSubTitle API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the encoding tool in an iTunes file.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifieriTunesMetadataEncodingTool API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the composer in an iTunes file.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifieriTunesMetadataComposer API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the album artist in an iTunes file.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifieriTunesMetadataAlbumArtist API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the account kind in an iTunes file.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifieriTunesMetadataAccountKind API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the apple ID in an iTunes file.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifieriTunesMetadataAppleID API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the artist ID in an iTunes file.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifieriTunesMetadataArtistID API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the song ID in an iTunes file.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifieriTunesMetadataSongID API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the disc compilation in an iTunes file.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifieriTunesMetadataDiscCompilation API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the disc number in an iTunes file.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifieriTunesMetadataDiscNumber API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the genre ID in an iTunes file.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifieriTunesMetadataGenreID API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the grouping in an iTunes file.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifieriTunesMetadataGrouping API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the playlist ID in an iTunes file.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifieriTunesMetadataPlaylistID API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the content rating in an iTunes file.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifieriTunesMetadataContentRating API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the beats per min in an iTunes file.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifieriTunesMetadataBeatsPerMin API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the track number in an iTunes file.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifieriTunesMetadataTrackNumber API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the art director in an iTunes file.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifieriTunesMetadataArtDirector API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the arranger in an iTunes file.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifieriTunesMetadataArranger API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the author in an iTunes file.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifieriTunesMetadataAuthor API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the lyrics in an iTunes file.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifieriTunesMetadataLyrics API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the acknowledgement in an iTunes file.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifieriTunesMetadataAcknowledgement API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the conductor in an iTunes file.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifieriTunesMetadataConductor API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the description in an iTunes file.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifieriTunesMetadataDescription API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the director in an iTunes file.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifieriTunesMetadataDirector API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the EQ in an iTunes file.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifieriTunesMetadataEQ API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the liner notes in an iTunes file.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifieriTunesMetadataLinerNotes API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the record company in an iTunes file.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifieriTunesMetadataRecordCompany API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the original artist in an iTunes file.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifieriTunesMetadataOriginalArtist API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the phonogram rights in an iTunes file.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifieriTunesMetadataPhonogramRights API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the producer in an iTunes file.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifieriTunesMetadataProducer API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the performer in an iTunes file.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifieriTunesMetadataPerformer API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the publisher in an iTunes file.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifieriTunesMetadataPublisher API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the sound engineer in an iTunes file.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifieriTunesMetadataSoundEngineer API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the soloist in an iTunes file.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifieriTunesMetadataSoloist API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the credits in an iTunes file.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifieriTunesMetadataCredits API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the thanks in an iTunes file.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifieriTunesMetadataThanks API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the online extras in an iTunes file.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifieriTunesMetadataOnlineExtras API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the exec producer in an iTunes file.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifieriTunesMetadataExecProducer API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the audio encryption in an ID3 tag.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierID3MetadataAudioEncryption API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the attached picture in an ID3 tag.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierID3MetadataAttachedPicture API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the audio seek point index in an ID3 tag.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierID3MetadataAudioSeekPointIndex API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the comments in an ID3 tag.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierID3MetadataComments API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the commercial in an ID3 tag.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierID3MetadataCommercial API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(2.0), visionos(1.0));
/// Identifies the commerical in an ID3 tag.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierID3MetadataCommerical API_DEPRECATED("No longer supported.", macos(10.10, 10.11), ios(8.0, 9.0), tvos(9.0, 9.0), watchos(1.0, 1.0)) API_UNAVAILABLE(visionos);
/// Identifies the encryption in an ID3 tag.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierID3MetadataEncryption API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the equalization in an ID3 tag.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierID3MetadataEqualization API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the equalization2 in an ID3 tag.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierID3MetadataEqualization2 API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the event timing codes in an ID3 tag.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierID3MetadataEventTimingCodes API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the general encapsulated object in an ID3 tag.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierID3MetadataGeneralEncapsulatedObject API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the group identifier in an ID3 tag.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierID3MetadataGroupIdentifier API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the involved people list_v23 in an ID3 tag.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierID3MetadataInvolvedPeopleList_v23 API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the link in an ID3 tag.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierID3MetadataLink API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the music CD identifier in an ID3 tag.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierID3MetadataMusicCDIdentifier API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the MPEG location lookup table in an ID3 tag.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierID3MetadataMPEGLocationLookupTable API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the ownership in an ID3 tag.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierID3MetadataOwnership API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the private in an ID3 tag.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierID3MetadataPrivate API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the play counter in an ID3 tag.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierID3MetadataPlayCounter API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the popularimeter in an ID3 tag.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierID3MetadataPopularimeter API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the position synchronization in an ID3 tag.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierID3MetadataPositionSynchronization API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the recommended buffer size in an ID3 tag.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierID3MetadataRecommendedBufferSize API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the relative volume adjustment in an ID3 tag.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierID3MetadataRelativeVolumeAdjustment API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the relative volume adjustment2 in an ID3 tag.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierID3MetadataRelativeVolumeAdjustment2 API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the reverb in an ID3 tag.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierID3MetadataReverb API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the seek in an ID3 tag.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierID3MetadataSeek API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the signature in an ID3 tag.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierID3MetadataSignature API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the synchronized lyric in an ID3 tag.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierID3MetadataSynchronizedLyric API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the synchronized tempo codes in an ID3 tag.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierID3MetadataSynchronizedTempoCodes API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the album title in an ID3 tag.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierID3MetadataAlbumTitle API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the beats per minute in an ID3 tag.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierID3MetadataBeatsPerMinute API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the composer in an ID3 tag.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierID3MetadataComposer API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the content type in an ID3 tag.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierID3MetadataContentType API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the copyright in an ID3 tag.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierID3MetadataCopyright API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the date in an ID3 tag.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierID3MetadataDate API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the encoding time in an ID3 tag.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierID3MetadataEncodingTime API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the playlist delay in an ID3 tag.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierID3MetadataPlaylistDelay API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the original release time in an ID3 tag.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierID3MetadataOriginalReleaseTime API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the recording time in an ID3 tag.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierID3MetadataRecordingTime API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the release time in an ID3 tag.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierID3MetadataReleaseTime API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the tagging time in an ID3 tag.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierID3MetadataTaggingTime API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the encoded by in an ID3 tag.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierID3MetadataEncodedBy API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the lyricist in an ID3 tag.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierID3MetadataLyricist API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the file type in an ID3 tag.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierID3MetadataFileType API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the time in an ID3 tag.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierID3MetadataTime API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the involved people list_v24 in an ID3 tag.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierID3MetadataInvolvedPeopleList_v24 API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the content group description in an ID3 tag.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierID3MetadataContentGroupDescription API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the title description in an ID3 tag.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierID3MetadataTitleDescription API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the sub title in an ID3 tag.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierID3MetadataSubTitle API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the initial key in an ID3 tag.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierID3MetadataInitialKey API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the language in an ID3 tag.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierID3MetadataLanguage API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the length in an ID3 tag.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierID3MetadataLength API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the musician credits list in an ID3 tag.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierID3MetadataMusicianCreditsList API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the media type in an ID3 tag.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierID3MetadataMediaType API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the mood in an ID3 tag.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierID3MetadataMood API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the original album title in an ID3 tag.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierID3MetadataOriginalAlbumTitle API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the original filename in an ID3 tag.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierID3MetadataOriginalFilename API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the original lyricist in an ID3 tag.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierID3MetadataOriginalLyricist API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the original artist in an ID3 tag.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierID3MetadataOriginalArtist API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the original release year in an ID3 tag.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierID3MetadataOriginalReleaseYear API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the file owner in an ID3 tag.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierID3MetadataFileOwner API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the lead performer in an ID3 tag.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierID3MetadataLeadPerformer API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the band in an ID3 tag.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierID3MetadataBand API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the conductor in an ID3 tag.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierID3MetadataConductor API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the modified by in an ID3 tag.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierID3MetadataModifiedBy API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the part of a set in an ID3 tag.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierID3MetadataPartOfASet API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the produced notice in an ID3 tag.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierID3MetadataProducedNotice API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the publisher in an ID3 tag.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierID3MetadataPublisher API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the track number in an ID3 tag.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierID3MetadataTrackNumber API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the recording dates in an ID3 tag.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierID3MetadataRecordingDates API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the internet radio station name in an ID3 tag.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierID3MetadataInternetRadioStationName API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the internet radio station owner in an ID3 tag.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierID3MetadataInternetRadioStationOwner API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the size in an ID3 tag.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierID3MetadataSize API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the album sort order in an ID3 tag.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierID3MetadataAlbumSortOrder API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the performer sort order in an ID3 tag.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierID3MetadataPerformerSortOrder API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the title sort order in an ID3 tag.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierID3MetadataTitleSortOrder API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the international standard recording code in an ID3 tag.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierID3MetadataInternationalStandardRecordingCode API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the encoded with in an ID3 tag.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierID3MetadataEncodedWith API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the set subtitle in an ID3 tag.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierID3MetadataSetSubtitle API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the year in an ID3 tag.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierID3MetadataYear API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the user text in an ID3 tag.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierID3MetadataUserText API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the unique file identifier in an ID3 tag.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierID3MetadataUniqueFileIdentifier API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the terms of use in an ID3 tag.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierID3MetadataTermsOfUse API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the unsynchronized lyric in an ID3 tag.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierID3MetadataUnsynchronizedLyric API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the commercial information in an ID3 tag.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierID3MetadataCommercialInformation API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the copyright information in an ID3 tag.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierID3MetadataCopyrightInformation API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the official audio file webpage in an ID3 tag.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierID3MetadataOfficialAudioFileWebpage API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the official artist webpage in an ID3 tag.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierID3MetadataOfficialArtistWebpage API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the official audio source webpage in an ID3 tag.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierID3MetadataOfficialAudioSourceWebpage API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the official internet radio station homepage in an ID3 tag.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierID3MetadataOfficialInternetRadioStationHomepage API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the payment in an ID3 tag.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierID3MetadataPayment API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the official publisher webpage in an ID3 tag.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierID3MetadataOfficialPublisherWebpage API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the user URL in an ID3 tag.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierID3MetadataUserURL API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the stream title of an internet radio stream.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierIcyMetadataStreamTitle API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Identifies the stream URL of an internet radio stream.
extern const AVMetadataIdentifier _Nonnull AVMetadataIdentifierIcyMetadataStreamURL API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));

#ifdef __cplusplus
}
#endif
