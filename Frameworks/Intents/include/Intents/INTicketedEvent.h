#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/INTicketedEventCategory.h>

@class CLPlacemark;
@class INDateComponentsRange;

#ifdef __cplusplus
extern "C" {
#endif

/// An event with tickets.
API_AVAILABLE(ios(13.0), macos(11.0), watchos(6.0)) API_UNAVAILABLE(tvos)
@interface INTicketedEvent : NSObject <NSCopying, NSSecureCoding>
/// Makes one with nothing in it.
- (nonnull instancetype)init __attribute__((unavailable));
/// Makes one from the given parts.
- (nonnull instancetype)initWithCategory:(INTicketedEventCategory)category name:(nonnull NSString *)name eventDuration:(nonnull INDateComponentsRange *)eventDuration location:(nullable CLPlacemark *)location __attribute__((objc_designated_initializer));
/// The category.
@property (readonly, assign, atomic) INTicketedEventCategory category;
/// Its name.
@property (readonly, copy, atomic) NSString * _Nonnull name;
/// The event duration.
@property (readonly, copy, atomic) INDateComponentsRange * _Nonnull eventDuration;
/// The location.
@property (readonly, copy, atomic, nullable) CLPlacemark *location;
@end

#ifdef __cplusplus
}
#endif
