/// What the Apple Event Manager's declarations need from under them where
/// there is no Apple SDK: the availability macros and the few Core Services
/// types. On Apple platforms this header only includes the system's.
#ifndef __AEPORTABLETYPES__
#define __AEPORTABLETYPES__

#if defined(__APPLE__)
#include <os/availability.h>
#else
#include <stdint.h>
#include <CoreFoundation/CoreFoundation.h>

/// Availability on Apple's systems, which says nothing here.
#ifndef API_AVAILABLE
#define API_AVAILABLE(...)
#endif
#ifndef API_UNAVAILABLE
#define API_UNAVAILABLE(...)
#endif
#ifndef API_DEPRECATED
#define API_DEPRECATED(...)
#endif

/// A Mac OS result code.
typedef SInt16 OSErr;
/// A pointer to bytes.
typedef char *Ptr;
/// A pointer to a pointer to bytes the Memory Manager may move.
typedef Ptr *Handle;
/// A count of bytes.
typedef long Size;
/// A four-character resource type.
typedef FourCharCode ResType;
/// A value a caller hands to its own callback.
typedef void *SRefCon;

/// A Mach port's name. There are no Mach ports here: the functions that
/// give one give 0.
typedef unsigned int mach_port_t;
/// A Mach message's header, which nothing here can make.
typedef struct AEAbsentMachMessage mach_msg_header_t;
#endif

#endif
