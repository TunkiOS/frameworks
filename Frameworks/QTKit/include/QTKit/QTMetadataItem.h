#import <Foundation/Foundation.h>
#import <QTKit/QTKitDefines.h>
#import <QTKit/QTTime.h>

NS_ASSUME_NONNULL_BEGIN

/// The format of metadata stored as QuickTime user data.
QTKIT_EXTERN NSString * const QTMetadataFormatQuickTimeUserData;
/// The format of metadata stored as QuickTime metadata.
QTKIT_EXTERN NSString * const QTMetadataFormatQuickTimeMetadata;
/// The format of metadata stored as iTunes metadata.
QTKIT_EXTERN NSString * const QTMetadataFormatiTunesMetadata;
/// The format of metadata stored as ID3 tags.
QTKIT_EXTERN NSString * const QTMetadataFormatID3Metadata;
/// The key space of common keys.
QTKIT_EXTERN NSString * const QTMetadataKeySpaceCommon;
/// The key space of QuickTime user data keys.
QTKIT_EXTERN NSString * const QTMetadataKeySpaceQuickTimeUserData;
/// The key space of QuickTime metadata keys.
QTKIT_EXTERN NSString * const QTMetadataKeySpaceQuickTimeMetadata;
/// The key space of iTunes keys.
QTKIT_EXTERN NSString * const QTMetadataKeySpaceiTunes;
/// The key space of ID3 keys.
QTKIT_EXTERN NSString * const QTMetadataKeySpaceID3;
/// Common key, which every format maps its own to: title.
QTKIT_EXTERN NSString * const QTMetadataCommonKeyTitle;
/// Common key, which every format maps its own to: creator.
QTKIT_EXTERN NSString * const QTMetadataCommonKeyCreator;
/// Common key, which every format maps its own to: subject.
QTKIT_EXTERN NSString * const QTMetadataCommonKeySubject;
/// Common key, which every format maps its own to: description.
QTKIT_EXTERN NSString * const QTMetadataCommonKeyDescription;
/// Common key, which every format maps its own to: publisher.
QTKIT_EXTERN NSString * const QTMetadataCommonKeyPublisher;
/// Common key, which every format maps its own to: contributor.
QTKIT_EXTERN NSString * const QTMetadataCommonKeyContributor;
/// Common key, which every format maps its own to: creation date.
QTKIT_EXTERN NSString * const QTMetadataCommonKeyCreationDate;
/// Common key, which every format maps its own to: last modified date.
QTKIT_EXTERN NSString * const QTMetadataCommonKeyLastModifiedDate;
/// Common key, which every format maps its own to: type.
QTKIT_EXTERN NSString * const QTMetadataCommonKeyType;
/// Common key, which every format maps its own to: format.
QTKIT_EXTERN NSString * const QTMetadataCommonKeyFormat;
/// Common key, which every format maps its own to: identifier.
QTKIT_EXTERN NSString * const QTMetadataCommonKeyIdentifier;
/// Common key, which every format maps its own to: source.
QTKIT_EXTERN NSString * const QTMetadataCommonKeySource;
/// Common key, which every format maps its own to: language.
QTKIT_EXTERN NSString * const QTMetadataCommonKeyLanguage;
/// Common key, which every format maps its own to: relation.
QTKIT_EXTERN NSString * const QTMetadataCommonKeyRelation;
/// Common key, which every format maps its own to: location.
QTKIT_EXTERN NSString * const QTMetadataCommonKeyLocation;
/// Common key, which every format maps its own to: copyrights.
QTKIT_EXTERN NSString * const QTMetadataCommonKeyCopyrights;
/// Common key, which every format maps its own to: album name.
QTKIT_EXTERN NSString * const QTMetadataCommonKeyAlbumName;
/// Common key, which every format maps its own to: author.
QTKIT_EXTERN NSString * const QTMetadataCommonKeyAuthor;
/// Common key, which every format maps its own to: artist.
QTKIT_EXTERN NSString * const QTMetadataCommonKeyArtist;
/// Common key, which every format maps its own to: artwork.
QTKIT_EXTERN NSString * const QTMetadataCommonKeyArtwork;
/// Common key, which every format maps its own to: make.
QTKIT_EXTERN NSString * const QTMetadataCommonKeyMake;
/// Common key, which every format maps its own to: model.
QTKIT_EXTERN NSString * const QTMetadataCommonKeyModel;
/// Common key, which every format maps its own to: software.
QTKIT_EXTERN NSString * const QTMetadataCommonKeySoftware;
/// Common key, which every format maps its own to: comment.
QTKIT_EXTERN NSString * const QTMetadataCommonKeyComment;
/// QuickTime user data key: album.
QTKIT_EXTERN NSString * const QTMetadataQuickTimeUserDataKeyAlbum;
/// QuickTime user data key: arranger.
QTKIT_EXTERN NSString * const QTMetadataQuickTimeUserDataKeyArranger;
/// QuickTime user data key: artist.
QTKIT_EXTERN NSString * const QTMetadataQuickTimeUserDataKeyArtist;
/// QuickTime user data key: author.
QTKIT_EXTERN NSString * const QTMetadataQuickTimeUserDataKeyAuthor;
/// QuickTime user data key: chapter.
QTKIT_EXTERN NSString * const QTMetadataQuickTimeUserDataKeyChapter;
/// QuickTime user data key: comment.
QTKIT_EXTERN NSString * const QTMetadataQuickTimeUserDataKeyComment;
/// QuickTime user data key: composer.
QTKIT_EXTERN NSString * const QTMetadataQuickTimeUserDataKeyComposer;
/// QuickTime user data key: copyright.
QTKIT_EXTERN NSString * const QTMetadataQuickTimeUserDataKeyCopyright;
/// QuickTime user data key: creation date.
QTKIT_EXTERN NSString * const QTMetadataQuickTimeUserDataKeyCreationDate;
/// QuickTime user data key: description.
QTKIT_EXTERN NSString * const QTMetadataQuickTimeUserDataKeyDescription;
/// QuickTime user data key: director.
QTKIT_EXTERN NSString * const QTMetadataQuickTimeUserDataKeyDirector;
/// QuickTime user data key: disclaimer.
QTKIT_EXTERN NSString * const QTMetadataQuickTimeUserDataKeyDisclaimer;
/// QuickTime user data key: encoded by.
QTKIT_EXTERN NSString * const QTMetadataQuickTimeUserDataKeyEncodedBy;
/// QuickTime user data key: full name.
QTKIT_EXTERN NSString * const QTMetadataQuickTimeUserDataKeyFullName;
/// QuickTime user data key: genre.
QTKIT_EXTERN NSString * const QTMetadataQuickTimeUserDataKeyGenre;
/// QuickTime user data key: host computer.
QTKIT_EXTERN NSString * const QTMetadataQuickTimeUserDataKeyHostComputer;
/// QuickTime user data key: information.
QTKIT_EXTERN NSString * const QTMetadataQuickTimeUserDataKeyInformation;
/// QuickTime user data key: keywords.
QTKIT_EXTERN NSString * const QTMetadataQuickTimeUserDataKeyKeywords;
/// QuickTime user data key: make.
QTKIT_EXTERN NSString * const QTMetadataQuickTimeUserDataKeyMake;
/// QuickTime user data key: model.
QTKIT_EXTERN NSString * const QTMetadataQuickTimeUserDataKeyModel;
/// QuickTime user data key: original artist.
QTKIT_EXTERN NSString * const QTMetadataQuickTimeUserDataKeyOriginalArtist;
/// QuickTime user data key: original format.
QTKIT_EXTERN NSString * const QTMetadataQuickTimeUserDataKeyOriginalFormat;
/// QuickTime user data key: original source.
QTKIT_EXTERN NSString * const QTMetadataQuickTimeUserDataKeyOriginalSource;
/// QuickTime user data key: performers.
QTKIT_EXTERN NSString * const QTMetadataQuickTimeUserDataKeyPerformers;
/// QuickTime user data key: producer.
QTKIT_EXTERN NSString * const QTMetadataQuickTimeUserDataKeyProducer;
/// QuickTime user data key: publisher.
QTKIT_EXTERN NSString * const QTMetadataQuickTimeUserDataKeyPublisher;
/// QuickTime user data key: product.
QTKIT_EXTERN NSString * const QTMetadataQuickTimeUserDataKeyProduct;
/// QuickTime user data key: software.
QTKIT_EXTERN NSString * const QTMetadataQuickTimeUserDataKeySoftware;
/// QuickTime user data key: special playback requirements.
QTKIT_EXTERN NSString * const QTMetadataQuickTimeUserDataKeySpecialPlaybackRequirements;
/// QuickTime user data key: track.
QTKIT_EXTERN NSString * const QTMetadataQuickTimeUserDataKeyTrack;
/// QuickTime user data key: warning.
QTKIT_EXTERN NSString * const QTMetadataQuickTimeUserDataKeyWarning;
/// QuickTime user data key: writer.
QTKIT_EXTERN NSString * const QTMetadataQuickTimeUserDataKeyWriter;
/// QuickTime user data key: URL link.
QTKIT_EXTERN NSString * const QTMetadataQuickTimeUserDataKeyURLLink;
/// QuickTime user data key: location ISO6709.
QTKIT_EXTERN NSString * const QTMetadataQuickTimeUserDataKeyLocationISO6709;
/// QuickTime user data key: track name.
QTKIT_EXTERN NSString * const QTMetadataQuickTimeUserDataKeyTrackName;
/// QuickTime user data key: credits.
QTKIT_EXTERN NSString * const QTMetadataQuickTimeUserDataKeyCredits;
/// QuickTime user data key: phonogram rights.
QTKIT_EXTERN NSString * const QTMetadataQuickTimeUserDataKeyPhonogramRights;
/// ISO user data key: copyright.
QTKIT_EXTERN NSString * const QTMetadataISOUserDataKeyCopyright;
/// 3GPP user data key: copyright.
QTKIT_EXTERN NSString * const QTMetadata3GPUserDataKeyCopyright;
/// 3GPP user data key: author.
QTKIT_EXTERN NSString * const QTMetadata3GPUserDataKeyAuthor;
/// 3GPP user data key: performer.
QTKIT_EXTERN NSString * const QTMetadata3GPUserDataKeyPerformer;
/// 3GPP user data key: genre.
QTKIT_EXTERN NSString * const QTMetadata3GPUserDataKeyGenre;
/// 3GPP user data key: recording year.
QTKIT_EXTERN NSString * const QTMetadata3GPUserDataKeyRecordingYear;
/// 3GPP user data key: location.
QTKIT_EXTERN NSString * const QTMetadata3GPUserDataKeyLocation;
/// 3GPP user data key: title.
QTKIT_EXTERN NSString * const QTMetadata3GPUserDataKeyTitle;
/// 3GPP user data key: description.
QTKIT_EXTERN NSString * const QTMetadata3GPUserDataKeyDescription;
/// QuickTime metadata key: author.
QTKIT_EXTERN NSString * const QTMetadataQuickTimeMetadataKeyAuthor;
/// QuickTime metadata key: comment.
QTKIT_EXTERN NSString * const QTMetadataQuickTimeMetadataKeyComment;
/// QuickTime metadata key: copyright.
QTKIT_EXTERN NSString * const QTMetadataQuickTimeMetadataKeyCopyright;
/// QuickTime metadata key: creation date.
QTKIT_EXTERN NSString * const QTMetadataQuickTimeMetadataKeyCreationDate;
/// QuickTime metadata key: director.
QTKIT_EXTERN NSString * const QTMetadataQuickTimeMetadataKeyDirector;
/// QuickTime metadata key: display name.
QTKIT_EXTERN NSString * const QTMetadataQuickTimeMetadataKeyDisplayName;
/// QuickTime metadata key: information.
QTKIT_EXTERN NSString * const QTMetadataQuickTimeMetadataKeyInformation;
/// QuickTime metadata key: keywords.
QTKIT_EXTERN NSString * const QTMetadataQuickTimeMetadataKeyKeywords;
/// QuickTime metadata key: producer.
QTKIT_EXTERN NSString * const QTMetadataQuickTimeMetadataKeyProducer;
/// QuickTime metadata key: publisher.
QTKIT_EXTERN NSString * const QTMetadataQuickTimeMetadataKeyPublisher;
/// QuickTime metadata key: album.
QTKIT_EXTERN NSString * const QTMetadataQuickTimeMetadataKeyAlbum;
/// QuickTime metadata key: artist.
QTKIT_EXTERN NSString * const QTMetadataQuickTimeMetadataKeyArtist;
/// QuickTime metadata key: artwork.
QTKIT_EXTERN NSString * const QTMetadataQuickTimeMetadataKeyArtwork;
/// QuickTime metadata key: description.
QTKIT_EXTERN NSString * const QTMetadataQuickTimeMetadataKeyDescription;
/// QuickTime metadata key: software.
QTKIT_EXTERN NSString * const QTMetadataQuickTimeMetadataKeySoftware;
/// QuickTime metadata key: year.
QTKIT_EXTERN NSString * const QTMetadataQuickTimeMetadataKeyYear;
/// QuickTime metadata key: genre.
QTKIT_EXTERN NSString * const QTMetadataQuickTimeMetadataKeyGenre;
/// QuickTime metadata key: i XML.
QTKIT_EXTERN NSString * const QTMetadataQuickTimeMetadataKeyiXML;
/// QuickTime metadata key: location ISO6709.
QTKIT_EXTERN NSString * const QTMetadataQuickTimeMetadataKeyLocationISO6709;
/// QuickTime metadata key: make.
QTKIT_EXTERN NSString * const QTMetadataQuickTimeMetadataKeyMake;
/// QuickTime metadata key: model.
QTKIT_EXTERN NSString * const QTMetadataQuickTimeMetadataKeyModel;
/// QuickTime metadata key: arranger.
QTKIT_EXTERN NSString * const QTMetadataQuickTimeMetadataKeyArranger;
/// QuickTime metadata key: encoded by.
QTKIT_EXTERN NSString * const QTMetadataQuickTimeMetadataKeyEncodedBy;
/// QuickTime metadata key: original artist.
QTKIT_EXTERN NSString * const QTMetadataQuickTimeMetadataKeyOriginalArtist;
/// QuickTime metadata key: performer.
QTKIT_EXTERN NSString * const QTMetadataQuickTimeMetadataKeyPerformer;
/// QuickTime metadata key: composer.
QTKIT_EXTERN NSString * const QTMetadataQuickTimeMetadataKeyComposer;
/// QuickTime metadata key: credits.
QTKIT_EXTERN NSString * const QTMetadataQuickTimeMetadataKeyCredits;
/// QuickTime metadata key: phonogram rights.
QTKIT_EXTERN NSString * const QTMetadataQuickTimeMetadataKeyPhonogramRights;
/// iTunes metadata key: album.
QTKIT_EXTERN NSString * const QTMetadataiTunesMetadataKeyAlbum;
/// iTunes metadata key: artist.
QTKIT_EXTERN NSString * const QTMetadataiTunesMetadataKeyArtist;
/// iTunes metadata key: user comment.
QTKIT_EXTERN NSString * const QTMetadataiTunesMetadataKeyUserComment;
/// iTunes metadata key: cover art.
QTKIT_EXTERN NSString * const QTMetadataiTunesMetadataKeyCoverArt;
/// iTunes metadata key: copyright.
QTKIT_EXTERN NSString * const QTMetadataiTunesMetadataKeyCopyright;
/// iTunes metadata key: release date.
QTKIT_EXTERN NSString * const QTMetadataiTunesMetadataKeyReleaseDate;
/// iTunes metadata key: encoded by.
QTKIT_EXTERN NSString * const QTMetadataiTunesMetadataKeyEncodedBy;
/// iTunes metadata key: predefined genre.
QTKIT_EXTERN NSString * const QTMetadataiTunesMetadataKeyPredefinedGenre;
/// iTunes metadata key: user genre.
QTKIT_EXTERN NSString * const QTMetadataiTunesMetadataKeyUserGenre;
/// iTunes metadata key: song name.
QTKIT_EXTERN NSString * const QTMetadataiTunesMetadataKeySongName;
/// iTunes metadata key: track sub title.
QTKIT_EXTERN NSString * const QTMetadataiTunesMetadataKeyTrackSubTitle;
/// iTunes metadata key: encoding tool.
QTKIT_EXTERN NSString * const QTMetadataiTunesMetadataKeyEncodingTool;
/// iTunes metadata key: composer.
QTKIT_EXTERN NSString * const QTMetadataiTunesMetadataKeyComposer;
/// iTunes metadata key: album artist.
QTKIT_EXTERN NSString * const QTMetadataiTunesMetadataKeyAlbumArtist;
/// iTunes metadata key: account kind.
QTKIT_EXTERN NSString * const QTMetadataiTunesMetadataKeyAccountKind;
/// iTunes metadata key: apple ID.
QTKIT_EXTERN NSString * const QTMetadataiTunesMetadataKeyAppleID;
/// iTunes metadata key: artist ID.
QTKIT_EXTERN NSString * const QTMetadataiTunesMetadataKeyArtistID;
/// iTunes metadata key: song ID.
QTKIT_EXTERN NSString * const QTMetadataiTunesMetadataKeySongID;
/// iTunes metadata key: disc compilation.
QTKIT_EXTERN NSString * const QTMetadataiTunesMetadataKeyDiscCompilation;
/// iTunes metadata key: disc number.
QTKIT_EXTERN NSString * const QTMetadataiTunesMetadataKeyDiscNumber;
/// iTunes metadata key: genre ID.
QTKIT_EXTERN NSString * const QTMetadataiTunesMetadataKeyGenreID;
/// iTunes metadata key: grouping.
QTKIT_EXTERN NSString * const QTMetadataiTunesMetadataKeyGrouping;
/// iTunes metadata key: playlist ID.
QTKIT_EXTERN NSString * const QTMetadataiTunesMetadataKeyPlaylistID;
/// iTunes metadata key: content rating.
QTKIT_EXTERN NSString * const QTMetadataiTunesMetadataKeyContentRating;
/// iTunes metadata key: beats per min.
QTKIT_EXTERN NSString * const QTMetadataiTunesMetadataKeyBeatsPerMin;
/// iTunes metadata key: track number.
QTKIT_EXTERN NSString * const QTMetadataiTunesMetadataKeyTrackNumber;
/// iTunes metadata key: art director.
QTKIT_EXTERN NSString * const QTMetadataiTunesMetadataKeyArtDirector;
/// iTunes metadata key: arranger.
QTKIT_EXTERN NSString * const QTMetadataiTunesMetadataKeyArranger;
/// iTunes metadata key: author.
QTKIT_EXTERN NSString * const QTMetadataiTunesMetadataKeyAuthor;
/// iTunes metadata key: lyrics.
QTKIT_EXTERN NSString * const QTMetadataiTunesMetadataKeyLyrics;
/// iTunes metadata key: acknowledgement.
QTKIT_EXTERN NSString * const QTMetadataiTunesMetadataKeyAcknowledgement;
/// iTunes metadata key: conductor.
QTKIT_EXTERN NSString * const QTMetadataiTunesMetadataKeyConductor;
/// iTunes metadata key: description.
QTKIT_EXTERN NSString * const QTMetadataiTunesMetadataKeyDescription;
/// iTunes metadata key: director.
QTKIT_EXTERN NSString * const QTMetadataiTunesMetadataKeyDirector;
/// iTunes metadata key: EQ.
QTKIT_EXTERN NSString * const QTMetadataiTunesMetadataKeyEQ;
/// iTunes metadata key: liner notes.
QTKIT_EXTERN NSString * const QTMetadataiTunesMetadataKeyLinerNotes;
/// iTunes metadata key: record company.
QTKIT_EXTERN NSString * const QTMetadataiTunesMetadataKeyRecordCompany;
/// iTunes metadata key: original artist.
QTKIT_EXTERN NSString * const QTMetadataiTunesMetadataKeyOriginalArtist;
/// iTunes metadata key: phonogram rights.
QTKIT_EXTERN NSString * const QTMetadataiTunesMetadataKeyPhonogramRights;
/// iTunes metadata key: producer.
QTKIT_EXTERN NSString * const QTMetadataiTunesMetadataKeyProducer;
/// iTunes metadata key: performer.
QTKIT_EXTERN NSString * const QTMetadataiTunesMetadataKeyPerformer;
/// iTunes metadata key: publisher.
QTKIT_EXTERN NSString * const QTMetadataiTunesMetadataKeyPublisher;
/// iTunes metadata key: sound engineer.
QTKIT_EXTERN NSString * const QTMetadataiTunesMetadataKeySoundEngineer;
/// iTunes metadata key: soloist.
QTKIT_EXTERN NSString * const QTMetadataiTunesMetadataKeySoloist;
/// iTunes metadata key: credits.
QTKIT_EXTERN NSString * const QTMetadataiTunesMetadataKeyCredits;
/// iTunes metadata key: thanks.
QTKIT_EXTERN NSString * const QTMetadataiTunesMetadataKeyThanks;
/// iTunes metadata key: online extras.
QTKIT_EXTERN NSString * const QTMetadataiTunesMetadataKeyOnlineExtras;
/// iTunes metadata key: exec producer.
QTKIT_EXTERN NSString * const QTMetadataiTunesMetadataKeyExecProducer;
/// ID3 tag key: audio encryption.
QTKIT_EXTERN NSString * const QTMetadataID3MetadataKeyAudioEncryption;
/// ID3 tag key: attached picture.
QTKIT_EXTERN NSString * const QTMetadataID3MetadataKeyAttachedPicture;
/// ID3 tag key: audio seek point index.
QTKIT_EXTERN NSString * const QTMetadataID3MetadataKeyAudioSeekPointIndex;
/// ID3 tag key: comments.
QTKIT_EXTERN NSString * const QTMetadataID3MetadataKeyComments;
/// ID3 tag key: commerical.
QTKIT_EXTERN NSString * const QTMetadataID3MetadataKeyCommerical;
/// ID3 tag key: encryption.
QTKIT_EXTERN NSString * const QTMetadataID3MetadataKeyEncryption;
/// ID3 tag key: equalization.
QTKIT_EXTERN NSString * const QTMetadataID3MetadataKeyEqualization;
/// ID3 tag key: equalization2.
QTKIT_EXTERN NSString * const QTMetadataID3MetadataKeyEqualization2;
/// ID3 tag key: event timing codes.
QTKIT_EXTERN NSString * const QTMetadataID3MetadataKeyEventTimingCodes;
/// ID3 tag key: general encapsulated object.
QTKIT_EXTERN NSString * const QTMetadataID3MetadataKeyGeneralEncapsulatedObject;
/// ID3 tag key: group identifier.
QTKIT_EXTERN NSString * const QTMetadataID3MetadataKeyGroupIdentifier;
/// ID3 tag key: involved people list (ID3 v2.3).
QTKIT_EXTERN NSString * const QTMetadataID3MetadataKeyInvolvedPeopleList_v23;
/// ID3 tag key: link.
QTKIT_EXTERN NSString * const QTMetadataID3MetadataKeyLink;
/// ID3 tag key: music CD identifier.
QTKIT_EXTERN NSString * const QTMetadataID3MetadataKeyMusicCDIdentifier;
/// ID3 tag key: MPEG location lookup table.
QTKIT_EXTERN NSString * const QTMetadataID3MetadataKeyMPEGLocationLookupTable;
/// ID3 tag key: ownership.
QTKIT_EXTERN NSString * const QTMetadataID3MetadataKeyOwnership;
/// ID3 tag key: private.
QTKIT_EXTERN NSString * const QTMetadataID3MetadataKeyPrivate;
/// ID3 tag key: play counter.
QTKIT_EXTERN NSString * const QTMetadataID3MetadataKeyPlayCounter;
/// ID3 tag key: popularimeter.
QTKIT_EXTERN NSString * const QTMetadataID3MetadataKeyPopularimeter;
/// ID3 tag key: position synchronization.
QTKIT_EXTERN NSString * const QTMetadataID3MetadataKeyPositionSynchronization;
/// ID3 tag key: recommended buffer size.
QTKIT_EXTERN NSString * const QTMetadataID3MetadataKeyRecommendedBufferSize;
/// ID3 tag key: relative volume adjustment.
QTKIT_EXTERN NSString * const QTMetadataID3MetadataKeyRelativeVolumeAdjustment;
/// ID3 tag key: relative volume adjustment2.
QTKIT_EXTERN NSString * const QTMetadataID3MetadataKeyRelativeVolumeAdjustment2;
/// ID3 tag key: reverb.
QTKIT_EXTERN NSString * const QTMetadataID3MetadataKeyReverb;
/// ID3 tag key: seek.
QTKIT_EXTERN NSString * const QTMetadataID3MetadataKeySeek;
/// ID3 tag key: signature.
QTKIT_EXTERN NSString * const QTMetadataID3MetadataKeySignature;
/// ID3 tag key: synchronized lyric.
QTKIT_EXTERN NSString * const QTMetadataID3MetadataKeySynchronizedLyric;
/// ID3 tag key: synchronized tempo codes.
QTKIT_EXTERN NSString * const QTMetadataID3MetadataKeySynchronizedTempoCodes;
/// ID3 tag key: album title.
QTKIT_EXTERN NSString * const QTMetadataID3MetadataKeyAlbumTitle;
/// ID3 tag key: beats per minute.
QTKIT_EXTERN NSString * const QTMetadataID3MetadataKeyBeatsPerMinute;
/// ID3 tag key: composer.
QTKIT_EXTERN NSString * const QTMetadataID3MetadataKeyComposer;
/// ID3 tag key: content type.
QTKIT_EXTERN NSString * const QTMetadataID3MetadataKeyContentType;
/// ID3 tag key: copyright.
QTKIT_EXTERN NSString * const QTMetadataID3MetadataKeyCopyright;
/// ID3 tag key: date.
QTKIT_EXTERN NSString * const QTMetadataID3MetadataKeyDate;
/// ID3 tag key: encoding time.
QTKIT_EXTERN NSString * const QTMetadataID3MetadataKeyEncodingTime;
/// ID3 tag key: playlist delay.
QTKIT_EXTERN NSString * const QTMetadataID3MetadataKeyPlaylistDelay;
/// ID3 tag key: original release time.
QTKIT_EXTERN NSString * const QTMetadataID3MetadataKeyOriginalReleaseTime;
/// ID3 tag key: recording time.
QTKIT_EXTERN NSString * const QTMetadataID3MetadataKeyRecordingTime;
/// ID3 tag key: release time.
QTKIT_EXTERN NSString * const QTMetadataID3MetadataKeyReleaseTime;
/// ID3 tag key: tagging time.
QTKIT_EXTERN NSString * const QTMetadataID3MetadataKeyTaggingTime;
/// ID3 tag key: encoded by.
QTKIT_EXTERN NSString * const QTMetadataID3MetadataKeyEncodedBy;
/// ID3 tag key: lyricist.
QTKIT_EXTERN NSString * const QTMetadataID3MetadataKeyLyricist;
/// ID3 tag key: file type.
QTKIT_EXTERN NSString * const QTMetadataID3MetadataKeyFileType;
/// ID3 tag key: time.
QTKIT_EXTERN NSString * const QTMetadataID3MetadataKeyTime;
/// ID3 tag key: involved people list (ID3 v2.4).
QTKIT_EXTERN NSString * const QTMetadataID3MetadataKeyInvolvedPeopleList_v24;
/// ID3 tag key: content group description.
QTKIT_EXTERN NSString * const QTMetadataID3MetadataKeyContentGroupDescription;
/// ID3 tag key: title description.
QTKIT_EXTERN NSString * const QTMetadataID3MetadataKeyTitleDescription;
/// ID3 tag key: sub title.
QTKIT_EXTERN NSString * const QTMetadataID3MetadataKeySubTitle;
/// ID3 tag key: initial key.
QTKIT_EXTERN NSString * const QTMetadataID3MetadataKeyInitialKey;
/// ID3 tag key: language.
QTKIT_EXTERN NSString * const QTMetadataID3MetadataKeyLanguage;
/// ID3 tag key: length.
QTKIT_EXTERN NSString * const QTMetadataID3MetadataKeyLength;
/// ID3 tag key: musician credits list.
QTKIT_EXTERN NSString * const QTMetadataID3MetadataKeyMusicianCreditsList;
/// ID3 tag key: media type.
QTKIT_EXTERN NSString * const QTMetadataID3MetadataKeyMediaType;
/// ID3 tag key: mood.
QTKIT_EXTERN NSString * const QTMetadataID3MetadataKeyMood;
/// ID3 tag key: original album title.
QTKIT_EXTERN NSString * const QTMetadataID3MetadataKeyOriginalAlbumTitle;
/// ID3 tag key: original filename.
QTKIT_EXTERN NSString * const QTMetadataID3MetadataKeyOriginalFilename;
/// ID3 tag key: original lyricist.
QTKIT_EXTERN NSString * const QTMetadataID3MetadataKeyOriginalLyricist;
/// ID3 tag key: original artist.
QTKIT_EXTERN NSString * const QTMetadataID3MetadataKeyOriginalArtist;
/// ID3 tag key: original release year.
QTKIT_EXTERN NSString * const QTMetadataID3MetadataKeyOriginalReleaseYear;
/// ID3 tag key: file owner.
QTKIT_EXTERN NSString * const QTMetadataID3MetadataKeyFileOwner;
/// ID3 tag key: lead performer.
QTKIT_EXTERN NSString * const QTMetadataID3MetadataKeyLeadPerformer;
/// ID3 tag key: band.
QTKIT_EXTERN NSString * const QTMetadataID3MetadataKeyBand;
/// ID3 tag key: conductor.
QTKIT_EXTERN NSString * const QTMetadataID3MetadataKeyConductor;
/// ID3 tag key: modified by.
QTKIT_EXTERN NSString * const QTMetadataID3MetadataKeyModifiedBy;
/// ID3 tag key: part of a set.
QTKIT_EXTERN NSString * const QTMetadataID3MetadataKeyPartOfASet;
/// ID3 tag key: produced notice.
QTKIT_EXTERN NSString * const QTMetadataID3MetadataKeyProducedNotice;
/// ID3 tag key: publisher.
QTKIT_EXTERN NSString * const QTMetadataID3MetadataKeyPublisher;
/// ID3 tag key: track number.
QTKIT_EXTERN NSString * const QTMetadataID3MetadataKeyTrackNumber;
/// ID3 tag key: recording dates.
QTKIT_EXTERN NSString * const QTMetadataID3MetadataKeyRecordingDates;
/// ID3 tag key: internet radio station name.
QTKIT_EXTERN NSString * const QTMetadataID3MetadataKeyInternetRadioStationName;
/// ID3 tag key: internet radio station owner.
QTKIT_EXTERN NSString * const QTMetadataID3MetadataKeyInternetRadioStationOwner;
/// ID3 tag key: size.
QTKIT_EXTERN NSString * const QTMetadataID3MetadataKeySize;
/// ID3 tag key: album sort order.
QTKIT_EXTERN NSString * const QTMetadataID3MetadataKeyAlbumSortOrder;
/// ID3 tag key: performer sort order.
QTKIT_EXTERN NSString * const QTMetadataID3MetadataKeyPerformerSortOrder;
/// ID3 tag key: title sort order.
QTKIT_EXTERN NSString * const QTMetadataID3MetadataKeyTitleSortOrder;
/// ID3 tag key: international standard recording code.
QTKIT_EXTERN NSString * const QTMetadataID3MetadataKeyInternationalStandardRecordingCode;
/// ID3 tag key: encoded with.
QTKIT_EXTERN NSString * const QTMetadataID3MetadataKeyEncodedWith;
/// ID3 tag key: set subtitle.
QTKIT_EXTERN NSString * const QTMetadataID3MetadataKeySetSubtitle;
/// ID3 tag key: year.
QTKIT_EXTERN NSString * const QTMetadataID3MetadataKeyYear;
/// ID3 tag key: user text.
QTKIT_EXTERN NSString * const QTMetadataID3MetadataKeyUserText;
/// ID3 tag key: unique file identifier.
QTKIT_EXTERN NSString * const QTMetadataID3MetadataKeyUniqueFileIdentifier;
/// ID3 tag key: terms of use.
QTKIT_EXTERN NSString * const QTMetadataID3MetadataKeyTermsOfUse;
/// ID3 tag key: unsynchronized lyric.
QTKIT_EXTERN NSString * const QTMetadataID3MetadataKeyUnsynchronizedLyric;
/// ID3 tag key: commercial information.
QTKIT_EXTERN NSString * const QTMetadataID3MetadataKeyCommercialInformation;
/// ID3 tag key: copyright information.
QTKIT_EXTERN NSString * const QTMetadataID3MetadataKeyCopyrightInformation;
/// ID3 tag key: official audio file webpage.
QTKIT_EXTERN NSString * const QTMetadataID3MetadataKeyOfficialAudioFileWebpage;
/// ID3 tag key: official artist webpage.
QTKIT_EXTERN NSString * const QTMetadataID3MetadataKeyOfficialArtistWebpage;
/// ID3 tag key: official audio source webpage.
QTKIT_EXTERN NSString * const QTMetadataID3MetadataKeyOfficialAudioSourceWebpage;
/// ID3 tag key: official internet radio station homepage.
QTKIT_EXTERN NSString * const QTMetadataID3MetadataKeyOfficialInternetRadioStationHomepage;
/// ID3 tag key: payment.
QTKIT_EXTERN NSString * const QTMetadataID3MetadataKeyPayment;
/// ID3 tag key: official publisher webpage.
QTKIT_EXTERN NSString * const QTMetadataID3MetadataKeyOfficialPublisherWebpage;
/// ID3 tag key: user URL.
QTKIT_EXTERN NSString * const QTMetadataID3MetadataKeyUserURL;

/// One piece of a movie's or a track's metadata.
@interface QTMetadataItem : NSObject <NSCopying, NSMutableCopying, NSCoding>
/// The key, in the terms of the key space.
@property (copy, readonly, nullable) id<NSCopying> key;
/// The key space, as one of the `QTMetadataKeySpace` constants.
@property (copy, readonly, nullable) NSString *keySpace;
/// The language and region the value is for, or nil when it is for all.
@property (copy, readonly, nullable) NSLocale *locale;
/// The time the value belongs to, or an indefinite one.
@property (readonly) QTTime time;
/// The value.
@property (copy, readonly, nullable) id<NSCopying> value;
/// Anything else stored with the value.
@property (copy, readonly, nullable) NSDictionary *extraAttributes;
@end

/// The value as a type, or nil when it cannot be one.
@interface QTMetadataItem (QTMetadataItem_TypeCoercion)
/// The value as text.
@property (readonly, nullable) NSString *stringValue;
/// The value as a number.
@property (readonly, nullable) NSNumber *numberValue;
/// The value as a date.
@property (readonly, nullable) NSDate *dateValue;
/// The value as data.
@property (readonly, nullable) NSData *dataValue;
@end

/// Choosing among items.
@interface QTMetadataItem (QTMetadataItem_ArrayFiltering)
/// The items for a locale. Without one, those that are for none.
+ (NSArray *)metadataItemsFromArray:(NSArray *)array withLocale:(nullable NSLocale *)locale;
/// The items with a key. A key or key space that is not given matches every one.
+ (NSArray *)metadataItemsFromArray:(NSArray *)array withKey:(nullable id)key keySpace:(nullable NSString *)keySpace;
@end

NS_ASSUME_NONNULL_END
