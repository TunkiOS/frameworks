// What Sources/Variadic.m needs of <AE/AE.h> where there is no SDK under it: the types of the
// functions that build descriptors from text. Scripts/build-ae-32.sh compiles that file as C with
// this folder ahead of the framework's headers.
#ifndef AE_LINUX_VARIADIC_TYPES
#define AE_LINUX_VARIADIC_TYPES
#include <stdint.h>

typedef int16_t SInt16;
typedef int32_t SInt32;
typedef int64_t SInt64;
typedef uint32_t UInt32;
typedef SInt32 OSStatus;
typedef long Size;
typedef UInt32 FourCharCode;
typedef FourCharCode DescType;
typedef FourCharCode AEEventClass;
typedef FourCharCode AEEventID;

#pragma pack(push, 2)
/// A descriptor: the type of its data and the handle to them.
typedef struct AEDesc {
    DescType descriptorType;
    void *dataHandle;
} AEDesc;
#pragma pack(pop)
typedef AEDesc AppleEvent;

/// Where and why text that describes a descriptor couldn't be read.
typedef struct AEBuildError {
    UInt32 fError;
    UInt32 fErrorPos;
} AEBuildError;

#endif
