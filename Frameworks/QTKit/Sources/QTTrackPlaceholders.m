// The members of QTTrack.h that are not written yet. Each stops the program when it is called.
#import <AppKit/AppKit.h>
#import <QTKit/QTKit.h>

extern void QTKitPlaceholder(const char *name) __attribute__((noreturn, visibility("hidden")));

@implementation QTTrack

- (QTMovie *)movie { QTKitPlaceholder("-[QTTrack movie]"); }
- (QTMedia *)media { QTKitPlaceholder("-[QTTrack media]"); }
- (BOOL)isEnabled { QTKitPlaceholder("-[QTTrack isEnabled]"); }
- (void)setEnabled:(BOOL)enabled { QTKitPlaceholder("-[QTTrack setEnabled:]"); }
- (float)volume { QTKitPlaceholder("-[QTTrack volume]"); }
- (void)setVolume:(float)volume { QTKitPlaceholder("-[QTTrack setVolume:]"); }
- (NSDictionary *)trackAttributes { QTKitPlaceholder("-[QTTrack trackAttributes]"); }
- (void)setTrackAttributes:(NSDictionary *)attributes { QTKitPlaceholder("-[QTTrack setTrackAttributes:]"); }
- (id)attributeForKey:(NSString *)attributeKey { QTKitPlaceholder("-[QTTrack attributeForKey:]"); }
- (void)setAttribute:(id)value forKey:(NSString *)attributeKey { QTKitPlaceholder("-[QTTrack setAttribute:forKey:]"); }
- (void)insertSegmentOfTrack:(QTTrack *)track timeRange:(QTTimeRange)range atTime:(QTTime)time { QTKitPlaceholder("-[QTTrack insertSegmentOfTrack:timeRange:atTime:]"); }
- (void)insertSegmentOfTrack:(QTTrack *)track fromRange:(QTTimeRange)srcRange scaledToRange:(QTTimeRange)dstRange { QTKitPlaceholder("-[QTTrack insertSegmentOfTrack:fromRange:scaledToRange:]"); }
- (void)insertEmptySegmentAt:(QTTimeRange)range { QTKitPlaceholder("-[QTTrack insertEmptySegmentAt:]"); }
- (void)deleteSegment:(QTTimeRange)segment { QTKitPlaceholder("-[QTTrack deleteSegment:]"); }
- (void)scaleSegment:(QTTimeRange)segment newDuration:(QTTime)newDuration { QTKitPlaceholder("-[QTTrack scaleSegment:newDuration:]"); }
- (void)addImage:(NSImage *)image forDuration:(QTTime)duration withAttributes:(NSDictionary *)attributes { QTKitPlaceholder("-[QTTrack addImage:forDuration:withAttributes:]"); }

@end

@implementation QTTrack (QTTrack_VisualSupport)

- (NSSize)apertureModeDimensionsForMode:(NSString *)mode { QTKitPlaceholder("-[QTTrack apertureModeDimensionsForMode:]"); }
- (void)setApertureModeDimensions:(NSSize)dimensions forMode:(NSString *)mode { QTKitPlaceholder("-[QTTrack setApertureModeDimensions:forMode:]"); }
- (void)generateApertureModeDimensions { QTKitPlaceholder("-[QTTrack generateApertureModeDimensions]"); }
- (void)removeApertureModeDimensions { QTKitPlaceholder("-[QTTrack removeApertureModeDimensions]"); }
- (NSArray *)commonMetadata { QTKitPlaceholder("-[QTTrack commonMetadata]"); }
- (NSArray *)availableMetadataFormats { QTKitPlaceholder("-[QTTrack availableMetadataFormats]"); }
- (NSArray *)metadataForFormat:(NSString *)format { QTKitPlaceholder("-[QTTrack metadataForFormat:]"); }

@end
