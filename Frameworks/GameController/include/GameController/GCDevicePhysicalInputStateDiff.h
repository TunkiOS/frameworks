#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <GameController/GCPhysicalInputElement.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) GCDevicePhysicalInputElementChange : NSInteger;
typedef enum GCDevicePhysicalInputElementChange GCDevicePhysicalInputElementChange;

/// Whether a part has changed.
enum API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) GCDevicePhysicalInputElementChange : NSInteger {
    /// It isn't known.
    GCDevicePhysicalInputElementUnknownChange = -1,
    /// It hasn't.
    GCDevicePhysicalInputElementNoChange = 0,
    /// It has.
    GCDevicePhysicalInputElementChanged = 1
};

/// What has changed since the state before.
API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0))
@protocol GCDevicePhysicalInputStateDiff <NSObject>
/// Whether a part has changed.
- (GCDevicePhysicalInputElementChange)changeForElement:(nonnull id<GCPhysicalInputElement>)element;
/// The parts that have changed, or nil if that isn't known.
- (nullable NSEnumerator<id<GCPhysicalInputElement>> *)changedElements __attribute__((swift_private));
@end

#ifdef __cplusplus
}
#endif
