// The constants Metal exports, with the values the installed library holds.
#import <Metal/Metal.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"IOSurface\"");

const NSErrorDomain _Nonnull MTL4CommandQueueErrorDomain = @"MTL4CommandQueueErrorDomain";
const NSErrorDomain _Nonnull MTLBinaryArchiveDomain = @"MTLBinaryArchiveDomain";
const NSErrorDomain _Nonnull MTLCaptureErrorDomain = @"MTLCaptureError";
const NSErrorUserInfoKey _Nonnull MTLCommandBufferEncoderInfoErrorKey = @"MTLCommandBufferEncoderInfoErrorKey";
const NSErrorDomain _Nonnull MTLCommandBufferErrorDomain = @"MTLCommandBufferErrorDomain";
MTLCommonCounter _Nonnull MTLCommonCounterClipperInvocations = @"ClipperInvocations";
MTLCommonCounter _Nonnull MTLCommonCounterClipperPrimitivesOut = @"ClipperPrimitivesOut";
MTLCommonCounter _Nonnull MTLCommonCounterComputeKernelInvocations = @"KernelInvocations";
MTLCommonCounter _Nonnull MTLCommonCounterFragmentCycles = @"FragmentCycles";
MTLCommonCounter _Nonnull MTLCommonCounterFragmentInvocations = @"FragmentInvocations";
MTLCommonCounter _Nonnull MTLCommonCounterFragmentsPassed = @"FragmentsPassed";
MTLCommonCounter _Nonnull MTLCommonCounterPostTessellationVertexCycles = @"PostTessellationCycles";
MTLCommonCounter _Nonnull MTLCommonCounterPostTessellationVertexInvocations = @"PostTessellationVertexInvocations";
MTLCommonCounter _Nonnull MTLCommonCounterRenderTargetWriteCycles = @"RenderTargetWriteCycles";
MTLCommonCounterSet _Nonnull MTLCommonCounterSetStageUtilization = @"stageutilization";
MTLCommonCounterSet _Nonnull MTLCommonCounterSetStatistic = @"statistic";
MTLCommonCounterSet _Nonnull MTLCommonCounterSetTimestamp = @"timestamp";
MTLCommonCounter _Nonnull MTLCommonCounterTessellationCycles = @"TessellationCycles";
MTLCommonCounter _Nonnull MTLCommonCounterTessellationInputPatches = @"TessellationInputPatches";
MTLCommonCounter _Nonnull MTLCommonCounterTimestamp = @"GPUTimestamp";
MTLCommonCounter _Nonnull MTLCommonCounterTotalCycles = @"TotalCycles";
MTLCommonCounter _Nonnull MTLCommonCounterVertexCycles = @"VertexCycles";
MTLCommonCounter _Nonnull MTLCommonCounterVertexInvocations = @"VertexInvocations";
const NSErrorDomain _Nonnull MTLCounterErrorDomain = @"MTLCounterErrorDomain";
const NSErrorDomain _Nonnull MTLDeviceErrorDomain = @"MTLDeviceErrorDomain";
#if TARGET_OS_OSX || TARGET_OS_MACCATALYST
const MTLDeviceNotificationName MTLDeviceRemovalRequestedNotification = @"MTLDeviceRemovalRequested";
const MTLDeviceNotificationName MTLDeviceWasAddedNotification = @"MTLDeviceWasAdded";
const MTLDeviceNotificationName MTLDeviceWasRemovedNotification = @"MTLDeviceWasRemoved";
#endif
const NSErrorDomain _Nonnull MTLDynamicLibraryDomain = @"MTLDynamicLibraryDomain";
const NSErrorDomain _Nonnull MTLIOErrorDomain = @"MTLIOError";
const NSErrorDomain _Nonnull MTLLibraryErrorDomain = @"MTLLibraryErrorDomain";
const NSErrorDomain _Nonnull MTLLogStateErrorDomain = @"MTLLogStateErrorDomain";
const NSErrorDomain _Nonnull MTLTensorDomain = @"MTLTensorDomain";
const NSDeviceCertification NSDeviceCertificationiPhonePerformanceGaming = 1;
const NSNotificationName NSProcessInfoPerformanceProfileDidChangeNotification = @"com.apple.system.performance_profile_changed";
const NSProcessPerformanceProfile NSProcessPerformanceProfileDefault = 0;
const NSProcessPerformanceProfile NSProcessPerformanceProfileSustained = 1;
