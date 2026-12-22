#pragma once
#include <os/availability.h>

#define kIOPropertyNVMeSMARTCapableKey "NVMe SMART Capable"

#include <IOKit/IOReturn.h>
#include <IOKit/IOTypes.h>
#include <CoreFoundation/CFPlugIn.h>
#include <CoreFoundation/CFPlugInCOM.h>
#include <IOKit/IOCFPlugIn.h>

#ifdef __cplusplus
extern "C" {
#endif

enum {
    kNVMeIdentifyControllerSerialNumberLen = 20,
    kNVMeIdentifyControllerModelNumberLen = 40,
    kNVMeIdentifyControllerFirmwareRevisionLen = 8,
    kNVMeIdentifyControllerIEEEOUIIDLen = 3
};

#pragma pack(push, 1)
struct NVMePowerStateDescriptor {
    uint16_t MAXIMUM_POWER;
    uint8_t RESERVED1[2];
    uint32_t ENTRY_LATENCY;
    uint32_t EXIT_LATENCY;
    uint8_t RELATIVE_READ_THROUGHPUT;
    uint8_t RELATIVE_READ_LATENCY;
    uint8_t RELATIVE_WRITE_THROUGHPUT;
    uint8_t RELATIVE_WRITE_LATENCY;
    uint8_t RESERVED2[16];
};
#pragma pack(pop)
typedef struct NVMePowerStateDescriptor NVMePowerStateDescriptor;

#pragma pack(push, 1)
struct NVMeIdentifyControllerStruct {
    uint16_t PCI_VID;
    uint16_t PCI_SSVID;
    uint8_t SERIAL_NUMBER[20];
    uint8_t MODEL_NUMBER[40];
    uint8_t FW_REVISION[8];
    uint8_t RECOMMENDED_ARBITRATION_BURST;
    uint8_t IEEE_OUI_ID[3];
    uint8_t MIC;
    uint8_t MAX_DATA_TRANSFER_SIZE;
    uint16_t CONTROLLER_ID;
    uint8_t RESERVED1[176];
    uint16_t OPTIONAL_ADMIN_COMMAND_SUPPORT;
    uint8_t ABORT_COMMAND_LIMIT;
    uint8_t ASYNC_EVENT_REQUEST_LIMIT;
    uint8_t FW_UPDATES;
    uint8_t LOG_PAGE_ATTR;
    uint8_t ERROR_LOG_PAGE_ENTRIES;
    uint8_t NUM_OF_POWER_STATE_SUPPORT;
    uint8_t ADMIN_VENDOR_SPECIFIC_COMMAND_CONFIG;
    uint8_t AUTONOMOUS_POWER_STATE_TRANSITION_ATTR;
    uint8_t RESERVED2[246];
    uint8_t SQ_ENTRY_SIZE;
    uint8_t CQ_ENTRY_SIZE;
    uint8_t RESERVED3[2];
    uint32_t NUM_OF_NAMESPACES;
    uint16_t OPTIONAL_NVM_COMMAND_SUPPORT;
    uint16_t FUSE_OP_SUPPORT;
    uint8_t FORMAT_NVM_ATTR;
    uint8_t VOLATILE_WRITE_CACHE;
    uint16_t ATOMIC_WRITE_UNIT_NORMAL;
    uint16_t ATOMIC_WRITE_UNIT_POWER_FAIL;
    uint8_t NVM_VENDOR_SPECIFIC_COMMAND_CONFIG;
    uint8_t RESERVED4[1];
    uint16_t ATOMIC_COMPARE_AND_WRITE_UNIT;
    uint8_t RESERVED5[2];
    uint32_t SGL_SUPPORT;
    uint8_t RESERVED6[164];
    uint8_t RESERVED7[1344];
    NVMePowerStateDescriptor POWER_STATE_DESCRIPTORS[32];
    uint8_t RESERVED8[1024];
};
#pragma pack(pop)
typedef struct NVMeIdentifyControllerStruct NVMeIdentifyControllerStruct;

#pragma pack(push, 1)
struct NVMeLBAFormatDataStruct {
    uint16_t METADATA_SIZE;
    uint8_t LBA_DATA_SIZE;
    uint8_t RELATIVE_PERFORMANCE;
};
#pragma pack(pop)
typedef struct NVMeLBAFormatDataStruct NVMeLBAFormatDataStruct;

#pragma pack(push, 1)
struct NVMeIdentifyNamespaceStruct {
    uint64_t NAMESPACE_SIZE;
    uint64_t NAMESPACE_CAPACITY;
    uint64_t NAMESPACE_UTILIZATION;
    uint8_t NAMESPACE_FEATURES;
    uint8_t NUM_OF_LBA_FORMATS;
    uint8_t FORMATTED_LBA_SIZE;
    uint8_t METADATA_CAPS;
    uint8_t E2E_DATA_PROTECTION_CAPS;
    uint8_t E2E_DATA_PROTECTION_TYPE_SETTINGS;
    uint8_t NS_MULTIPATH_IO_AND_NS_SHARING_CAPS;
    uint8_t RESERVATION_CAPABILITIES;
    uint8_t RESERVED1[88];
    uint64_t IEEE_EXTENDED_UID;
    NVMeLBAFormatDataStruct LBA_FORMATS[16];
    uint8_t RESERVED2[192];
    uint8_t NSTYPE;
    uint8_t VENDOR_SPECIFIC[3711];
};
#pragma pack(pop)
typedef struct NVMeIdentifyNamespaceStruct NVMeIdentifyNamespaceStruct;

#pragma pack(push, 1)
struct NVMeSMARTData {
    uint8_t CRITICAL_WARNING;
    uint16_t TEMPERATURE;
    uint8_t AVAILABLE_SPARE;
    uint8_t AVAILABLE_SPARE_THRESHOLD;
    uint8_t PERCENTAGE_USED;
    uint8_t RESERVED1[26];
    uint64_t DATA_UNITS_READ[2];
    uint64_t DATA_UNITS_WRITTEN[2];
    uint64_t HOST_READ_COMMANDS[2];
    uint64_t HOST_WRITE_COMMANDS[2];
    uint64_t CONTROLLER_BUSY_TIME[2];
    uint64_t POWER_CYCLES[2];
    uint64_t POWER_ON_HOURS[2];
    uint64_t UNSAFE_SHUTDOWNS[2];
    uint64_t MEDIA_ERRORS[2];
    uint64_t NUM_ERROR_INFO_LOG_ENTRIES[2];
    uint8_t RESERVED2[320];
};
#pragma pack(pop)
typedef struct NVMeSMARTData NVMeSMARTData;

struct IONVMeSMARTInterface {
    void *_reserved;
    HRESULT (*QueryInterface)(void *, REFIID, LPVOID *);
    ULONG (*AddRef)(void *);
    ULONG (*Release)(void *);
    UInt16 version;
    UInt16 revision;
    IOReturn (*SMARTReadData)(void *, NVMeSMARTData *);
    IOReturn (*GetIdentifyData)(void *, void *, uint32_t);
    UInt64 reserved0;
    UInt64 reserved1;
    IOReturn (*GetLogPage)(void *, void *, uint32_t, uint32_t);
    UInt64 reserved2;
    UInt64 reserved3;
    UInt64 reserved4;
    UInt64 reserved5;
    UInt64 reserved6;
    UInt64 reserved7;
    UInt64 reserved8;
    UInt64 reserved9;
    UInt64 reserved10;
    UInt64 reserved11;
    UInt64 reserved12;
    UInt64 reserved13;
    UInt64 reserved14;
    UInt64 reserved15;
    UInt64 reserved16;
    UInt64 reserved17;
    UInt64 reserved18;
    UInt64 reserved19;
    UInt64 reserved20;
    UInt64 reserved21;
    UInt64 reserved22;
    UInt64 reserved23;
};
typedef struct IONVMeSMARTInterface IONVMeSMARTInterface;

#ifdef __cplusplus
}
#endif
