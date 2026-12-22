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

API_AVAILABLE(ios(13.0), watchos(6.0), tvos(14.0)) API_UNAVAILABLE(macos)
@interface INMediaSearch : NSObject <NSCopying, NSSecureCoding>
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithMediaType:(INMediaItemType)mediaType sortOrder:(INMediaSortOrder)sortOrder mediaName:(nullable NSString *)mediaName artistName:(nullable NSString *)artistName albumName:(nullable NSString *)albumName genreNames:(nullable NSArray<NSString *> *)genreNames moodNames:(nullable NSArray<NSString *> *)moodNames releaseDate:(nullable INDateComponentsRange *)releaseDate reference:(INMediaReference)reference mediaIdentifier:(nullable NSString *)mediaIdentifier __attribute__((objc_designated_initializer)) __attribute__((swift_private));
@property (readonly, assign, atomic) INMediaItemType mediaType;
@property (readonly, assign, atomic) INMediaSortOrder sortOrder;
@property (readonly, copy, atomic, nullable) NSString *mediaName;
@property (readonly, copy, atomic, nullable) NSString *artistName;
@property (readonly, copy, atomic, nullable) NSString *albumName;
@property (readonly, copy, atomic, nullable) NSArray<NSString *> *genreNames;
@property (readonly, copy, atomic, nullable) NSArray<NSString *> *moodNames;
@property (readonly, copy, atomic, nullable) INDateComponentsRange *releaseDate;
@property (readonly, assign, atomic) INMediaReference reference;
@property (readonly, copy, atomic, nullable) NSString *mediaIdentifier;
@end

#ifdef __cplusplus
}
#endif
