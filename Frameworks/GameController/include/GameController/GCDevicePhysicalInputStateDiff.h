#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <GameController/GCPhysicalInputElement.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) GCDevicePhysicalInputElementChange : NSInteger;
typedef enum GCDevicePhysicalInputElementChange GCDevicePhysicalInputElementChange;

enum API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) GCDevicePhysicalInputElementChange : NSInteger {
    GCDevicePhysicalInputElementUnknownChange = -1,
    GCDevicePhysicalInputElementNoChange = 0,
    GCDevicePhysicalInputElementChanged = 1
};

API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0))
@protocol GCDevicePhysicalInputStateDiff <NSObject>
- (GCDevicePhysicalInputElementChange)changeForElement:(nonnull id<GCPhysicalInputElement>)element;
- (nullable NSEnumerator<id<GCPhysicalInputElement>> *)changedElements __attribute__((swift_private));
@end

#ifdef __cplusplus
}
#endif
