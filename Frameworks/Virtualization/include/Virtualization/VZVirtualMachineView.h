#pragma once
#include <os/availability.h>
#import <Cocoa/Cocoa.h>
#import <Virtualization/VZDefines.h>

@class VZVirtualMachine;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0))
@interface VZVirtualMachineView : NSView
@property (strong, nullable) VZVirtualMachine *virtualMachine;
@property BOOL capturesSystemKeys;
@property BOOL automaticallyReconfiguresDisplay API_AVAILABLE(macos(14.0));
@end

#ifdef __cplusplus
}
#endif
