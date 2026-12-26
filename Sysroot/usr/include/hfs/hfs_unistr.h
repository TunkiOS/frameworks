/* A name as HFS Plus has it: its length, then that many UTF-16 units. See
 * Apple's Technical Note TN1150. */
#ifndef _SYSROOT_HFS_HFS_UNISTR_H
#define _SYSROOT_HFS_HFS_UNISTR_H

#include <sys/types.h>

struct HFSUniStr255 {
    u_int16_t length;
    u_int16_t unicode[255];
} __attribute__((__aligned__(2), __packed__));
typedef struct HFSUniStr255 HFSUniStr255;
typedef const HFSUniStr255 *ConstHFSUniStr255Param;

#endif
