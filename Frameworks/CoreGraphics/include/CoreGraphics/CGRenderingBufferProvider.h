#pragma once
#include <CoreGraphics/CGBase.h>

CF_IMPLICIT_BRIDGING_ENABLED

/// The memory that an adaptive bitmap context draws into.
typedef struct CF_BRIDGED_TYPE(id) CGRenderingBufferProvider *CGRenderingBufferProviderRef API_AVAILABLE(macos(26.0), ios(26.0));

#if defined(__BLOCKS__)
/// Makes a provider from blocks that give the memory, take it back, and free what they work on.
CG_EXTERN CGRenderingBufferProviderRef _Nullable CGRenderingBufferProviderCreate(void * _Nullable info, size_t size,
    void * _Nullable (^ _Nonnull lockPointer)(void * _Nullable info),
    void (^ _Nullable unlockPointer)(void * _Nullable info, void * _Nonnull pointer),
    void (^ _Nullable releaseInfo)(void * _Nullable info))
    CF_REFINED_FOR_SWIFT API_AVAILABLE(macos(26.0), ios(26.0));
#endif

CF_IMPLICIT_BRIDGING_DISABLED
