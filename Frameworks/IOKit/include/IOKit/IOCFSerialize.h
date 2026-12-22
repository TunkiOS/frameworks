#pragma once
#include <os/availability.h>
#include <CoreFoundation/CFBase.h>
#include <CoreFoundation/CFData.h>

#ifdef __cplusplus
extern "C" {
#endif

enum {
    kIOCFSerializeToBinary = 1
};
__attribute__((cf_returns_retained)) CFDataRef IOCFSerialize(CFTypeRef object, CFOptionFlags options);

#ifdef __cplusplus
}
#endif
