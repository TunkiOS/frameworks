#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class EKRecurrenceRule;
@class INRecurrenceRule;

#ifdef __cplusplus
extern "C" {
#endif

/// From one date to another.
API_AVAILABLE(ios(10.0), macos(11.0), watchos(3.2), tvos(14.0))
@interface INDateComponentsRange : NSObject <NSCopying, NSSecureCoding>
/// Makes one with nothing in it.
- (nonnull instancetype)init __attribute__((unavailable));
/// Makes one from the given parts.
- (nonnull instancetype)initWithStartDateComponents:(nullable NSDateComponents *)startDateComponents endDateComponents:(nullable NSDateComponents *)endDateComponents;
/// Makes one from the given parts.
- (nonnull instancetype)initWithStartDateComponents:(nullable NSDateComponents *)startDateComponents endDateComponents:(nullable NSDateComponents *)endDateComponents recurrenceRule:(nullable INRecurrenceRule *)recurrenceRule __attribute__((objc_designated_initializer)) API_AVAILABLE(ios(11.0), watchos(4.0));
/// The start date components.
@property (readonly, copy, atomic, nullable) NSDateComponents *startDateComponents;
/// The end date components.
@property (readonly, copy, atomic, nullable) NSDateComponents *endDateComponents;
/// The recurrence rule.
@property (readonly, copy, atomic, nullable) INRecurrenceRule *recurrenceRule API_AVAILABLE(ios(11.0), watchos(4.0));
/// Makes one with its EK recurrence rule.
- (nonnull instancetype)initWithEKRecurrenceRule:(nonnull EKRecurrenceRule *)recurrenceRule API_AVAILABLE(ios(11.0), watchos(4.0));
/// The same for calendars.
- (nullable EKRecurrenceRule *)EKRecurrenceRule API_AVAILABLE(ios(11.0), watchos(4.0));
@end

#ifdef __cplusplus
}
#endif
