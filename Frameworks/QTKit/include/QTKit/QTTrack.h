#import <AppKit/AppKit.h>
#import <QTKit/QTKitDefines.h>
#import <QTKit/QTTimeRange.h>

@class QTMedia, QTMovie;

NS_ASSUME_NONNULL_BEGIN

/// Where the track is in its movie, a rectangle in a value.
QTKIT_EXTERN NSString * const QTTrackBoundsAttribute;
/// When the track was made, a date.
QTKIT_EXTERN NSString * const QTTrackCreationTimeAttribute;
/// The size of the track before it is placed, a size in a value.
QTKIT_EXTERN NSString * const QTTrackDimensionsAttribute;
/// What to call the track, a string.
QTKIT_EXTERN NSString * const QTTrackDisplayNameAttribute;
/// Whether the track is seen and heard, a Boolean number.
QTKIT_EXTERN NSString * const QTTrackEnabledAttribute;
/// The track's format in words, a string.
QTKIT_EXTERN NSString * const QTTrackFormatSummaryAttribute;
/// Whether the track has the names of chapters, a Boolean number.
QTKIT_EXTERN NSString * const QTTrackIsChapterTrackAttribute;
/// Whether the track has a size for each aperture mode, a Boolean number.
QTKIT_EXTERN NSString * const QTTrackHasApertureModeDimensionsAttribute;
/// The number the track is known by in its movie, a number.
QTKIT_EXTERN NSString * const QTTrackIDAttribute;
/// What the track is in front of: a number, lower in front.
QTKIT_EXTERN NSString * const QTTrackLayerAttribute;
/// The type of the track's media, one of the `QTMediaType` constants.
QTKIT_EXTERN NSString * const QTTrackMediaTypeAttribute;
/// When the track was last changed, a date.
QTKIT_EXTERN NSString * const QTTrackModificationTimeAttribute;
/// When in its movie the track has something, a time range in a value.
QTKIT_EXTERN NSString * const QTTrackRangeAttribute;
/// How many units of the track's time make a second, a number.
QTKIT_EXTERN NSString * const QTTrackTimeScaleAttribute;
/// Whether the track is used when the movie plays, a Boolean number.
QTKIT_EXTERN NSString * const QTTrackUsageInMovieAttribute;
/// Whether the track is used in the poster, a Boolean number.
QTKIT_EXTERN NSString * const QTTrackUsageInPosterAttribute;
/// Whether the track is used in the preview, a Boolean number.
QTKIT_EXTERN NSString * const QTTrackUsageInPreviewAttribute;
/// How loud the track is, a number from 0 to 1.
QTKIT_EXTERN NSString * const QTTrackVolumeAttribute;

/// A track of a movie: media laid out in the movie's time.
@interface QTTrack : NSObject
/// The movie the track is in.
- (nullable QTMovie *)movie;
/// What the track is made of.
- (nullable QTMedia *)media;
/// Whether the track is seen and heard.
- (BOOL)isEnabled;
/// Shows and plays the track, or not.
- (void)setEnabled:(BOOL)enabled;
/// How loud it is, from 0 to 1.
- (float)volume;
/// Sets how loud it is, from 0 to 1.
- (void)setVolume:(float)volume;
/// Every attribute the track has a value for.
- (NSDictionary *)trackAttributes;
/// Sets several attributes.
- (void)setTrackAttributes:(nullable NSDictionary *)attributes;
/// The value of an attribute, or nil without one.
- (nullable id)attributeForKey:(NSString *)attributeKey;
/// Sets an attribute. One that can't be set is left as it is.
- (void)setAttribute:(nullable id)value forKey:(NSString *)attributeKey;
/// Puts a part of a track at a time in this one, and moves what is there later.
- (void)insertSegmentOfTrack:(QTTrack *)track timeRange:(QTTimeRange)range atTime:(QTTime)time;
/// Puts a part of a track in this one, faster or slower to fill a range.
- (void)insertSegmentOfTrack:(QTTrack *)track fromRange:(QTTimeRange)srcRange scaledToRange:(QTTimeRange)dstRange;
/// Puts time with nothing in it at a time.
- (void)insertEmptySegmentAt:(QTTimeRange)range;
/// Takes a range out, and moves what is after it earlier.
- (void)deleteSegment:(QTTimeRange)segment;
/// Makes a range last another time, faster or slower.
- (void)scaleSegment:(QTTimeRange)segment newDuration:(QTTime)newDuration;
/// Shows an image at the end for a time, with the codec and quality the attributes give.
- (void)addImage:(NSImage *)image forDuration:(QTTime)duration withAttributes:(nullable NSDictionary *)attributes;
@end

@interface QTTrack (QTTrack_VisualSupport)
/// The track's size in an aperture mode.
- (NSSize)apertureModeDimensionsForMode:(NSString *)mode;
/// Sets the track's size in an aperture mode.
- (void)setApertureModeDimensions:(NSSize)dimensions forMode:(NSString *)mode;
/// Works out the size for each aperture mode from the shape of the pixels.
- (void)generateApertureModeDimensions;
/// Takes the sizes for the aperture modes away.
- (void)removeApertureModeDimensions;
/// The metadata every format has a name for, under those names.
- (NSArray *)commonMetadata;
/// The formats there is metadata in.
- (NSArray *)availableMetadataFormats;
/// The metadata in a format, as `QTMetadataItem` objects.
- (NSArray *)metadataForFormat:(NSString *)format;
@end

NS_ASSUME_NONNULL_END
