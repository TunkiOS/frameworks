#pragma once
#include <os/availability.h>
#include <CoreText/SFNTTypes.h>

#ifdef __cplusplus
extern "C" {
#endif

enum {
    kFontNoPlatform = (unsigned int)(~0),
    kFontNoScript = (unsigned int)(~0),
    kFontNoLanguage = (unsigned int)(~0),
    kFontNoName = (unsigned int)(~0)
};

#ifdef __cplusplus
}
#endif
