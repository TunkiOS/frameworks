#pragma once
#include <os/availability.h>
#include <IOKit/IOTypes.h>
#include <stdint.h>

#pragma pack(push, 4)
struct IOI2CRequest;
#pragma pack(pop)
typedef struct IOI2CRequest IOI2CRequest;

#ifdef __cplusplus
extern "C" {
#endif

struct IOI2CBuffer;
typedef struct IOI2CBuffer IOI2CBuffer;
typedef void (*IOI2CRequestCompletion)(IOI2CRequest *);

enum {
    kIOI2CNoTransactionType = 0,
    kIOI2CSimpleTransactionType = 1,
    kIOI2CDDCciReplyTransactionType = 2,
    kIOI2CCombinedTransactionType = 3,
    kIOI2CDisplayPortNativeTransactionType = 4
};

enum {
    kIOI2CUseSubAddressCommFlag = 2
};

#pragma pack(push, 4)
struct IOI2CRequest {
    IOOptionBits sendTransactionType;
    IOOptionBits replyTransactionType;
    uint32_t sendAddress;
    uint32_t replyAddress;
    uint8_t sendSubAddress;
    uint8_t replySubAddress;
    uint8_t __reservedA[2];
    uint64_t minReplyDelay;
    IOReturn result;
    IOOptionBits commFlags;
    uint32_t __padA;
    uint32_t sendBytes;
    uint32_t __reservedB[2];
    uint32_t __padB;
    uint32_t replyBytes;
    IOI2CRequestCompletion completion;
    vm_address_t sendBuffer;
    vm_address_t replyBuffer;
    uint32_t __reservedC[10];
};
#pragma pack(pop)

#define kIOI2CInterfaceClassName "IOI2CInterface"
#define kIOI2CInterfaceIDKey "IOI2CInterfaceID"
#define kIOI2CBusTypeKey "IOI2CBusType"
#define kIOI2CTransactionTypesKey "IOI2CTransactionTypes"
#define kIOI2CSupportedCommFlagsKey "IOI2CSupportedCommFlags"
#define kIOFBI2CInterfaceInfoKey "IOFBI2CInterfaceInfo"
#define kIOFBI2CInterfaceIDsKey "IOFBI2CInterfaceIDs"

enum {
    kIOI2CBusTypeI2C = 1,
    kIOI2CBusTypeDisplayPort = 2
};

struct IOI2CBusTiming {
    AbsoluteTime bitTimeout;
    AbsoluteTime byteTimeout;
    AbsoluteTime acknowledgeTimeout;
    AbsoluteTime startTimeout;
    AbsoluteTime holdTime;
    AbsoluteTime riseFallTime;
    UInt32 __reservedA[8];
};
typedef struct IOI2CBusTiming IOI2CBusTiming;

enum {
    kIOI2CBusNumberMask = 255
};
IOReturn IOFBGetI2CInterfaceCount(io_service_t framebuffer, IOItemCount *count);
IOReturn IOFBCopyI2CInterfaceForBus(io_service_t framebuffer, IOOptionBits bus, io_service_t *interface);
struct IOI2CConnect;
typedef struct IOI2CConnect *IOI2CConnectRef;
IOReturn IOI2CCopyInterfaceForID(CFTypeRef identifier, io_service_t *interface);
IOReturn IOI2CInterfaceOpen(io_service_t interface, IOOptionBits options, IOI2CConnectRef *connect);
IOReturn IOI2CInterfaceClose(IOI2CConnectRef connect, IOOptionBits options);
IOReturn IOI2CSendRequest(IOI2CConnectRef connect, IOOptionBits options, IOI2CRequest *request);

#ifdef __cplusplus
}
#endif
