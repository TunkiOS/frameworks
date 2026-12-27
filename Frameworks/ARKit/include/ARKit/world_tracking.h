#pragma once
#include <os/availability.h>
// ARKitCore, a framework below this one, declares these. This repository
// doesn't have it, so without an SDK there is nothing to declare.
#if __has_include(<ARKitCore/world_tracking.h>)
#include <ARKitCore/world_tracking.h>
#else
// But this one, which CompositorServices takes and gives: where a device is,
// and how it is turned, at some moment.
#ifdef __OBJC__
#import <Foundation/Foundation.h>
/// Any anchor: something with a place in the world.
@protocol OS_ar_anchor <NSObject>
@end
/// An anchor that is followed as it moves.
@protocol OS_ar_trackable_anchor <OS_ar_anchor>
@end
/// The anchor of the device itself.
@protocol OS_ar_device_anchor <OS_ar_trackable_anchor>
@end
/// The anchor of the device itself.
typedef NSObject<OS_ar_device_anchor> *ar_device_anchor_t __attribute__((objc_independent_class)) __attribute__((swift_private)) API_AVAILABLE(visionos(1.0), macos(26.0));
#else
/// The anchor of the device itself.
typedef struct ar_device_anchor_s *ar_device_anchor_t;
#endif
#endif
