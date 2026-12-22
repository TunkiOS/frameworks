#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <GameController/GCProductCategories.h>

@class GCPhysicalInputProfile;
@class GCDeviceHaptics;
@protocol GCDevicePhysicalInput;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0))
@protocol GCDevice <NSObject>
@property (nonatomic, strong) dispatch_queue_t _Nonnull handlerQueue API_AVAILABLE(ios(9.0), macos(10.11), tvos(9.0));
@property (readonly, copy, nonatomic, nullable) NSString *vendorName API_AVAILABLE(ios(7.0), macos(10.9), tvos(9.0));
@property (readonly, nonatomic) NSString * _Nonnull productCategory API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0));
@property (readonly, nonatomic, strong) GCPhysicalInputProfile * _Nonnull physicalInputProfile API_DEPRECATED("No longer supported.", ios(14.0, 16.0), macos(11.0, 13.0), tvos(14.0, 16.0));
@end

#ifdef __cplusplus
}
#endif
