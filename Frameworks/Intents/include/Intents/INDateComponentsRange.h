#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class EKRecurrenceRule;
@class INRecurrenceRule;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(10.0), macos(11.0), watchos(3.2), tvos(14.0))
@interface INDateComponentsRange : NSObject <NSCopying, NSSecureCoding>
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithStartDateComponents:(nullable NSDateComponents *)startDateComponents endDateComponents:(nullable NSDateComponents *)endDateComponents;
- (nonnull instancetype)initWithStartDateComponents:(nullable NSDateComponents *)startDateComponents endDateComponents:(nullable NSDateComponents *)endDateComponents recurrenceRule:(nullable INRecurrenceRule *)recurrenceRule __attribute__((objc_designated_initializer)) API_AVAILABLE(ios(11.0), watchos(4.0));
@property (readonly, copy, atomic, nullable) NSDateComponents *startDateComponents;
@property (readonly, copy, atomic, nullable) NSDateComponents *endDateComponents;
@property (readonly, copy, atomic, nullable) INRecurrenceRule *recurrenceRule API_AVAILABLE(ios(11.0), watchos(4.0));
- (nonnull instancetype)initWithEKRecurrenceRule:(nonnull EKRecurrenceRule *)recurrenceRule API_AVAILABLE(ios(11.0), watchos(4.0));
- (nullable EKRecurrenceRule *)EKRecurrenceRule API_AVAILABLE(ios(11.0), watchos(4.0));
@end

#ifdef __cplusplus
}
#endif
