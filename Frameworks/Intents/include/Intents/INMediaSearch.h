#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/INMediaItemType.h>
#import <Intents/INMediaReference.h>
#import <Intents/INMediaSortOrder.h>

@class INDateComponentsRange;

#ifdef __cplusplus
extern "C" {
#endif

/// What to look for to play.
API_AVAILABLE(ios(13.0), watchos(6.0), tvos(14.0)) API_UNAVAILABLE(macos)
@interface INMediaSearch : NSObject <NSCopying, NSSecureCoding>
/// Makes one with nothing in it.
- (nonnull instancetype)init __attribute__((unavailable));
/// Makes one from the given parts.
- (nonnull instancetype)initWithMediaType:(INMediaItemType)mediaType sortOrder:(INMediaSortOrder)sortOrder mediaName:(nullable NSString *)mediaName artistName:(nullable NSString *)artistName albumName:(nullable NSString *)albumName genreNames:(nullable NSArray<NSString *> *)genreNames moodNames:(nullable NSArray<NSString *> *)moodNames releaseDate:(nullable INDateComponentsRange *)releaseDate reference:(INMediaReference)reference mediaIdentifier:(nullable NSString *)mediaIdentifier __attribute__((objc_designated_initializer)) __attribute__((swift_private));
/// The media type.
@property (readonly, assign, atomic) INMediaItemType mediaType;
/// The sort order.
@property (readonly, assign, atomic) INMediaSortOrder sortOrder;
/// The media name.
@property (readonly, copy, atomic, nullable) NSString *mediaName;
/// The artist name.
@property (readonly, copy, atomic, nullable) NSString *artistName;
/// The album name.
@property (readonly, copy, atomic, nullable) NSString *albumName;
/// The genre names.
@property (readonly, copy, atomic, nullable) NSArray<NSString *> *genreNames;
/// The mood names.
@property (readonly, copy, atomic, nullable) NSArray<NSString *> *moodNames;
/// The release date.
@property (readonly, copy, atomic, nullable) INDateComponentsRange *releaseDate;
/// The reference.
@property (readonly, assign, atomic) INMediaReference reference;
/// The media identifier.
@property (readonly, copy, atomic, nullable) NSString *mediaIdentifier;
@end

#ifdef __cplusplus
}
#endif
