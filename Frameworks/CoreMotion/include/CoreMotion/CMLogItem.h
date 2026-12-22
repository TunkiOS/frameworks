#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreMotion/CMAvailability.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(4.0))
@interface CMLogItem : NSObject <NSSecureCoding, NSCopying> {
@private
    id _internalLogItem;
}
@property (readonly, nonatomic) NSTimeInterval timestamp;
@end

#ifdef __cplusplus
}
#endif
