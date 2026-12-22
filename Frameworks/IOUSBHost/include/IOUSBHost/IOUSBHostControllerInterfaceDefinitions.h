#pragma once
#include <os/availability.h>
#include <IOKit/usb/AppleUSBDefinitions.h>
#include <IOKit/usb/IOUSBHostFamilyDefinitions.h>
#ifdef __OBJC__

typedef enum {
    IOUSBHostCIUserClientVersion100 = 0
} IOUSBHostCIUserClientVersion;
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifndef __OBJC__
int IOUSBHostCIUserClientVersion;
#endif

typedef enum {
    IOUSBHostCIExceptionTypeUnknown = 0,
    IOUSBHostCIExceptionTypeCapabilitiesInvalid,
    IOUSBHostCIExceptionTypeTerminated,
    IOUSBHostCIExceptionTypeCommandReadCollision,
    IOUSBHostCIExceptionTypeCommandWriteFailed,
    IOUSBHostCIExceptionTypeCommandTimeout,
    IOUSBHostCIExceptionTypeCommandFailure,
    IOUSBHostCIExceptionTypeInterruptInvalid,
    IOUSBHostCIExceptionTypeInterruptOverflow,
    IOUSBHostCIExceptionTypeDoorbellReadCollision,
    IOUSBHostCIExceptionTypeDoorbellOverflow,
    IOUSBHostCIExceptionTypeProtocolError,
    IOUSBHostCIExceptionTypeFrameUpdateError
} IOUSBHostCIExceptionType;

typedef enum {
    IOUSBHostCIMessageTypeControllerCapabilities = 0,
    IOUSBHostCIMessageTypePortCapabilities,
    IOUSBHostCIMessageTypePortEvent = 8,
    IOUSBHostCIMessageTypeFrameNumberUpdate,
    IOUSBHostCIMessageTypeFrameTimestampUpdate,
    IOUSBHostCIMessageTypeCommandMin = 16,
    IOUSBHostCIMessageTypeControllerPowerOn = 16,
    IOUSBHostCIMessageTypeControllerPowerOff,
    IOUSBHostCIMessageTypeControllerStart,
    IOUSBHostCIMessageTypeControllerPause,
    IOUSBHostCIMessageTypeControllerFrameNumber,
    IOUSBHostCIMessageTypePortPowerOn = 24,
    IOUSBHostCIMessageTypePortPowerOff,
    IOUSBHostCIMessageTypePortResume,
    IOUSBHostCIMessageTypePortSuspend,
    IOUSBHostCIMessageTypePortReset,
    IOUSBHostCIMessageTypePortDisable,
    IOUSBHostCIMessageTypePortStatus,
    IOUSBHostCIMessageTypeDeviceCreate = 32,
    IOUSBHostCIMessageTypeDeviceDestroy,
    IOUSBHostCIMessageTypeDeviceStart,
    IOUSBHostCIMessageTypeDevicePause,
    IOUSBHostCIMessageTypeDeviceUpdate,
    IOUSBHostCIMessageTypeEndpointCreate = 40,
    IOUSBHostCIMessageTypeEndpointDestroy,
    IOUSBHostCIMessageTypeEndpoint_reserved_,
    IOUSBHostCIMessageTypeEndpointPause,
    IOUSBHostCIMessageTypeEndpointUpdate,
    IOUSBHostCIMessageTypeEndpointReset,
    IOUSBHostCIMessageTypeEndpointSetNextTransfer,
    IOUSBHostCIMessageTypeCommandMax = 55,
    IOUSBHostCIMessageTypeSetupTransfer = 56,
    IOUSBHostCIMessageTypeNormalTransfer,
    IOUSBHostCIMessageTypeStatusTransfer,
    IOUSBHostCIMessageTypeIsochronousTransfer,
    IOUSBHostCIMessageTypeLink,
    IOUSBHostCIMessageTypeTransferComplete
} IOUSBHostCIMessageType;

typedef enum {
    IOUSBHostCIMessageStatusReserved = 0,
    IOUSBHostCIMessageStatusSuccess,
    IOUSBHostCIMessageStatusOffline,
    IOUSBHostCIMessageStatusNotPermitted,
    IOUSBHostCIMessageStatusBadArgument,
    IOUSBHostCIMessageStatusTimeout,
    IOUSBHostCIMessageStatusNoResources,
    IOUSBHostCIMessageStatusEndpointStopped,
    IOUSBHostCIMessageStatusProtocolError,
    IOUSBHostCIMessageStatusTransactionError,
    IOUSBHostCIMessageStatusOverrunError,
    IOUSBHostCIMessageStatusStallError,
    IOUSBHostCIMessageStatusMissedServiceError,
    IOUSBHostCIMessageStatusError
} IOUSBHostCIMessageStatus;

typedef enum {
    IOUSBHostCIDeviceSpeedNone = kIOUSBHostConnectionSpeedNone,
    IOUSBHostCIDeviceSpeedFull = kIOUSBHostConnectionSpeedFull,
    IOUSBHostCIDeviceSpeedLow = kIOUSBHostConnectionSpeedLow,
    IOUSBHostCIDeviceSpeedHigh = kIOUSBHostConnectionSpeedHigh,
    IOUSBHostCIDeviceSpeedSuper = kIOUSBHostConnectionSpeedSuper,
    IOUSBHostCIDeviceSpeedSuperPlus = kIOUSBHostConnectionSpeedSuperPlus,
    IOUSBHostCIDeviceSpeedSuperPlusBy2 = kIOUSBHostConnectionSpeedSuperPlusBy2,
    IOUSBHostCIDeviceSpeedOther = kIOUSBHostConnectionSpeedOther
} IOUSBHostCIDeviceSpeed;

typedef enum {
    IOUSBHostCILinkStateU0 = 0,
    IOUSBHostCILinkStateU1 = 1,
    IOUSBHostCILinkStateU2 = 2,
    IOUSBHostCILinkStateU3 = 3,
    IOUSBHostCILinkStateDisabled = 4,
    IOUSBHostCILinkStateRxDetect = 5,
    IOUSBHostCILinkStateInactive = 6,
    IOUSBHostCILinkStatePolling = 7,
    IOUSBHostCILinkStateRecovery = 8,
    IOUSBHostCILinkStateReset = 9,
    IOUSBHostCILinkStateCompliance = 10,
    IOUSBHostCILinkStateTest = 11,
    IOUSBHostCILinkStateResume = 15
} IOUSBHostCILinkState;
typedef uint32_t IOUSBHostCIPortStatus;

enum {
    IOUSBHostCIPortStatusPowered = ((uint32_t)(1) << 0),
    IOUSBHostCIPortStatusOvercurrent = ((uint32_t)(1) << 1),
    IOUSBHostCIPortStatusConnected = ((uint32_t)(1) << 2),
    IOUSBHostCIPortStatusLinkState = (~(((uint64_t)(1) << 4) - 1) & (((uint64_t)(1) << 7) | (((uint64_t)(1) << 7) - 1))),
    IOUSBHostCIPortStatusLinkStatePhase = (4),
    IOUSBHostCIPortStatusSpeed = (~(((uint64_t)(1) << 8) - 1) & (((uint64_t)(1) << 10) | (((uint64_t)(1) << 10) - 1))),
    IOUSBHostCIPortStatusSpeedPhase = (8),
    IOUSBHostCIPortStatusOvercurrentChange = ((uint32_t)(1) << 17),
    IOUSBHostCIPortStatusConnectChange = ((uint32_t)(1) << 18),
    IOUSBHostCIPortStatusLinkStateChange = ((uint32_t)(1) << 20),
    IOUSBHostCIPortStatusChangeMask = IOUSBHostCIPortStatusLinkStateChange | IOUSBHostCIPortStatusConnectChange | IOUSBHostCIPortStatusOvercurrentChange
};
typedef uint32_t IOUSBHostCIDoorbell;

enum {
    IOUSBHostCIDoorbellDeviceAddress = (~(((uint32_t)(1) << 0) - 1) & (((uint32_t)(1) << 7) | (((uint32_t)(1) << 7) - 1))),
    IOUSBHostCIDoorbellDeviceAddressPhase = (0),
    IOUSBHostCIDoorbellEndpointAddress = (~(((uint32_t)(1) << 8) - 1) & (((uint32_t)(1) << 15) | (((uint32_t)(1) << 15) - 1))),
    IOUSBHostCIDoorbellEndpointAddressPhase = (8),
    IOUSBHostCIDoorbellStreamID = (~(((uint32_t)(1) << 16) - 1) & (((uint32_t)(1) << 31) | (((uint32_t)(1) << 31) - 1))),
    IOUSBHostCIDoorbellStreamIDPhase = (16)
};

#pragma pack(push, 1)
struct IOUSBHostCIMessage {
    uint32_t control;
    uint32_t data0;
    uint64_t data1;
};
#pragma pack(pop)
typedef struct IOUSBHostCIMessage IOUSBHostCIMessage;

enum {
    IOUSBHostCIMessageControlType = (~(((uint32_t)(1) << 0) - 1) & (((uint32_t)(1) << 5) | (((uint32_t)(1) << 5) - 1))),
    IOUSBHostCIMessageControlTypePhase = (0),
    IOUSBHostCIMessageControlStatus = (~(((uint32_t)(1) << 8) - 1) & (((uint32_t)(1) << 11) | (((uint32_t)(1) << 11) - 1))),
    IOUSBHostCIMessageControlStatusPhase = (8),
    IOUSBHostCIMessageControlNoResponse = ((uint32_t)(1) << 14),
    IOUSBHostCIMessageControlValid = ((uint32_t)(1) << 15)
};

enum {
    IOUSBHostCICapabilitiesMessageControlPortCount = (~(((uint32_t)(1) << 16) - 1) & (((uint32_t)(1) << 19) | (((uint32_t)(1) << 19) - 1))),
    IOUSBHostCICapabilitiesMessageControlPortCountPhase = (16),
    IOUSBHostCICapabilitiesMessageData0CommandTimeoutThreshold = (~(((uint32_t)(1) << 0) - 1) & (((uint32_t)(1) << 1) | (((uint32_t)(1) << 1) - 1))),
    IOUSBHostCICapabilitiesMessageData0CommandTimeoutThresholdPhase = (0),
    IOUSBHostCICapabilitiesMessageData0ConnectionLatency = (~(((uint32_t)(1) << 4) - 1) & (((uint32_t)(1) << 7) | (((uint32_t)(1) << 7) - 1))),
    IOUSBHostCICapabilitiesMessageData0ConnectionLatencyPhase = (4)
};

enum {
    IOUSBHostCIPortCapabilitiesMessageControlPortNumber = (~(((uint32_t)(1) << 16) - 1) & (((uint32_t)(1) << 19) | (((uint32_t)(1) << 19) - 1))),
    IOUSBHostCIPortCapabilitiesMessageControlPortNumberPhase = (16),
    IOUSBHostCIPortCapabilitiesMessageControlInternalConnector = ((uint32_t)(1) << 23),
    IOUSBHostCIPortCapabilitiesMessageControlConnectorType = (~(((uint32_t)(1) << 24) - 1) & (((uint32_t)(1) << 31) | (((uint32_t)(1) << 31) - 1))),
    IOUSBHostCIPortCapabilitiesMessageControlConnectorTypePhase = (24),
    IOUSBHostCIPortCapabilitiesMessageData0MaxPower = (~(((uint32_t)(1) << 0) - 1) & (((uint32_t)(1) << 7) | (((uint32_t)(1) << 7) - 1))),
    IOUSBHostCIPortCapabilitiesMessageData0MaxPowerPhase = (0)
};

enum {
    IOUSBHostCICommandMessageControlStatus = IOUSBHostCIMessageControlStatus,
    IOUSBHostCICommandMessageControlStatusPhase = IOUSBHostCIMessageControlStatusPhase,
    IOUSBHostCICommandMessageData0RootPort = (~(((uint32_t)(1) << 0) - 1) & (((uint32_t)(1) << 3) | (((uint32_t)(1) << 3) - 1))),
    IOUSBHostCICommandMessageData0RootPortPhase = (0),
    IOUSBHostCICommandMessageData0DeviceAddress = (~(((uint32_t)(1) << 0) - 1) & (((uint32_t)(1) << 7) | (((uint32_t)(1) << 7) - 1))),
    IOUSBHostCICommandMessageData0DeviceAddressPhase = (0),
    IOUSBHostCICommandMessageData0EndpointAddress = (~(((uint32_t)(1) << 8) - 1) & (((uint32_t)(1) << 15) | (((uint32_t)(1) << 15) - 1))),
    IOUSBHostCICommandMessageData0EndpointAddressPhase = (8),
    IOUSBHostCICommandMessageData0StreamID = (~(((uint32_t)(1) << 16) - 1) & (((uint32_t)(1) << 31) | (((uint32_t)(1) << 31) - 1))),
    IOUSBHostCICommandMessageData0StreamIDPhase = (16)
};

typedef enum {
    IOUSBHostCIControllerStateOff = 0,
    IOUSBHostCIControllerStatePaused,
    IOUSBHostCIControllerStateActive
} IOUSBHostCIControllerState;

typedef enum {
    IOUSBHostCIPortStateOff = 0,
    IOUSBHostCIPortStatePowered,
    IOUSBHostCIPortStateSuspended,
    IOUSBHostCIPortStateActive
} IOUSBHostCIPortState;

enum {
    IOUSBHostCIPortEventMessageData0PortNumber = (~(((uint32_t)(1) << 0) - 1) & (((uint32_t)(1) << 3) | (((uint32_t)(1) << 3) - 1))),
    IOUSBHostCIPortEventMessageData0PortNumberPhase = (0)
};

enum {
    IOUSBHostCIPortStatusCommandData1Powered = IOUSBHostCIPortStatusPowered,
    IOUSBHostCIPortStatusCommandData1Overcurrent = IOUSBHostCIPortStatusOvercurrent,
    IOUSBHostCIPortStatusCommandData1Connected = IOUSBHostCIPortStatusConnected,
    IOUSBHostCIPortStatusCommandData1LinkState = IOUSBHostCIPortStatusLinkState,
    IOUSBHostCIPortStatusCommandData1LinkStatePhase = IOUSBHostCIPortStatusLinkStatePhase,
    IOUSBHostCIPortStatusCommandData1Speed = IOUSBHostCIPortStatusSpeed,
    IOUSBHostCIPortStatusCommandData1SpeedPhase = IOUSBHostCIPortStatusSpeedPhase,
    IOUSBHostCIPortStatusCommandData1OvercurrentChange = IOUSBHostCIPortStatusOvercurrentChange,
    IOUSBHostCIPortStatusCommandData1ConnectChange = IOUSBHostCIPortStatusConnectChange,
    IOUSBHostCIPortStatusCommandData1LinkStateChange = IOUSBHostCIPortStatusLinkStateChange,
    IOUSBHostCIPortStatusCommandData1ChangeMask = IOUSBHostCIPortStatusChangeMask
};

typedef enum {
    IOUSBHostCIDeviceStateDestroyed = 0,
    IOUSBHostCIDeviceStatePaused,
    IOUSBHostCIDeviceStateActive
} IOUSBHostCIDeviceState;

enum {
    IOUSBHostCIDeviceCreateCommandData0RootPort = (~(((uint32_t)(1) << 0) - 1) & (((uint32_t)(1) << 3) | (((uint32_t)(1) << 3) - 1))),
    IOUSBHostCIDeviceCreateCommandData0RootPortPhase = (0),
    IOUSBHostCIDeviceCreateCommandData0Route = (~(((uint32_t)(1) << 4) - 1) & (((uint32_t)(1) << 23) | (((uint32_t)(1) << 23) - 1))),
    IOUSBHostCIDeviceCreateCommandData0RoutePhase = (4)
};

enum {
    IOUSBHostCIDeviceCreateCommandData1DeviceAddress = (~(((uint64_t)(1) << 0) - 1) & (((uint64_t)(1) << 7) | (((uint64_t)(1) << 7) - 1))),
    IOUSBHostCIDeviceCreateCommandData1DeviceAddressPhase = (0)
};

enum {
    IOUSBHostCIDeviceUpdateCommandData1DescriptorAddress = (~(((uint64_t)(1) << 0) - 1) & (((uint64_t)(1) << 63) | (((uint64_t)(1) << 63) - 1))),
    IOUSBHostCIDeviceUpdateCommandData1DescriptorAddressPhase = (0)
};

typedef enum {
    IOUSBHostCIEndpointStateDestroyed = 0,
    IOUSBHostCIEndpointStateHalted,
    IOUSBHostCIEndpointStatePaused,
    IOUSBHostCIEndpointStateActive
} IOUSBHostCIEndpointState;

enum {
    IOUSBHostCIEndpointCreateCommandData1Descriptor = (~(((uint64_t)(1) << 0) - 1) & (((uint64_t)(1) << 63) | (((uint64_t)(1) << 63) - 1))),
    IOUSBHostCIEndpointCreateCommandData1DescriptorPhase = (0)
};

enum {
    IOUSBHostCIEndpointUpdateCommandData1Descriptor = (~(((uint64_t)(1) << 0) - 1) & (((uint64_t)(1) << 63) | (((uint64_t)(1) << 63) - 1))),
    IOUSBHostCIEndpointUpdateCommandData1DescriptorPhase = (0)
};

enum {
    IOUSBHostCIEndpointResetCommandData1ClearState = ((uint32_t)(1) << 0)
};

enum {
    IOUSBHostCIEndpointSetNextTransferCommandData1Address = (~(((uint64_t)(1) << 0) - 1) & (((uint64_t)(1) << 63) | (((uint64_t)(1) << 63) - 1))),
    IOUSBHostCIEndpointSetNextTransferCommandData1AddressPhase = (0)
};

enum {
    IOUSBHostCISetupTransferData1bmRequestType = (~(((uint64_t)(1) << 0) - 1) & (((uint64_t)(1) << 7) | (((uint64_t)(1) << 7) - 1))),
    IOUSBHostCISetupTransferData1bmRequestTypePhase = (0),
    IOUSBHostCISetupTransferData1bRequest = (~(((uint64_t)(1) << 8) - 1) & (((uint64_t)(1) << 15) | (((uint64_t)(1) << 15) - 1))),
    IOUSBHostCISetupTransferData1bRequestPhase = (8),
    IOUSBHostCISetupTransferData1wValue = (~(((uint64_t)(1) << 16) - 1) & (((uint64_t)(1) << 31) | (((uint64_t)(1) << 31) - 1))),
    IOUSBHostCISetupTransferData1wValuePhase = (16),
    IOUSBHostCISetupTransferData1wIndex = (~(((uint64_t)(1) << 32) - 1) & (((uint64_t)(1) << 47) | (((uint64_t)(1) << 47) - 1))),
    IOUSBHostCISetupTransferData1wIndexPhase = (32),
    IOUSBHostCISetupTransferData1wLength = (~(((uint64_t)(1) << 48) - 1) & (((uint64_t)(1) << 63) | (((uint64_t)(1) << 63) - 1))),
    IOUSBHostCISetupTransferData1wLengthPhase = (48)
};

enum {
    IOUSBHostCINormalTransferData0Length = (~(((uint32_t)(1) << 0) - 1) & (((uint32_t)(1) << 27) | (((uint32_t)(1) << 27) - 1))),
    IOUSBHostCINormalTransferData0LengthPhase = (0)
};

enum {
    IOUSBHostCINormalTransferData1Buffer = (~(((uint64_t)(1) << 0) - 1) & (((uint64_t)(1) << 63) | (((uint64_t)(1) << 63) - 1))),
    IOUSBHostCINormalTransferData1BufferPhase = (0)
};

enum {
    IOUSBHostCIIsochronousTransferControlFrameNumber = (~(((uint32_t)(1) << 16) - 1) & (((uint32_t)(1) << 23) | (((uint32_t)(1) << 23) - 1))),
    IOUSBHostCIIsochronousTransferControlFrameNumberPhase = (16),
    IOUSBHostCIIsochronousTransferControlASAP = ((uint32_t)(1) << 24)
};

enum {
    IOUSBHostCIIsochronousTransferData0Length = IOUSBHostCINormalTransferData0Length,
    IOUSBHostCIIsochronousTransferData0LengthPhase = IOUSBHostCINormalTransferData0LengthPhase
};

enum {
    IOUSBHostCIIsochronousTransferData1Buffer = IOUSBHostCINormalTransferData1Buffer,
    IOUSBHostCIIsochronousTransferData1BufferPhase = IOUSBHostCINormalTransferData1BufferPhase
};

enum {
    IOUSBHostCILinkData1TransferStructureAddress = (~(((uint64_t)(1) << 0) - 1) & (((uint64_t)(1) << 63) | (((uint64_t)(1) << 63) - 1))),
    IOUSBHostCILinkData1TransferStructureAddressPhase = (0)
};

enum {
    IOUSBHostCITransferCompletionMessageControlStatus = IOUSBHostCIMessageControlStatus,
    IOUSBHostCITransferCompletionMessageControlStatusPhase = IOUSBHostCIMessageControlStatusPhase,
    IOUSBHostCITransferCompletionMessageControlDeviceAddress = (~(((uint32_t)(1) << 16) - 1) & (((uint32_t)(1) << 23) | (((uint32_t)(1) << 23) - 1))),
    IOUSBHostCITransferCompletionMessageControlDeviceAddressPhase = (16),
    IOUSBHostCITransferCompletionMessageControlEndpointAddress = (~(((uint32_t)(1) << 24) - 1) & (((uint32_t)(1) << 31) | (((uint32_t)(1) << 31) - 1))),
    IOUSBHostCITransferCompletionMessageControlEndpointAddressPhase = (24)
};

enum {
    IOUSBHostCITransferCompletionMessageData0TransferLength = (~(((uint32_t)(1) << 0) - 1) & (((uint32_t)(1) << 27) | (((uint32_t)(1) << 27) - 1))),
    IOUSBHostCITransferCompletionMessageData0TransferLengthPhase = (0)
};

enum {
    IOUSBHostCITransferCompletionMessageData1TransferStructure = (~(((uint64_t)(1) << 0) - 1) & (((uint64_t)(1) << 63) | (((uint64_t)(1) << 63) - 1))),
    IOUSBHostCITransferCompletionMessageData1TransferStructurePhase = (0)
};

#ifdef __cplusplus
}
#endif
