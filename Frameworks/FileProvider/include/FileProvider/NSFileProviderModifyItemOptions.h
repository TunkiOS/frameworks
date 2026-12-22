#pragma once
#include <os/availability.h>
#include <FileProvider/NSFileProviderDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) NSFileProviderModifyItemOptions : NSUInteger;
typedef enum NSFileProviderModifyItemOptions NSFileProviderModifyItemOptions;

enum API_AVAILABLE(macos(11.0), ios(16.0)) API_UNAVAILABLE(watchos, tvos, macCatalyst) NSFileProviderModifyItemOptions : NSUInteger {
    NSFileProviderModifyItemMayAlreadyExist = 1 << 0,
    NSFileProviderModifyItemFailOnConflict API_AVAILABLE(macos(26.0), ios(26.0)) API_UNAVAILABLE(watchos, tvos, macCatalyst) = 1 << 1,
    NSFileProviderModifyItemIsImmediateUploadRequestByPresentingApplication API_AVAILABLE(macos(26.0), ios(26.0)) API_UNAVAILABLE(watchos, tvos, macCatalyst) = 1 << 2
};
#else

enum API_AVAILABLE(macos(11.0), ios(16.0)) API_UNAVAILABLE(watchos, tvos, macCatalyst) {
    NSFileProviderModifyItemMayAlreadyExist = 1 << 0,
    NSFileProviderModifyItemFailOnConflict API_AVAILABLE(macos(26.0), ios(26.0)) API_UNAVAILABLE(watchos, tvos, macCatalyst) = 1 << 1,
    NSFileProviderModifyItemIsImmediateUploadRequestByPresentingApplication API_AVAILABLE(macos(26.0), ios(26.0)) API_UNAVAILABLE(watchos, tvos, macCatalyst) = 1 << 2
};
#endif

#ifdef __cplusplus
}
#endif
