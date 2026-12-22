#pragma once
#include <os/availability.h>
#include <IOUSBHost/IOUSBHostControllerInterfaceDefinitions.h>
#include <IOKit/usb/IOUSBHostFamilyDefinitions.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

IOReturn IOUSBHostCIMessageStatusToIOReturn(IOUSBHostCIMessageStatus status);
#endif
IOUSBHostCIMessageStatus IOUSBHostCIMessageStatusFromIOReturn(IOReturn status);
bool IOUSBHostCILinkStateEnabled(const IOUSBHostCILinkState linkState);
const char *IOUSBHostCIMessageTypeToString(IOUSBHostCIMessageType type);
const char *IOUSBHostCIMessageStatusToString(IOUSBHostCIMessageStatus status);
const char *IOUSBHostCILinkStateToString(IOUSBHostCILinkState linkState);
const char *IOUSBHostCIDeviceSpeedToString(IOUSBHostCIDeviceSpeed speed);
const char *IOUSBHostCIExceptionTypeToString(IOUSBHostCIExceptionType exceptionType);
const char *IOUSBHostCIControllerStateToString(IOUSBHostCIControllerState controllerState);
const char *IOUSBHostCIPortStateToString(IOUSBHostCIPortState portState);
const char *IOUSBHostCIDeviceStateToString(IOUSBHostCIDeviceState deviceState);
const char *IOUSBHostCIEndpointStateToString(IOUSBHostCIEndpointState endpointState);

#ifdef __cplusplus
}
#endif
