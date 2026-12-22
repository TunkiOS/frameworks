#import <AppKit/AppKit.h>
#import <QTKit/QTKitDefines.h>
#import <QTKit/QTTimeRange.h>

@class QTMedia, QTMovie;

NS_ASSUME_NONNULL_BEGIN

QTKIT_EXTERN NSString * const QTTrackBoundsAttribute;
QTKIT_EXTERN NSString * const QTTrackCreationTimeAttribute;
QTKIT_EXTERN NSString * const QTTrackDimensionsAttribute;
QTKIT_EXTERN NSString * const QTTrackDisplayNameAttribute;
QTKIT_EXTERN NSString * const QTTrackEnabledAttribute;
QTKIT_EXTERN NSString * const QTTrackFormatSummaryAttribute;
QTKIT_EXTERN NSString * const QTTrackIsChapterTrackAttribute;
QTKIT_EXTERN NSString * const QTTrackHasApertureModeDimensionsAttribute;
QTKIT_EXTERN NSString * const QTTrackIDAttribute;
QTKIT_EXTERN NSString * const QTTrackLayerAttribute;
QTKIT_EXTERN NSString * const QTTrackMediaTypeAttribute;
QTKIT_EXTERN NSString * const QTTrackModificationTimeAttribute;
QTKIT_EXTERN NSString * const QTTrackRangeAttribute;
QTKIT_EXTERN NSString * const QTTrackTimeScaleAttribute;
QTKIT_EXTERN NSString * const QTTrackUsageInMovieAttribute;
QTKIT_EXTERN NSString * const QTTrackUsageInPosterAttribute;
QTKIT_EXTERN NSString * const QTTrackUsageInPreviewAttribute;
QTKIT_EXTERN NSString * const QTTrackVolumeAttribute;

@interface QTTrack : NSObject
- (nullable QTMovie *)movie;
- (nullable QTMedia *)media;
- (BOOL)isEnabled;
- (void)setEnabled:(BOOL)enabled;
- (float)volume;
- (void)setVolume:(float)volume;
- (NSDictionary *)trackAttributes;
- (void)setTrackAttributes:(nullable NSDictionary *)attributes;
- (nullable id)attributeForKey:(NSString *)attributeKey;
- (void)setAttribute:(nullable id)value forKey:(NSString *)attributeKey;
- (void)insertSegmentOfTrack:(QTTrack *)track timeRange:(QTTimeRange)range atTime:(QTTime)time;
- (void)insertSegmentOfTrack:(QTTrack *)track fromRange:(QTTimeRange)srcRange scaledToRange:(QTTimeRange)dstRange;
- (void)insertEmptySegmentAt:(QTTimeRange)range;
- (void)deleteSegment:(QTTimeRange)segment;
- (void)scaleSegment:(QTTimeRange)segment newDuration:(QTTime)newDuration;
- (void)addImage:(NSImage *)image forDuration:(QTTime)duration withAttributes:(nullable NSDictionary *)attributes;
@end

@interface QTTrack (QTTrack_VisualSupport)
- (NSSize)apertureModeDimensionsForMode:(NSString *)mode;
- (void)setApertureModeDimensions:(NSSize)dimensions forMode:(NSString *)mode;
- (void)generateApertureModeDimensions;
- (void)removeApertureModeDimensions;
- (NSArray *)commonMetadata;
- (NSArray *)availableMetadataFormats;
- (NSArray *)metadataForFormat:(NSString *)format;
@end

NS_ASSUME_NONNULL_END
