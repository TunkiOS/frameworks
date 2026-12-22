#pragma once
#include <os/availability.h>
#import <AVFoundation/AVBase.h>
#import <Foundation/Foundation.h>
#import <CoreMedia/CMTime.h>
#import <AVFoundation/AVMetadataFormat.h>
#import <AVFoundation/AVMetadataIdentifiers.h>
#import <AVFoundation/AVAsynchronousKeyValueLoading.h>
#import <CoreGraphics/CoreGraphics.h>

@class AVMetadataItemFilter;
@class AVMutableMetadataItem;
@class AVMetadataItemInternal;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0))
@interface AVMetadataItem : NSObject <AVAsynchronousKeyValueLoading, NSCopying, NSMutableCopying> {
@protected
    AVMetadataItemInternal *_priv;
}
@property (readonly, copy, nonatomic, nullable) AVMetadataIdentifier identifier API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0), watchos(1.0), visionos(1.0));
@property (readonly, copy, nonatomic, nullable) NSString *extendedLanguageTag API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0), watchos(1.0), visionos(1.0));
@property (readonly, copy, nonatomic, nullable) NSLocale *locale;
@property (readonly, nonatomic) CMTime time;
@property (readonly, nonatomic) CMTime duration API_AVAILABLE(ios(4.2), macos(10.7), tvos(9.0), watchos(1.0), visionos(1.0));
@property (readonly, copy, nonatomic, nullable) NSString *dataType API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0), watchos(1.0), visionos(1.0));
@property (readonly, copy, nonatomic, nullable) id<NSObject,NSCopying> value API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), watchos(1.0), visionos(1.0));
@property (readonly, copy, nonatomic, nullable) NSDictionary<AVMetadataExtraAttributeKey,id> *extraAttributes API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), watchos(1.0), visionos(1.0));
@end

@interface AVMetadataItem(AVMetadataItemDateRepresentation)
@property (readonly, copy, nonatomic, nullable) NSDate *startDate API_AVAILABLE(ios(9.0), macos(10.11), tvos(9.0), watchos(2.0), visionos(1.0));
@end

@interface AVMetadataItem(AVMetadataItemTypeCoercion)
@property (readonly, nonatomic, nullable) NSString *stringValue API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), watchos(1.0), visionos(1.0));
@property (readonly, nonatomic, nullable) NSNumber *numberValue API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), watchos(1.0), visionos(1.0));
@property (readonly, nonatomic, nullable) NSDate *dateValue API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), watchos(1.0), visionos(1.0));
@property (readonly, nonatomic, nullable) NSData *dataValue API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), watchos(1.0), visionos(1.0));
@end

@interface AVMetadataItem(AVAsynchronousKeyValueLoading)
- (AVKeyValueStatus)statusOfValueForKey:(nonnull NSString *)key error:(NSError * _Nullable * _Nullable)outError API_AVAILABLE(macos(10.7), ios(4.2), tvos(9.0), watchos(1.0), visionos(1.0));
- (void)loadValuesAsynchronouslyForKeys:(nonnull NSArray<NSString *> *)keys completionHandler:(nullable void (^)(void))handler API_AVAILABLE(macos(10.7), ios(4.2), tvos(9.0), watchos(1.0), visionos(1.0));
@end

@interface AVMetadataItem(AVMetadataItemArrayFiltering)
+ (nonnull NSArray<AVMetadataItem *> *)metadataItemsFromArray:(nonnull NSArray<AVMetadataItem *> *)metadataItems filteredAndSortedAccordingToPreferredLanguages:(nonnull NSArray<NSString *> *)preferredLanguages API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(1.0), visionos(1.0));
+ (nonnull NSArray<AVMetadataItem *> *)metadataItemsFromArray:(nonnull NSArray<AVMetadataItem *> *)metadataItems filteredByIdentifier:(nonnull AVMetadataIdentifier)identifier API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
+ (nonnull NSArray<AVMetadataItem *> *)metadataItemsFromArray:(nonnull NSArray<AVMetadataItem *> *)metadataItems filteredByMetadataItemFilter:(nonnull AVMetadataItemFilter *)metadataItemFilter API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), watchos(1.0), visionos(1.0));
@end

@interface AVMetadataItem(AVMetadataItemKeyAndKeyspace)
+ (nullable AVMetadataIdentifier)identifierForKey:(nonnull id)key keySpace:(nonnull AVMetadataKeySpace)keySpace API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
+ (nullable AVMetadataKeySpace)keySpaceForIdentifier:(nonnull AVMetadataIdentifier)identifier API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
+ (nullable id)keyForIdentifier:(nonnull AVMetadataIdentifier)identifier API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
@property (readonly, copy, nonatomic, nullable) id<NSObject,NSCopying> key;
@property (readonly, copy, nonatomic, nullable) AVMetadataKey commonKey;
@property (readonly, copy, nonatomic, nullable) AVMetadataKeySpace keySpace;
@end

@class AVMutableMetadataItemInternal;

API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0))
@interface AVMutableMetadataItem : AVMetadataItem {
@protected
    AVMutableMetadataItemInternal *_mutablePriv;
}
@property (readwrite, copy, nonatomic, nullable) AVMetadataIdentifier identifier API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0), watchos(1.0), visionos(1.0));
@property (readwrite, copy, nonatomic, nullable) NSString *extendedLanguageTag API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0), watchos(1.0), visionos(1.0));
@property (readwrite, copy, nonatomic, nullable) NSLocale *locale;
@property (readwrite, nonatomic) CMTime time;
@property (readwrite, nonatomic) CMTime duration API_AVAILABLE(ios(4.2), macos(10.7), tvos(9.0), watchos(1.0), visionos(1.0));
@property (readwrite, copy, nonatomic, nullable) NSString *dataType API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0), watchos(1.0), visionos(1.0));
@property (readwrite, copy, nonatomic, nullable) id<NSObject,NSCopying> value;
@property (readwrite, copy, nonatomic, nullable) NSDictionary<AVMetadataExtraAttributeKey,id> *extraAttributes;
+ (nonnull AVMutableMetadataItem *)metadataItem;
@end

@interface AVMutableMetadataItem(AVMutableMetadataItemDateRepresentation)
@property (readwrite, copy, nonatomic, nullable) NSDate *startDate API_AVAILABLE(ios(9.0), macos(10.11), tvos(9.0), watchos(2.0), visionos(1.0));
@end

@interface AVMutableMetadataItem(AVMutableMetadataItemKeyAndKeyspace)
@property (readwrite, copy, nonatomic, nullable) AVMetadataKeySpace keySpace;
@property (readwrite, copy, nonatomic, nullable) id<NSObject,NSCopying> key;
@end

@class AVMetadataItemValueRequest;

@interface AVMetadataItem(AVMetadataItemLazyValueLoading)
+ (nonnull AVMetadataItem *)metadataItemWithPropertiesOfMetadataItem:(nonnull AVMetadataItem *)metadataItem valueLoadingHandler:(nonnull void (^)(AVMetadataItemValueRequest * _Nonnull))handler API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(2.0), visionos(1.0));
@end

@class AVMetadataItemValueRequestInternal;

API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(2.0), visionos(1.0))
@interface AVMetadataItemValueRequest : NSObject {
@private
    AVMetadataItemValueRequestInternal *_valueRequest;
}
@property (readonly, weak) AVMetadataItem * _Nullable metadataItem;
- (void)respondWithValue:(nonnull id<NSObject,NSCopying>)value;
- (void)respondWithError:(nonnull NSError *)error;
@end

@class AVMetadataItemFilterInternal;

API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), watchos(1.0), visionos(1.0))
@interface AVMetadataItemFilter : NSObject {
@private
    AVMetadataItemFilterInternal *_itemFilterInternal;
}
+ (nonnull AVMetadataItemFilter *)metadataItemFilterForSharing;
@end

@interface AVMetadataItem(AVMetadataItemArrayFilteringDeprecable)
+ (nonnull NSArray<AVMetadataItem *> *)metadataItemsFromArray:(nonnull NSArray<AVMetadataItem *> *)metadataItems withLocale:(nonnull NSLocale *)locale;
+ (nonnull NSArray<AVMetadataItem *> *)metadataItemsFromArray:(nonnull NSArray<AVMetadataItem *> *)metadataItems withKey:(nullable id)key keySpace:(nullable AVMetadataKeySpace)keySpace;
@end

@interface AVMutableMetadataItem(SynchronousMetadataItemInterface)
@end

#ifdef __cplusplus
}
#endif
