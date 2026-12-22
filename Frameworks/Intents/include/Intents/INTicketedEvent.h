#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/INTicketedEventCategory.h>

@class CLPlacemark;
@class INDateComponentsRange;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(13.0), macos(11.0), watchos(6.0)) API_UNAVAILABLE(tvos)
@interface INTicketedEvent : NSObject <NSCopying, NSSecureCoding>
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithCategory:(INTicketedEventCategory)category name:(nonnull NSString *)name eventDuration:(nonnull INDateComponentsRange *)eventDuration location:(nullable CLPlacemark *)location __attribute__((objc_designated_initializer));
@property (readonly, assign, atomic) INTicketedEventCategory category;
@property (readonly, copy, atomic) NSString * _Nonnull name;
@property (readonly, copy, atomic) INDateComponentsRange * _Nonnull eventDuration;
@property (readonly, copy, atomic, nullable) CLPlacemark *location;
@end

#ifdef __cplusplus
}
#endif
