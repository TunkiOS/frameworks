#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <MLCompute/MLCLayer.h>

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", macos(11.3, 14.3), ios(14.5, 17.4), tvos(14.5, 17.4))
@interface MLCSelectionLayer : MLCLayer
+ (nonnull instancetype)layer __attribute__((swift_name("init()")));
@end

#ifdef __cplusplus
}
#endif
