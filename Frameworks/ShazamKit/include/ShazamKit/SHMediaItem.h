#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <ShazamKit/SHDefines.h>
#import <ShazamKit/SHRange.h>

typedef NSString *SHMediaItemProperty API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0)) __attribute__((swift_wrapper(struct)));

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0)) __attribute__((visibility("default"))) extern const SHMediaItemProperty _Nonnull SHMediaItemShazamID;
API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0)) __attribute__((visibility("default"))) extern const SHMediaItemProperty _Nonnull SHMediaItemTitle;
API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0)) __attribute__((visibility("default"))) extern const SHMediaItemProperty _Nonnull SHMediaItemSubtitle;
API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0)) __attribute__((visibility("default"))) extern const SHMediaItemProperty _Nonnull SHMediaItemArtist;
API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0)) __attribute__((visibility("default"))) extern const SHMediaItemProperty _Nonnull SHMediaItemWebURL;
API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0)) __attribute__((visibility("default"))) extern const SHMediaItemProperty _Nonnull SHMediaItemAppleMusicID;
API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0)) __attribute__((visibility("default"))) extern const SHMediaItemProperty _Nonnull SHMediaItemAppleMusicURL;
API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0)) __attribute__((visibility("default"))) extern const SHMediaItemProperty _Nonnull SHMediaItemArtworkURL;
API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0)) __attribute__((visibility("default"))) extern const SHMediaItemProperty _Nonnull SHMediaItemVideoURL;
API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0)) __attribute__((visibility("default"))) extern const SHMediaItemProperty _Nonnull SHMediaItemExplicitContent;
API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0)) __attribute__((visibility("default"))) extern const SHMediaItemProperty _Nonnull SHMediaItemGenres;
API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0)) __attribute__((visibility("default"))) extern const SHMediaItemProperty _Nonnull SHMediaItemISRC;
__attribute__((visibility("default"))) extern const SHMediaItemProperty SHMediaItemTimeRanges API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0), watchos(9.0)) __attribute__((swift_private));
__attribute__((visibility("default"))) extern const SHMediaItemProperty SHMediaItemFrequencySkewRanges API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0), watchos(9.0)) __attribute__((swift_private));
__attribute__((visibility("default"))) extern const SHMediaItemProperty _Nonnull SHMediaItemCreationDate API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0));

__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0))
@interface SHMediaItem : NSObject <NSSecureCoding, NSCopying>
@property (readonly, copy, atomic, nullable) NSString *shazamID;
@property (readonly, copy, atomic, nullable) NSString *title;
@property (readonly, copy, atomic, nullable) NSString *subtitle;
@property (readonly, copy, atomic, nullable) NSString *artist;
@property (readonly, atomic, strong) NSArray<NSString *> * _Nonnull genres;
@property (readonly, copy, atomic, nullable) NSString *appleMusicID;
@property (readonly, atomic, strong, nullable) NSURL *appleMusicURL;
@property (readonly, atomic, strong, nullable) NSURL *webURL;
@property (readonly, atomic, strong, nullable) NSURL *artworkURL;
@property (readonly, atomic, strong, nullable) NSURL *videoURL;
@property (readonly, assign, atomic) BOOL explicitContent;
@property (readonly, copy, atomic, nullable) NSString *isrc;
@property (readonly, atomic, strong, nonnull) NSArray<SHRange *> *timeRanges __attribute__((swift_private)) API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0), watchos(9.0));
@property (readonly, atomic, strong, nonnull) NSArray<SHRange *> *frequencySkewRanges __attribute__((swift_private)) API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0), watchos(9.0));
@property (readonly, atomic, strong, nullable) NSDate *creationDate API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0));
+ (nonnull instancetype)mediaItemWithProperties:(nonnull NSDictionary<SHMediaItemProperty,id> *)properties __attribute__((swift_private));
+ (void)fetchMediaItemWithShazamID:(nonnull NSString *)shazamID completionHandler:(nonnull void (^)(SHMediaItem * _Nullable __strong, NSError * _Nullable))completionHandler __attribute__((swift_name("fetch(shazamID:completionHandler:)")));
- (nonnull id)valueForProperty:(nonnull SHMediaItemProperty)property NS_SWIFT_UNAVAILABLE("Not available in Swift.");
- (nonnull id)objectForKeyedSubscript:(nonnull SHMediaItemProperty)key;
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
