#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(15.0), macos(12.0), watchos(8.0))
@interface PKDateComponentsRange : NSObject <NSCopying, NSSecureCoding>
- (nonnull instancetype)init __attribute__((unavailable));
- (nullable instancetype)initWithStartDateComponents:(nonnull NSDateComponents *)startDateComponents endDateComponents:(nonnull NSDateComponents *)endDateComponents;
@property (readonly, copy, nonatomic) NSDateComponents * _Nonnull startDateComponents;
@property (readonly, copy, nonatomic) NSDateComponents * _Nonnull endDateComponents;
@end

#ifdef __cplusplus
}
#endif
