#pragma once
#include <os/availability.h>
#include <Availability.h>

#ifdef __cplusplus
extern "C" {
#endif

enum {
    typeAppleScript = 'ascr',
    kAppleScriptSubtype = typeAppleScript,
    typeASStorage = typeAppleScript
};

enum {
    kASSelectInit = 4097,
    kASSelectSetSourceStyles = 4098,
    kASSelectGetSourceStyles = 4099,
    kASSelectGetSourceStyleNames = 4100,
    kASSelectCopySourceAttributes = 4101,
    kASSelectSetSourceAttributes = 4102
};

enum {
    kASHasOpenHandler = 'hsod'
};
extern OSAError ASInit(ComponentInstance scriptingComponent, SInt32 modeFlags, UInt32 minStackSize, UInt32 preferredStackSize, UInt32 maxStackSize, UInt32 minHeapSize, UInt32 preferredHeapSize, UInt32 maxHeapSize) API_AVAILABLE(macos(10.0));

enum {
    kASDefaultMinStackSize = 4 * 1024,
    kASDefaultPreferredStackSize = 16 * 1024,
    kASDefaultMaxStackSize = 16 * 1024,
    kASDefaultMinHeapSize = 4 * 1024,
    kASDefaultPreferredHeapSize = 16 * 1024,
    kASDefaultMaxHeapSize = 32L * 1024 * 1024
};
extern OSAError ASSetSourceStyles(ComponentInstance scriptingComponent, STHandle sourceStyles) API_DEPRECATED("No longer supported.", macos(10.0, 10.5));
extern OSAError ASGetSourceStyles(ComponentInstance scriptingComponent, STHandle *resultingSourceStyles) API_DEPRECATED("No longer supported.", macos(10.0, 10.5));
extern OSAError ASCopySourceAttributes(ComponentInstance scriptingComponent, CFArrayRef *resultingSourceAttributes) API_AVAILABLE(macos(10.5));
extern OSAError ASSetSourceAttributes(ComponentInstance scriptingComponent, CFArrayRef sourceAttributes) API_AVAILABLE(macos(10.5));
extern OSAError ASGetSourceStyleNames(ComponentInstance scriptingComponent, SInt32 modeFlags, AEDescList *resultingSourceStyleNamesList) API_AVAILABLE(macos(10.0));

enum {
    kASSourceStyleUncompiledText = 0,
    kASSourceStyleNormalText = 1,
    kASSourceStyleLanguageKeyword = 2,
    kASSourceStyleApplicationKeyword = 3,
    kASSourceStyleComment = 4,
    kASSourceStyleLiteral = 5,
    kASSourceStyleUserSymbol = 6,
    kASSourceStyleObjectSpecifier = 7,
    kASSourceStyleString = 7,
    kASSourceStyleEventName = 8,
    kASSourceStyleParameterName = 9,
    kASSourceStyleClass = 10,
    kASSourceStyleProperty = 11,
    kASSourceStyleEnumValue = 12,
    kASSourceStyleDynamicEventName = 13,
    kASSourceStyleDynamicParameterName = 14,
    kASSourceStyleDynamicClass = 15,
    kASSourceStyleDynamicProperty = 16,
    kASSourceStyleDynamicEnumValue = 17,
    kASNumberOfSourceStyles = 18
};

#ifdef __cplusplus
}
#endif
