#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class INNoteContent;
@class INSpeakableString;

#ifdef __cplusplus
extern "C" {
#endif

/// A note.
API_DEPRECATED("No longer supported.", ios(11.0, 27.0), watchos(4.0, 27.0)) API_UNAVAILABLE(macos, tvos)
@interface INNote : NSObject <NSCopying, NSSecureCoding>
/// Makes one from the given parts.
- (nonnull instancetype)initWithTitle:(nonnull INSpeakableString *)title contents:(nonnull NSArray<INNoteContent *> *)contents groupName:(nullable INSpeakableString *)groupName createdDateComponents:(nullable NSDateComponents *)createdDateComponents modifiedDateComponents:(nullable NSDateComponents *)modifiedDateComponents identifier:(nullable NSString *)identifier __attribute__((objc_designated_initializer));
/// Its title.
@property (readonly, copy, atomic) INSpeakableString * _Nonnull title;
/// The contents.
@property (readonly, copy, atomic) NSArray<INNoteContent *> * _Nonnull contents;
/// The group name.
@property (readonly, copy, atomic, nullable) INSpeakableString *groupName;
/// The created date components.
@property (readonly, copy, atomic, nullable) NSDateComponents *createdDateComponents;
/// The modified date components.
@property (readonly, copy, atomic, nullable) NSDateComponents *modifiedDateComponents;
/// What tells it from others.
@property (readonly, copy, atomic, nullable) NSString *identifier;
@end

#ifdef __cplusplus
}
#endif
