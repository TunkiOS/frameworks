#import "Internal.h"

#pragma mark Times as objects

@implementation NSValue (NSValueAVFoundationExtensions)
#define TIME_VALUE(Type, name, factory, getter, wrong) \
+ (NSValue *)factory:(Type)name { return [NSValue valueWithBytes:&name objCType:@encode(Type)]; } \
- (Type)getter { \
    Type found = wrong; \
    if (strcmp(self.objCType, @encode(Type)) == 0) [self getValue:&found size:sizeof(found)]; \
    return found; \
}
TIME_VALUE(CMTime, time, valueWithCMTime, CMTimeValue, kCMTimeInvalid)
TIME_VALUE(CMTimeRange, timeRange, valueWithCMTimeRange, CMTimeRangeValue, kCMTimeRangeInvalid)
TIME_VALUE(CMTimeMapping, timeMapping, valueWithCMTimeMapping, CMTimeMappingValue, kCMTimeMappingInvalid)
TIME_VALUE(CMVideoDimensions, dimensions, valueWithCMVideoDimensions, CMVideoDimensionsValue, ((CMVideoDimensions){0, 0}))
@end

#pragma mark Times in archives

/// Property lists of times, which Core Media reads and writes too.
static NSDictionary *TimeList(CMTime time) { return CFBridgingRelease(CMTimeCopyAsDictionary(time, NULL)); }
static NSDictionary *RangeList(CMTimeRange range) { return CFBridgingRelease(CMTimeRangeCopyAsDictionary(range, NULL)); }
static NSSet *ListClasses(void) { return [NSSet setWithObjects:NSDictionary.class, NSString.class, NSNumber.class, NSArray.class, nil]; }
static NSDictionary *Dictionary(id object) { return [object isKindOfClass:NSDictionary.class] ? object : nil; }

@implementation NSCoder (AVTimeCoding)
- (void)encodeCMTime:(CMTime)time forKey:(NSString *)key { [self encodeObject:TimeList(time) forKey:key]; }
- (CMTime)decodeCMTimeForKey:(NSString *)key {
    NSDictionary *list = Dictionary([self decodeObjectOfClasses:ListClasses() forKey:key]);
    return list ? CMTimeMakeFromDictionary((__bridge CFDictionaryRef)list) : kCMTimeInvalid;
}
- (void)encodeCMTimeRange:(CMTimeRange)timeRange forKey:(NSString *)key { [self encodeObject:RangeList(timeRange) forKey:key]; }
- (CMTimeRange)decodeCMTimeRangeForKey:(NSString *)key {
    NSDictionary *list = Dictionary([self decodeObjectOfClasses:ListClasses() forKey:key]);
    return list ? CMTimeRangeMakeFromDictionary((__bridge CFDictionaryRef)list) : kCMTimeRangeInvalid;
}
- (void)encodeCMTimeMapping:(CMTimeMapping)timeMapping forKey:(NSString *)key {
    [self encodeObject:@[RangeList(timeMapping.source), RangeList(timeMapping.target)] forKey:key];
}
- (CMTimeMapping)decodeCMTimeMappingForKey:(NSString *)key {
    NSArray *lists = [self decodeObjectOfClasses:ListClasses() forKey:key];
    if (![lists isKindOfClass:NSArray.class] || lists.count != 2 || !Dictionary(lists[0]) || !Dictionary(lists[1])) return kCMTimeMappingInvalid;
    return (CMTimeMapping){CMTimeRangeMakeFromDictionary((__bridge CFDictionaryRef)lists[0]), CMTimeRangeMakeFromDictionary((__bridge CFDictionaryRef)lists[1])};
}
@end

#pragma mark Geometry

CGRect AVMakeRectWithAspectRatioInsideRect(CGSize aspectRatio, CGRect boundingRect) {
    CGRect bounds = boundingRect;
    CGFloat scale = MIN(bounds.size.width / aspectRatio.width, bounds.size.height / aspectRatio.height);
    CGSize size = CGSizeMake(aspectRatio.width * scale, aspectRatio.height * scale);
    return CGRectMake(bounds.origin.x + (bounds.size.width - size.width) / 2, bounds.origin.y + (bounds.size.height - size.height) / 2, size.width, size.height);
}
