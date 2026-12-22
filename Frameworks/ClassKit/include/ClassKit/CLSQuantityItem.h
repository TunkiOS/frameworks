#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <ClassKit/CLSActivityItem.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(11.3), macos(11.0), macCatalyst(14.0)) API_UNAVAILABLE(watchos, tvos)
@interface CLSQuantityItem : CLSActivityItem
@property (assign, nonatomic) double quantity;
- (nonnull instancetype)initWithIdentifier:(nonnull NSString *)identifier title:(nonnull NSString *)title __attribute__((objc_designated_initializer));
@end

#ifdef __cplusplus
}
#endif
