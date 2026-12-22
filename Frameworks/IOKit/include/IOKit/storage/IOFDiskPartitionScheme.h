#pragma once
#include <os/availability.h>
#include <IOKit/IOTypes.h>

#define kIOFDiskPartitionSchemeClass "IOFDiskPartitionScheme"
#define DISK_BOOTSZ 446
#define DISK_NPART 4

#pragma pack(push, 1)
struct fdisk_part {
    UInt8 bootid;
    UInt8 beghead;
    UInt8 begsect;
    UInt8 begcyl;
    UInt8 systid;
    UInt8 endhead;
    UInt8 endsect;
    UInt8 endcyl;
    UInt32 relsect;
    UInt32 numsect;
};
#pragma pack(pop)

#pragma pack(push, 1)
struct disk_blk0 {
    UInt8 bootcode[446];
    struct fdisk_part parts[4];
    UInt16 signature;
};
#pragma pack(pop)

#define DISK_SIGNATURE 0xAA55
#define FDISK_PARTITION_TYPE_01 "DOS_FAT_12"
#define FDISK_PARTITION_TYPE_04 "DOS_FAT_16_S"
#define FDISK_PARTITION_TYPE_06 "DOS_FAT_16"
#define FDISK_PARTITION_TYPE_07 "Windows_NTFS"
#define FDISK_PARTITION_TYPE_0B "DOS_FAT_32"
#define FDISK_PARTITION_TYPE_0C "Windows_FAT_32"
#define FDISK_PARTITION_TYPE_0E "Windows_FAT_16"
#define FDISK_PARTITION_TYPE_42 "Windows_LDM"
#define FDISK_PARTITION_TYPE_82 "Linux_Swap"
#define FDISK_PARTITION_TYPE_83 "Linux"
#define FDISK_PARTITION_TYPE_8E "Linux_LVM"
#define FDISK_PARTITION_TYPE_A5 "FreeBSD"
#define FDISK_PARTITION_TYPE_A6 "OpenBSD"
#define FDISK_PARTITION_TYPE_A7 "Apple_Rhapsody_UFS"
#define FDISK_PARTITION_TYPE_A8 "Apple_UFS"
#define FDISK_PARTITION_TYPE_A9 "NetBSD"
#define FDISK_PARTITION_TYPE_AB "Apple_Boot"
#define FDISK_PARTITION_TYPE_AE "Apple_Encrypted"
#define FDISK_PARTITION_TYPE_AF "Apple_HFS"
#define FDISK_PARTITION_TYPE_FD "Linux_RAID"
