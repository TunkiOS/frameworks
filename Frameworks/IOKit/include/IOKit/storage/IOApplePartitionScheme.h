#pragma once
#include <os/availability.h>
#include <IOKit/IOTypes.h>

#define kIOApplePartitionSchemeClass "IOApplePartitionScheme"
#define DPISTRLEN 32

#pragma pack(push, 1)
struct dpme {
    UInt16 dpme_signature;
    UInt16 dpme_reserved_1;
    UInt32 dpme_map_entries;
    UInt32 dpme_pblock_start;
    UInt32 dpme_pblocks;
    char dpme_name[32];
    char dpme_type[32];
    UInt32 dpme_lblock_start;
    UInt32 dpme_lblocks;
    UInt32 dpme_flags;
    UInt32 dpme_boot_block;
    UInt32 dpme_boot_bytes;
    UInt32 dpme_load_addr;
    UInt32 dpme_load_addr_2;
    UInt32 dpme_goto_addr;
    UInt32 dpme_goto_addr_2;
    UInt32 dpme_checksum;
    UInt8 dpme_process_id[16];
    UInt32 dpme_reserved_2[32];
    UInt32 dpme_reserved_3[62];
};
#pragma pack(pop)
typedef struct dpme DPME;

#pragma pack(push, 1)
struct DDMap {
    UInt32 ddBlock;
    UInt16 ddSize;
    UInt16 ddType;
};
#pragma pack(pop)
typedef struct DDMap DDMap;

#pragma pack(push, 1)
struct Block0 {
    UInt16 sbSig;
    UInt16 sbBlkSize;
    UInt32 sbBlkCount;
    UInt16 sbDevType;
    UInt16 sbDevId;
    UInt32 sbDrvrData;
    UInt16 sbDrvrCount;
    DDMap sbDrvrMap[8];
    UInt8 sbReserved[430];
};
#pragma pack(pop)
typedef struct Block0 Block0;

#define BLOCK0_SIGNATURE 0x4552
#define DPME_SIGNATURE 0x504D
#define DPME_FLAGS_VALID 0x00000001
#define DPME_FLAGS_ALLOCATED 0x00000002
#define DPME_FLAGS_IN_USE 0x00000004
#define DPME_FLAGS_BOOTABLE 0x00000008
#define DPME_FLAGS_READABLE 0x00000010
#define DPME_FLAGS_WRITABLE 0x00000020
#define DPME_FLAGS_OS_PIC_CODE 0x00000040
#define DPME_FLAGS_OS_SPECIFIC_2 0x00000080
#define DPME_FLAGS_OS_SPECIFIC_1 0x00000100
#define DPME_FLAGS_RESERVED_2 0xFFFFFE00
