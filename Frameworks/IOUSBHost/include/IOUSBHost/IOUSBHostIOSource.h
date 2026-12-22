#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <IOUSBHost/IOUSBHostDefinitions.h>
#import <IOUSBHost/IOUSBHostInterface.h>

@class IOUSBHostIOSource;

#ifdef __cplusplus
extern "C" {
#endif

struct IOUSBHostIOSourceDescriptors {
    uint16_t bcdUSB;
    IOUSBEndpointDescriptor descriptor;
    IOUSBSuperSpeedEndpointCompanionDescriptor ssCompanionDescriptor;
    IOUSBSuperSpeedPlusIsochronousEndpointCompanionDescriptor sspCompanionDescriptor;
};
typedef struct IOUSBHostIOSourceDescriptors IOUSBHostIOSourceDescriptors;

@interface IOUSBHostIOSource : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
@property (readonly) IOUSBHostInterface * _Nonnull hostInterface;
@property (readonly) NSUInteger deviceAddress;
@property (readonly) NSUInteger endpointAddress;
@end

#ifdef __cplusplus
}
#endif
