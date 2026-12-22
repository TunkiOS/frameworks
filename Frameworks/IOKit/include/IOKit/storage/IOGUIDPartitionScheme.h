#pragma once
#include <os/availability.h>
#include <IOKit/IOTypes.h>

#define kIOGUIDPartitionSchemeClass "IOGUIDPartitionScheme"

#include <uuid/uuid.h>

#pragma pack(push, 1)
struct gpt_hdr {
    uint8_t hdr_sig[8];
    uint32_t hdr_revision;
    uint32_t hdr_size;
    uint32_t hdr_crc_self;
    uint32_t __reserved;
    uint64_t hdr_lba_self;
    uint64_t hdr_lba_alt;
    uint64_t hdr_lba_start;
    uint64_t hdr_lba_end;
    uuid_t hdr_uuid;
    uint64_t hdr_lba_table;
    uint32_t hdr_entries;
    uint32_t hdr_entsz;
    uint32_t hdr_crc_table;
    uint32_t padding;
};
#pragma pack(pop)

#define GPT_ENT_NAME_CODE_UNITS 36

#pragma pack(push, 1)
struct gpt_ent {
    uuid_t ent_type;
    uuid_t ent_uuid;
    uint64_t ent_lba_start;
    uint64_t ent_lba_end;
    uint64_t ent_attr;
    uint16_t ent_name[36];
};
#pragma pack(pop)

#define GPT_HDR_SIG "EFI PART"
#define GPT_HDR_REVISION 0x00010000
#define GPT_ENT_ATTR_PLATFORM 0x00000001
#define kIOGUIDPartitionSchemeUUIDKey "UUID"
#define kIOMediaGPTPartitionAttributesKey "GPT Attributes"
