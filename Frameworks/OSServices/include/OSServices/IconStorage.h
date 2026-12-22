#pragma once
#include <os/availability.h>
#include <Availability.h>

#ifdef __cplusplus
extern "C" {
#endif

enum {
    kIconServices16PixelDataARGB = 'ic04',
    kIconServices32PixelDataARGB = 'ic05',
    kIconServices48PixelDataARGB = 'ic06',
    kIconServices128PixelDataARGB = 'ic07'
};

enum {
    kIconServices256PixelDataARGB = 'ic08',
    kIconServices512PixelDataARGB = 'ic09',
    kIconServices1024PixelDataARGB = 'ic10',
    kThumbnail32BitData = 'it32',
    kThumbnail8BitMask = 't8mk'
};

enum {
    kHuge1BitMask = 'ich#',
    kHuge4BitData = 'ich4',
    kHuge8BitData = 'ich8',
    kHuge32BitData = 'ih32',
    kHuge8BitMask = 'h8mk'
};

enum {
    kLarge1BitMask = 'ICN#',
    kLarge4BitData = 'icl4',
    kLarge8BitData = 'icl8',
    kLarge32BitData = 'il32',
    kLarge8BitMask = 'l8mk',
    kSmall1BitMask = 'ics#',
    kSmall4BitData = 'ics4',
    kSmall8BitData = 'ics8',
    kSmall32BitData = 'is32',
    kSmall8BitMask = 's8mk',
    kMini1BitMask = 'icm#',
    kMini4BitData = 'icm4',
    kMini8BitData = 'icm8'
};

enum {
    large1BitMask = kLarge1BitMask,
    large4BitData = kLarge4BitData,
    large8BitData = kLarge8BitData,
    small1BitMask = kSmall1BitMask,
    small4BitData = kSmall4BitData,
    small8BitData = kSmall8BitData,
    mini1BitMask = kMini1BitMask,
    mini4BitData = kMini4BitData,
    mini8BitData = kMini8BitData
};

enum {
    kIconFamilyType = 'icns'
};

#pragma pack(push, 2)
struct IconFamilyElement {
    OSType elementType;
    SInt32 elementSize;
    unsigned char elementData[1];
};
#pragma pack(pop)
typedef struct IconFamilyElement IconFamilyElement;

#pragma pack(push, 2)
struct IconFamilyResource {
    OSType resourceType;
    SInt32 resourceSize;
    IconFamilyElement elements[1];
};
#pragma pack(pop)
typedef struct IconFamilyResource IconFamilyResource;
typedef IconFamilyResource *IconFamilyPtr;
typedef IconFamilyPtr *IconFamilyHandle;

enum {
    kTileIconVariant = 'tile',
    kRolloverIconVariant = 'over',
    kDropIconVariant = 'drop',
    kOpenIconVariant = 'open',
    kOpenDropIconVariant = 'odrp'
};

#ifdef __cplusplus
}
#endif
