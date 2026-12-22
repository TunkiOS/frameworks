#pragma once
#include <os/availability.h>
#include <TargetConditionals.h>
#include <stdint.h>
#include <CoreFoundation/CoreFoundation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum {
    kINQUIRY_StandardDataHeaderSize = 5,
    kINQUIRY_MaximumDataSize = 255
};

enum {
    kINQUIRY_VENDOR_IDENTIFICATION_Length = 8,
    kINQUIRY_PRODUCT_IDENTIFICATION_Length = 16,
    kINQUIRY_PRODUCT_REVISION_LEVEL_Length = 4
};

struct SCSICmd_INQUIRY_StandardData {
    UInt8 PERIPHERAL_DEVICE_TYPE;
    UInt8 RMB;
    UInt8 VERSION;
    UInt8 RESPONSE_DATA_FORMAT;
    UInt8 ADDITIONAL_LENGTH;
    UInt8 SCCSReserved;
    UInt8 flags1;
    UInt8 flags2;
    char VENDOR_IDENTIFICATION[8];
    char PRODUCT_IDENTIFICATION[16];
    char PRODUCT_REVISION_LEVEL[4];
};
typedef struct SCSICmd_INQUIRY_StandardData SCSICmd_INQUIRY_StandardData;
typedef SCSICmd_INQUIRY_StandardData *SCSICmd_INQUIRY_StandardDataPtr;

struct SCSICmd_INQUIRY_StandardDataAll {
    UInt8 PERIPHERAL_DEVICE_TYPE;
    UInt8 RMB;
    UInt8 VERSION;
    UInt8 RESPONSE_DATA_FORMAT;
    UInt8 ADDITIONAL_LENGTH;
    UInt8 SCCSReserved;
    UInt8 flags1;
    UInt8 flags2;
    char VENDOR_IDENTIFICATION[8];
    char PRODUCT_IDENTIFICATION[16];
    char PRODUCT_REVISION_LEVEL[4];
    UInt8 VendorSpecific1[20];
    UInt8 flags3;
    UInt8 Reserved1;
    UInt16 VERSION_DESCRIPTOR[8];
    UInt8 Reserved2[22];
    UInt8 VendorSpecific2[160];
};
typedef struct SCSICmd_INQUIRY_StandardDataAll SCSICmd_INQUIRY_StandardDataAll;

enum {
    kINQUIRY_PERIPHERAL_QUALIFIER_Connected = 0,
    kINQUIRY_PERIPHERAL_QUALIFIER_SupportedButNotConnected = 32,
    kINQUIRY_PERIPHERAL_QUALIFIER_NotSupported = 96,
    kINQUIRY_PERIPHERAL_QUALIFIER_Mask = 224
};

enum {
    kINQUIRY_PERIPHERAL_TYPE_DirectAccessSBCDevice = 0,
    kINQUIRY_PERIPHERAL_TYPE_SequentialAccessSSCDevice = 1,
    kINQUIRY_PERIPHERAL_TYPE_PrinterSSCDevice = 2,
    kINQUIRY_PERIPHERAL_TYPE_ProcessorSPCDevice = 3,
    kINQUIRY_PERIPHERAL_TYPE_WriteOnceSBCDevice = 4,
    kINQUIRY_PERIPHERAL_TYPE_CDROM_MMCDevice = 5,
    kINQUIRY_PERIPHERAL_TYPE_ScannerSCSI2Device = 6,
    kINQUIRY_PERIPHERAL_TYPE_OpticalMemorySBCDevice = 7,
    kINQUIRY_PERIPHERAL_TYPE_MediumChangerSMCDevice = 8,
    kINQUIRY_PERIPHERAL_TYPE_CommunicationsSSCDevice = 9,
    kINQUIRY_PERIPHERAL_TYPE_StorageArrayControllerSCC2Device = 12,
    kINQUIRY_PERIPHERAL_TYPE_EnclosureServicesSESDevice = 13,
    kINQUIRY_PERIPHERAL_TYPE_SimplifiedDirectAccessRBCDevice = 14,
    kINQUIRY_PERIPHERAL_TYPE_OpticalCardReaderOCRWDevice = 15,
    kINQUIRY_PERIPHERAL_TYPE_ObjectBasedStorageDevice = 17,
    kINQUIRY_PERIPHERAL_TYPE_AutomationDriveInterface = 18,
    kINQUIRY_PERIPHERAL_TYPE_WellKnownLogicalUnit = 30,
    kINQUIRY_PERIPHERAL_TYPE_UnknownOrNoDeviceType = 31,
    kINQUIRY_PERIPHERAL_TYPE_Mask = 31
};

enum {
    kINQUIRY_PERIPHERAL_RMB_MediumFixed = 0,
    kINQUIRY_PERIPHERAL_RMB_MediumRemovable = 128,
    kINQUIRY_PERIPHERAL_RMB_BitMask = 128
};

enum {
    kINQUIRY_ISO_IEC_VERSION_Mask = 192,
    kINQUIRY_ECMA_VERSION_Mask = 56,
    kINQUIRY_ANSI_VERSION_NoClaimedConformance = 0,
    kINQUIRY_ANSI_VERSION_SCSI_1_Compliant = 1,
    kINQUIRY_ANSI_VERSION_SCSI_2_Compliant = 2,
    kINQUIRY_ANSI_VERSION_SCSI_SPC_Compliant = 3,
    kINQUIRY_ANSI_VERSION_SCSI_SPC_2_Compliant = 4,
    kINQUIRY_ANSI_VERSION_SCSI_SPC_3_Compliant = 5,
    kINQUIRY_ANSI_VERSION_Mask = 7
};

enum {
    kINQUIRY_Byte3_HISUP_Bit = 4,
    kINQUIRY_Byte3_NORMACA_Bit = 5,
    kINQUIRY_Byte3_AERC_Bit = 7,
    kINQUIRY_RESPONSE_DATA_FORMAT_Mask = 15,
    kINQUIRY_Byte3_HISUP_Mask = (1 << kINQUIRY_Byte3_HISUP_Bit),
    kINQUIRY_Byte3_NORMACA_Mask = (1 << kINQUIRY_Byte3_NORMACA_Bit),
    kINQUIRY_Byte3_AERC_Mask = (1 << kINQUIRY_Byte3_AERC_Bit)
};

enum {
    kINQUIRY_Byte5_SCCS_Bit = 7,
    kINQUIRY_Byte5_ACC_Bit = 6,
    kINQUIRY_Byte5_ExplicitTPGS_Bit = 5,
    kINQUIRY_Byte5_ImplicitTPGS_Bit = 4,
    kINQUIRY_Byte5_3PC_Bit = 3,
    kINQUIRY_Byte5_PROTECT_Bit = 0,
    kINQUIRY_Byte5_SCCS_Mask = (1 << kINQUIRY_Byte5_SCCS_Bit),
    kINQUIRY_Byte5_ACC_Mask = (1 << kINQUIRY_Byte5_ACC_Bit),
    kINQUIRY_Byte5_ExplicitTPGS_Mask = (1 << kINQUIRY_Byte5_ExplicitTPGS_Bit),
    kINQUIRY_Byte5_ImplicitTPGS_Mask = (1 << kINQUIRY_Byte5_ImplicitTPGS_Bit),
    kINQUIRY_Byte5_3PC_Mask = (1 << kINQUIRY_Byte5_3PC_Bit),
    kINQUIRY_Byte5_PROTECT_Mask = (1 << kINQUIRY_Byte5_PROTECT_Bit)
};

enum {
    kINQUIRY_Byte6_Offset = 6,
    kINQUIRY_Byte6_ADDR16_Bit = 0,
    kINQUIRY_Byte6_MCHNGR_Bit = 3,
    kINQUIRY_Byte6_MULTIP_Bit = 4,
    kINQUIRY_Byte6_VS_Bit = 5,
    kINQUIRY_Byte6_ENCSERV_Bit = 6,
    kINQUIRY_Byte6_BQUE_Bit = 7,
    kINQUIRY_Byte6_ADDR16_Mask = (1 << kINQUIRY_Byte6_ADDR16_Bit),
    kINQUIRY_Byte6_MCHNGR_Mask = (1 << kINQUIRY_Byte6_MCHNGR_Bit),
    kINQUIRY_Byte6_MULTIP_Mask = (1 << kINQUIRY_Byte6_MULTIP_Bit),
    kINQUIRY_Byte6_VS_Mask = (1 << kINQUIRY_Byte6_VS_Bit),
    kINQUIRY_Byte6_ENCSERV_Mask = (1 << kINQUIRY_Byte6_ENCSERV_Bit),
    kINQUIRY_Byte6_BQUE_Mask = (1 << kINQUIRY_Byte6_BQUE_Bit)
};

enum {
    kINQUIRY_Byte7_Offset = 7,
    kINQUIRY_Byte7_VS_Bit = 0,
    kINQUIRY_Byte7_CMDQUE_Bit = 1,
    kINQUIRY_Byte7_TRANDIS_Bit = 2,
    kINQUIRY_Byte7_LINKED_Bit = 3,
    kINQUIRY_Byte7_SYNC_Bit = 4,
    kINQUIRY_Byte7_WBUS16_Bit = 5,
    kINQUIRY_Byte7_RELADR_Bit = 7,
    kINQUIRY_Byte7_VS_Mask = (1 << kINQUIRY_Byte7_VS_Bit),
    kINQUIRY_Byte7_CMDQUE_Mask = (1 << kINQUIRY_Byte7_CMDQUE_Bit),
    kINQUIRY_Byte7_TRANDIS_Mask = (1 << kINQUIRY_Byte7_TRANDIS_Bit),
    kINQUIRY_Byte7_LINKED_Mask = (1 << kINQUIRY_Byte7_LINKED_Bit),
    kINQUIRY_Byte7_SYNC_Mask = (1 << kINQUIRY_Byte7_SYNC_Bit),
    kINQUIRY_Byte7_WBUS16_Mask = (1 << kINQUIRY_Byte7_WBUS16_Bit),
    kINQUIRY_Byte7_RELADR_Mask = (1 << kINQUIRY_Byte7_RELADR_Bit)
};

enum {
    kINQUIRY_Byte56_Offset = 56,
    kINQUIRY_Byte56_IUS_Bit = 0,
    kINQUIRY_Byte56_QAS_Bit = 1,
    kINQUIRY_Byte56_IUS_Mask = (1 << kINQUIRY_Byte56_IUS_Bit),
    kINQUIRY_Byte56_QAS_Mask = (1 << kINQUIRY_Byte56_QAS_Bit),
    kINQUIRY_Byte56_CLOCKING_Mask = 12,
    kINQUIRY_Byte56_CLOCKING_ONLY_ST = 0,
    kINQUIRY_Byte56_CLOCKING_ONLY_DT = 4,
    kINQUIRY_Byte56_CLOCKING_ST_AND_DT = 12
};

#define kINQUIRY_VERSION_DESCRIPTOR_MaxCount 8

enum {
    kINQUIRY_VERSION_DESCRIPTOR_SAT = 7840
};

enum {
    kINQUIRY_VERSION_DESCRIPTOR_NVME = 32896
};

#define kIOPropertySCSIPeripheralDeviceType "Peripheral Device Type"
#define kIOPropertySCSIPeripheralDeviceTypeSize 8
#define kIOPropertyTPGSInfo "TPGS Information"
#define kIOPropertyHiSup "Hierarchical LUN Support"
#define kIOPropertyTPGSInfoSize 8
#define kIOPropertySCSIVendorIdentification "Vendor Identification"
#define kIOPropertySCSIProductIdentification "Product Identification"
#define kIOPropertySCSIProductRevisionLevel "Product Revision Level"

enum {
    kINQUIRY_Page00_PageCode = 0,
    kINQUIRY_Page80_PageCode = 128,
    kINQUIRY_Page83_PageCode = 131,
    kINQUIRY_Page89_PageCode = 137,
    kINQUIRY_PageB0_PageCode = 176,
    kINQUIRY_PageB1_PageCode = 177,
    kINQUIRY_PageB2_PageCode = 178,
    kINQUIRY_PageC0_PageCode = 192,
    kINQUIRY_PageC1_PageCode = 193
};

struct SCSICmd_INQUIRY_Page00_Header {
    UInt8 PERIPHERAL_DEVICE_TYPE;
    UInt8 PAGE_CODE;
    UInt8 RESERVED;
    UInt8 PAGE_LENGTH;
};
typedef struct SCSICmd_INQUIRY_Page00_Header SCSICmd_INQUIRY_Page00_Header;

struct SCSICmd_INQUIRY_Page00_Header_SPC_16 {
    UInt8 PERIPHERAL_DEVICE_TYPE;
    UInt8 PAGE_CODE;
    UInt16 PAGE_LENGTH;
};
typedef struct SCSICmd_INQUIRY_Page00_Header_SPC_16 SCSICmd_INQUIRY_Page00_Header_SPC_16;

struct SCSICmd_INQUIRY_Page80_Header {
    UInt8 PERIPHERAL_DEVICE_TYPE;
    UInt8 PAGE_CODE;
    UInt8 RESERVED;
    UInt8 PAGE_LENGTH;
    UInt8 PRODUCT_SERIAL_NUMBER;
};
typedef struct SCSICmd_INQUIRY_Page80_Header SCSICmd_INQUIRY_Page80_Header;

struct SCSICmd_INQUIRY_Page80_Header_SPC_16 {
    UInt8 PERIPHERAL_DEVICE_TYPE;
    UInt8 PAGE_CODE;
    UInt16 PAGE_LENGTH;
    UInt8 PRODUCT_SERIAL_NUMBER;
};
typedef struct SCSICmd_INQUIRY_Page80_Header_SPC_16 SCSICmd_INQUIRY_Page80_Header_SPC_16;

#define kIOPropertySCSIINQUIRYUnitSerialNumber "INQUIRY Unit Serial Number"

struct SCSICmd_INQUIRY_Page83_Header {
    UInt8 PERIPHERAL_DEVICE_TYPE;
    UInt8 PAGE_CODE;
    UInt8 RESERVED;
    UInt8 PAGE_LENGTH;
};
typedef struct SCSICmd_INQUIRY_Page83_Header SCSICmd_INQUIRY_Page83_Header;

struct SCSICmd_INQUIRY_Page83_Header_SPC_16 {
    UInt8 PERIPHERAL_DEVICE_TYPE;
    UInt8 PAGE_CODE;
    UInt16 PAGE_LENGTH;
};
typedef struct SCSICmd_INQUIRY_Page83_Header_SPC_16 SCSICmd_INQUIRY_Page83_Header_SPC_16;

struct SCSICmd_INQUIRY_Page83_Identification_Descriptor {
    UInt8 CODE_SET;
    UInt8 IDENTIFIER_TYPE;
    UInt8 RESERVED;
    UInt8 IDENTIFIER_LENGTH;
    UInt8 IDENTIFIER;
};
typedef struct SCSICmd_INQUIRY_Page83_Identification_Descriptor SCSICmd_INQUIRY_Page83_Identification_Descriptor;

enum {
    kINQUIRY_Page83_CodeSetReserved = 0,
    kINQUIRY_Page83_CodeSetBinaryData = 1,
    kINQUIRY_Page83_CodeSetASCIIData = 2,
    kINQUIRY_Page83_CodeSetUTF8Data = 3,
    kINQUIRY_Page83_CodeSetMask = 15
};

enum {
    kINQUIRY_Page83_AssociationLogicalUnit = 0,
    kINQUIRY_Page83_AssociationDevice = kINQUIRY_Page83_AssociationLogicalUnit,
    kINQUIRY_Page83_AssociationTargetPort = 16,
    kINQUIRY_Page83_AssociationTargetDevice = 32,
    kINQUIRY_Page83_AssociationMask = 48,
    kINQUIRY_Page83_AssociationShift = 4
};

enum {
    kINQUIRY_Page83_IdentifierTypeVendorSpecific = 0,
    kINQUIRY_Page83_IdentifierTypeVendorID = 1,
    kINQUIRY_Page83_IdentifierTypeIEEE_EUI64 = 2,
    kINQUIRY_Page83_IdentifierTypeNAAIdentifier = 3,
    kINQUIRY_Page83_IdentifierTypeRelativePortIdentifier = 4,
    kINQUIRY_Page83_IdentifierTypeTargetPortGroup = 5,
    kINQUIRY_Page83_IdentifierTypeLogicalUnitGroup = 6,
    kINQUIRY_Page83_IdentifierTypeMD5LogicalUnitIdentifier = 7,
    kINQUIRY_Page83_IdentifierTypeSCSINameString = 8,
    kINQUIRY_Page83_IdentifierTypeMask = 15,
    kINQUIRY_Page83_ProtocolIdentifierValidBit = 7,
    kINQUIRY_Page83_ProtocolIdentifierValidMask = (1 << kINQUIRY_Page83_ProtocolIdentifierValidBit)
};

#define kINQUIRY_Page83_IdentifierTypeFCNameIdentifier kINQUIRY_Page83_IdentifierTypeNAAIdentifier
#define kINQUIRY_Page83_IdentifierTypeUndefined kINQUIRY_Page83_IdentifierTypeVendorSpecific

enum {
    kSCSIProtocolIdentifier_FibreChannel = 0,
    kSCSIProtocolIdentifier_ParallelSCSI = 1,
    kSCSIProtocolIdentifier_SSA = 2,
    kSCSIProtocolIdentifier_FireWire = 3,
    kSCSIProtocolIdentifier_RDMA = 4,
    kSCSIProtocolIdentifier_iSCSI = 5,
    kSCSIProtocolIdentifier_SAS = 6,
    kSCSIProtocolIdentifier_ADT = 7,
    kSCSIProtocolIdentifier_ATAPI = 8,
    kSCSIProtocolIdentifier_None = 15
};

#define kIOPropertySCSIINQUIRYDeviceIdentification "INQUIRY Device Identification"
#define kIOPropertySCSIINQUIRYDeviceIdCodeSet "Code Set"
#define kIOPropertySCSIINQUIRYDeviceIdType "Identifier Type"
#define kIOPropertySCSIINQUIRYDeviceIdAssociation "Association"
#define kIOPropertySCSIINQUIRYDeviceIdentifier "Identifier"

struct SCSICmd_INQUIRY_Page83_RelativeTargetPort_Identifier {
    UInt16 OBSOLETE;
    UInt16 RELATIVE_TARGET_PORT_IDENTIFIER;
};
typedef struct SCSICmd_INQUIRY_Page83_RelativeTargetPort_Identifier SCSICmd_INQUIRY_Page83_RelativeTargetPort_Identifier;

struct SCSICmd_INQUIRY_Page83_TargetPortGroup_Identifier {
    UInt16 RESERVED;
    UInt16 TARGET_PORT_GROUP;
};
typedef struct SCSICmd_INQUIRY_Page83_TargetPortGroup_Identifier SCSICmd_INQUIRY_Page83_TargetPortGroup_Identifier;

struct SCSICmd_INQUIRY_Page83_LogicalUnitGroup_Identifier {
    UInt16 RESERVED;
    UInt16 LOGICAL_UNIT_GROUP;
};
typedef struct SCSICmd_INQUIRY_Page83_LogicalUnitGroup_Identifier SCSICmd_INQUIRY_Page83_LogicalUnitGroup_Identifier;

struct SCSICmd_INQUIRY_Page89_Data {
    UInt8 PERIPHERAL_DEVICE_TYPE;
    UInt8 PAGE_CODE;
    UInt16 PAGE_LENGTH;
    UInt32 Reserved;
    UInt8 SAT_VENDOR_IDENTIFICATION[8];
    UInt8 SAT_PRODUCT_IDENTIFICATION[16];
    UInt8 SAT_PRODUCT_REVISION_LEVEL[4];
    UInt8 ATA_DEVICE_SIGNATURE[20];
    UInt8 COMMAND_CODE;
    UInt8 Reserved2[3];
    UInt8 IDENTIFY_DATA[512];
};
typedef struct SCSICmd_INQUIRY_Page89_Data SCSICmd_INQUIRY_Page89_Data;

#pragma pack(push, 1)
struct SCSICmd_INQUIRY_PageB0_Data {
    UInt8 PERIPHERAL_DEVICE_TYPE;
    UInt8 PAGE_CODE;
    UInt16 PAGE_LENGTH;
    UInt8 WSNZ;
    UInt8 MAXIMUM_COMPARE_AND_WRITE_LENGTH;
    UInt16 OPTIMAL_TRANSFER_LENGTH_GRANULARITY;
    UInt32 MAXIMUM_TRANSFER_LENGTH;
    UInt32 OPTIMAL_TRANSFER_LENGTH;
    UInt32 MAXIMUM_PREFETCH_LENGTH;
    UInt32 MAXIMUM_UNMAP_LBA_COUNT;
    UInt32 MAXIMUM_UNMAP_BLOCK_DESCRIPTOR_COUNT;
    UInt32 OPTIMAL_UNMAP_GRANULARITY;
    UInt32 UNMAP_GRANULARITY_ALIGNMENT;
    UInt64 MAXIMUM_WRITE_SAME_LENGTH;
    UInt32 MAXIMUM_ATOMIC_TRANSFER_LENGTH;
    UInt32 ATOMIC_ALIGNMENT;
    UInt32 ATOMIC_TRANSFER_LENGTH_GRANULARITY;
    UInt32 MAXIMUM_ATOMIC_TRANSFER_LENGTH_WITH_ATOMIC_BOUNDARY;
    UInt32 MAXIMUM_ATOMIC_BOUNDARY_SIZE;
};
#pragma pack(pop)
typedef struct SCSICmd_INQUIRY_PageB0_Data SCSICmd_INQUIRY_PageB0_Data;

struct SCSICmd_INQUIRY_PageB1_Data {
    UInt8 PERIPHERAL_DEVICE_TYPE;
    UInt8 PAGE_CODE;
    UInt8 Reserved;
    UInt8 PAGE_LENGTH;
    UInt16 MEDIUM_ROTATION_RATE;
    UInt8 Reserved2[58];
};
typedef struct SCSICmd_INQUIRY_PageB1_Data SCSICmd_INQUIRY_PageB1_Data;

enum {
    kINQUIRY_PageB1_Page_Length = 60
};

#pragma pack(push, 1)
struct SCSICmd_INQUIRY_PageB2_Data {
    UInt8 PERIPHERAL_DEVICE_TYPE;
    UInt8 PAGE_CODE;
    UInt16 PAGE_LENGTH;
    UInt8 THRESHOLD_EXPONENT;
    UInt8 LBP_FLAGS;
    UInt8 MINIMUM_PERCENTAGE;
    UInt8 THRESHOLD_PERCENTAGE;
};
#pragma pack(pop)
typedef struct SCSICmd_INQUIRY_PageB2_Data SCSICmd_INQUIRY_PageB2_Data;

struct SCSICmd_INQUIRY_PageB2_Provisioning_Group_Descriptor {
    UInt8 DESIGNATION_DESCRIPTOR[20];
    UInt8 RESERVED[18];
};
typedef struct SCSICmd_INQUIRY_PageB2_Provisioning_Group_Descriptor SCSICmd_INQUIRY_PageB2_Provisioning_Group_Descriptor;

enum {
    kC0DataMaxStringLen = 32
};

enum {
    kINQUIRY_PageC0_Features_HasSEP_LUN = (1 << 3)
};

struct SCSICmd_INQUIRY_PageCx_Header {
    UInt8 PERIPHERAL_DEVICE_TYPE;
    UInt8 PAGE_CODE;
    UInt8 RESERVED;
    UInt8 PAGE_LENGTH;
};
typedef struct SCSICmd_INQUIRY_PageCx_Header SCSICmd_INQUIRY_PAGECx_Header;

#pragma pack(push, 1)
struct SCSICmd_INQUIRY_PageC0_Data {
    SCSICmd_INQUIRY_PAGECx_Header fHeader;
    UInt8 fTdmPageVersion;
    UInt8 fTdmProtocolVersion;
    UInt8 fReserved1;
    UInt8 fReserved2;
    UInt8 fMacModelId[32];
    UInt8 fSerialNumber[32];
    UInt32 fMaxReadSize;
    UInt32 fMaxWriteSize;
    UInt32 fNativeBlockSize;
    UInt32 fPreferredIOSize;
    UInt64 fFeatures;
    UInt64 fWorkArounds;
    UInt16 fEncryptionType;
    UInt8 fReserved3[2];
    UInt64 fInstalledRAMSize;
};
#pragma pack(pop)
typedef struct SCSICmd_INQUIRY_PageC0_Data SCSICmd_INQUIRY_PageC0_Data;

#pragma pack(push, 1)
struct SCSICmd_INQUIRY_PageC1_Data {
    SCSICmd_INQUIRY_PAGECx_Header fHeader;
    UInt8 fTdmPowerRequirementsPageVersion;
    UInt8 fReserved1;
    UInt16 fReserved2;
    UInt32 fPowerRequired;
};
#pragma pack(pop)
typedef struct SCSICmd_INQUIRY_PageC1_Data SCSICmd_INQUIRY_PageC1_Data;

#define kIOPropertySATVendorIdentification "SAT Vendor Identification"
#define kIOPropertySATProductIdentification "SAT Product Identification"
#define kIOPropertySATProductRevisonLevel "SAT Product Revision Level"

#ifdef __cplusplus
}
#endif
