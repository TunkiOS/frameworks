#pragma once
#include <os/availability.h>
#include <IOKit/IOTypes.h>

#define kIOMediaClass "IOMedia"
#define kIOMediaContentKey "Content"
#define kIOMediaContentHintKey "Content Hint"
#define kIOMediaEjectableKey "Ejectable"
#define kIOMediaLeafKey "Leaf"
#define kIOMediaOpenKey "Open"
#define kIOMediaPreferredBlockSizeKey "Preferred Block Size"
#define kIOMediaRemovableKey "Removable"
#define kIOMediaSizeKey "Size"
#define kIOMediaUUIDKey "UUID"
#define kIOMediaWholeKey "Whole"
#define kIOMediaWritableKey "Writable"
#define kIOMediaContentMaskKey "Content Mask"
#define kIOMediaIconKey "IOMediaIcon"
#define kIOMediaInvalidStartupDiskKey "Invalid Startup Disk"

#ifdef __cplusplus
extern "C" {
#endif

enum {
    kIOMediaAttributeEjectableMask = 1,
    kIOMediaAttributeRemovableMask = 2,
    kIOMediaAttributeReservedMask = 4294967292U
};
typedef UInt32 IOMediaAttributeMask;

#ifdef __cplusplus
}
#endif
