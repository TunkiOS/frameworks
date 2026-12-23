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

/// Something that is known about media: a value with its key.
API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0))
@interface AVMetadataItem : NSObject <AVAsynchronousKeyValueLoading, NSCopying, NSMutableCopying> {
@protected
    AVMetadataItemInternal *_priv;
}
/// The key and the space it is from, in one.
@property (readonly, copy, nonatomic, nullable) AVMetadataIdentifier identifier API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0), watchos(1.0), visionos(1.0));
/// Its language as a BCP 47 tag. Nil if none was set.
@property (readonly, copy, nonatomic, nullable) NSString *extendedLanguageTag API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0), watchos(1.0), visionos(1.0));
/// Its language, as a locale.
@property (readonly, copy, nonatomic, nullable) NSLocale *locale;
/// When it holds, or invalid.
@property (readonly, nonatomic) CMTime time;
/// How long it holds, or invalid.
@property (readonly, nonatomic) CMTime duration API_AVAILABLE(ios(4.2), macos(10.7), tvos(9.0), watchos(1.0), visionos(1.0));
/// The type of the value.
@property (readonly, copy, nonatomic, nullable) NSString *dataType API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0), watchos(1.0), visionos(1.0));
/// The value.
@property (readonly, copy, nonatomic, nullable) id<NSObject,NSCopying> value API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), watchos(1.0), visionos(1.0));
/// What else belongs to it.
@property (readonly, copy, nonatomic, nullable) NSDictionary<AVMetadataExtraAttributeKey,id> *extraAttributes API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), watchos(1.0), visionos(1.0));
@end

/// When it holds, as a date.
@interface AVMetadataItem(AVMetadataItemDateRepresentation)
/// When it begins to hold, or nil.
@property (readonly, copy, nonatomic, nullable) NSDate *startDate API_AVAILABLE(ios(9.0), macos(10.11), tvos(9.0), watchos(2.0), visionos(1.0));
@end

/// The value as a type of its own.
@interface AVMetadataItem(AVMetadataItemTypeCoercion)
/// The value as text, or nil.
@property (readonly, nonatomic, nullable) NSString *stringValue API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), watchos(1.0), visionos(1.0));
/// The value as a number, or nil.
@property (readonly, nonatomic, nullable) NSNumber *numberValue API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), watchos(1.0), visionos(1.0));
/// The value as a date, or nil.
@property (readonly, nonatomic, nullable) NSDate *dateValue API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), watchos(1.0), visionos(1.0));
/// The value as bytes, or nil.
@property (readonly, nonatomic, nullable) NSData *dataValue API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), watchos(1.0), visionos(1.0));
@end

/// Loading a value.
@interface AVMetadataItem(AVAsynchronousKeyValueLoading)
/// Whether a property is loaded, and why not if that failed.
- (AVKeyValueStatus)statusOfValueForKey:(nonnull NSString *)key error:(NSError * _Nullable * _Nullable)outError API_AVAILABLE(macos(10.7), ios(4.2), tvos(9.0), watchos(1.0), visionos(1.0));
/// Loads some properties, and calls back once for all.
- (void)loadValuesAsynchronouslyForKeys:(nonnull NSArray<NSString *> *)keys completionHandler:(nullable void (^)(void))handler API_AVAILABLE(macos(10.7), ios(4.2), tvos(9.0), watchos(1.0), visionos(1.0));
@end

/// Finding items.
@interface AVMetadataItem(AVMetadataItemArrayFiltering)
/// Those in some languages, the best first.
+ (nonnull NSArray<AVMetadataItem *> *)metadataItemsFromArray:(nonnull NSArray<AVMetadataItem *> *)metadataItems filteredAndSortedAccordingToPreferredLanguages:(nonnull NSArray<NSString *> *)preferredLanguages API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Those with an identifier. A common one also finds those that mean the same.
+ (nonnull NSArray<AVMetadataItem *> *)metadataItemsFromArray:(nonnull NSArray<AVMetadataItem *> *)metadataItems filteredByIdentifier:(nonnull AVMetadataIdentifier)identifier API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Those that a filter lets through.
+ (nonnull NSArray<AVMetadataItem *> *)metadataItemsFromArray:(nonnull NSArray<AVMetadataItem *> *)metadataItems filteredByMetadataItemFilter:(nonnull AVMetadataItemFilter *)metadataItemFilter API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), watchos(1.0), visionos(1.0));
@end

/// Keys and their spaces.
@interface AVMetadataItem(AVMetadataItemKeyAndKeyspace)
/// The identifier of a key in a space, or nil.
+ (nullable AVMetadataIdentifier)identifierForKey:(nonnull id)key keySpace:(nonnull AVMetadataKeySpace)keySpace API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The space of an identifier, or nil.
+ (nullable AVMetadataKeySpace)keySpaceForIdentifier:(nonnull AVMetadataIdentifier)identifier API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The key of an identifier, or nil.
+ (nullable id)keyForIdentifier:(nonnull AVMetadataIdentifier)identifier API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Its key.
@property (readonly, copy, nonatomic, nullable) id<NSObject,NSCopying> key;
/// The common key that means the same, or nil.
@property (readonly, copy, nonatomic, nullable) AVMetadataKey commonKey;
/// The space its key is from.
@property (readonly, copy, nonatomic, nullable) AVMetadataKeySpace keySpace;
@end

@class AVMutableMetadataItemInternal;

/// One that can be changed.
API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0))
@interface AVMutableMetadataItem : AVMetadataItem {
@protected
    AVMutableMetadataItemInternal *_mutablePriv;
}
/// The key and the space it is from, in one.
@property (readwrite, copy, nonatomic, nullable) AVMetadataIdentifier identifier API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0), watchos(1.0), visionos(1.0));
/// Its language as a BCP 47 tag. Nil if none was set.
@property (readwrite, copy, nonatomic, nullable) NSString *extendedLanguageTag API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0), watchos(1.0), visionos(1.0));
/// Its language, as a locale.
@property (readwrite, copy, nonatomic, nullable) NSLocale *locale;
/// When it holds, or invalid.
@property (readwrite, nonatomic) CMTime time;
/// How long it holds, or invalid.
@property (readwrite, nonatomic) CMTime duration API_AVAILABLE(ios(4.2), macos(10.7), tvos(9.0), watchos(1.0), visionos(1.0));
/// The type of the value.
@property (readwrite, copy, nonatomic, nullable) NSString *dataType API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0), watchos(1.0), visionos(1.0));
/// The value.
@property (readwrite, copy, nonatomic, nullable) id<NSObject,NSCopying> value;
/// What else belongs to it.
@property (readwrite, copy, nonatomic, nullable) NSDictionary<AVMetadataExtraAttributeKey,id> *extraAttributes;
/// One without a value.
+ (nonnull AVMutableMetadataItem *)metadataItem;
@end

/// When it holds, as a date.
@interface AVMutableMetadataItem(AVMutableMetadataItemDateRepresentation)
/// When it begins to hold, or nil.
@property (readwrite, copy, nonatomic, nullable) NSDate *startDate API_AVAILABLE(ios(9.0), macos(10.11), tvos(9.0), watchos(2.0), visionos(1.0));
@end

/// Its key.
@interface AVMutableMetadataItem(AVMutableMetadataItemKeyAndKeyspace)
/// The space its key is from.
@property (readwrite, copy, nonatomic, nullable) AVMetadataKeySpace keySpace;
/// Its key.
@property (readwrite, copy, nonatomic, nullable) id<NSObject,NSCopying> key;
@end

@class AVMetadataItemValueRequest;

/// Values that are found when they are needed.
@interface AVMetadataItem(AVMetadataItemLazyValueLoading)
/// A copy of an item whose value a block finds when somebody asks for it.
+ (nonnull AVMetadataItem *)metadataItemWithPropertiesOfMetadataItem:(nonnull AVMetadataItem *)metadataItem valueLoadingHandler:(nonnull void (^)(AVMetadataItemValueRequest * _Nonnull))handler API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(2.0), visionos(1.0));
@end

@class AVMetadataItemValueRequestInternal;

/// Asks for the value of an item.
API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(2.0), visionos(1.0))
@interface AVMetadataItemValueRequest : NSObject {
@private
    AVMetadataItemValueRequestInternal *_valueRequest;
}
/// The item.
@property (readonly, weak) AVMetadataItem * _Nullable metadataItem;
/// Gives the value.
- (void)respondWithValue:(nonnull id<NSObject,NSCopying>)value;
/// Says that there is none.
- (void)respondWithError:(nonnull NSError *)error;
@end

@class AVMetadataItemFilterInternal;

/// Lets some items through.
API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), watchos(1.0), visionos(1.0))
@interface AVMetadataItemFilter : NSObject {
@private
    AVMetadataItemFilterInternal *_itemFilterInternal;
}
/// Leaves out what could tell who made something, and where.
+ (nonnull AVMetadataItemFilter *)metadataItemFilterForSharing;
@end

/// Older ways of finding items.
@interface AVMetadataItem(AVMetadataItemArrayFilteringDeprecable)
/// Those in a language.
+ (nonnull NSArray<AVMetadataItem *> *)metadataItemsFromArray:(nonnull NSArray<AVMetadataItem *> *)metadataItems withLocale:(nonnull NSLocale *)locale;
/// Those with a key of a space. Nil is any.
+ (nonnull NSArray<AVMetadataItem *> *)metadataItemsFromArray:(nonnull NSArray<AVMetadataItem *> *)metadataItems withKey:(nullable id)key keySpace:(nullable AVMetadataKeySpace)keySpace;
@end

/// What is known at once.
@interface AVMutableMetadataItem(SynchronousMetadataItemInterface)
@end

#ifdef __cplusplus
}
#endif
