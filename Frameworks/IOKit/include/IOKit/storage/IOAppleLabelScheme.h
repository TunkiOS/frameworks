#pragma once
#include <os/availability.h>
#include <IOKit/IOTypes.h>

#define kIOAppleLabelSchemeClass "IOAppleLabelScheme"

#pragma pack(push, 1)
struct applelabel {
    uint8_t al_boot0[416];
    uint16_t al_magic;
    uint16_t al_type;
    uint32_t al_flags;
    uint64_t al_offset;
    uint32_t al_size;
    uint32_t al_checksum;
    uint8_t al_boot1[72];
};
#pragma pack(pop)

#define AL_MAGIC 0x414C
#define AL_TYPE_DEFAULT 0x0000
#define AL_FLAG_DEFAULT 0x00000000
