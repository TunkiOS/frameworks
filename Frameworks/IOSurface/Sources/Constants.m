// The constants IOSurface exports, with the values the installed library holds.
// Generated from the headers; the values were read from the installed library.
#import <IOSurface/IOSurface.h>
#import <IOSurface/IOSurfaceAPI.h>
#import <IOSurface/IOSurfaceBase.h>
#import <IOSurface/IOSurfaceObjC.h>
#import <IOSurface/IOSurfaceRef.h>
#import <IOSurface/IOSurfaceTypes.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"IOKit\"");

IOSurfacePropertyKey _Nonnull IOSurfacePropertyAllocSizeKey = @"IOSurfaceAllocSize";
IOSurfacePropertyKey _Nonnull IOSurfacePropertyKeyAllocSize = @"IOSurfaceAllocSize";
IOSurfacePropertyKey _Nonnull IOSurfacePropertyKeyBytesPerElement = @"IOSurfaceBytesPerElement";
IOSurfacePropertyKey _Nonnull IOSurfacePropertyKeyBytesPerRow = @"IOSurfaceBytesPerRow";
IOSurfacePropertyKey _Nonnull IOSurfacePropertyKeyCacheMode = @"IOSurfaceCacheMode";
IOSurfacePropertyKey _Nonnull IOSurfacePropertyKeyElementHeight = @"IOSurfaceElementHeight";
IOSurfacePropertyKey _Nonnull IOSurfacePropertyKeyElementWidth = @"IOSurfaceElementWidth";
IOSurfacePropertyKey _Nonnull IOSurfacePropertyKeyHeight = @"IOSurfaceHeight";
IOSurfacePropertyKey _Nonnull IOSurfacePropertyKeyName = @"IOSurfaceName";
IOSurfacePropertyKey _Nonnull IOSurfacePropertyKeyOffset = @"IOSurfaceOffset";
IOSurfacePropertyKey _Nonnull IOSurfacePropertyKeyPixelFormat = @"IOSurfacePixelFormat";
IOSurfacePropertyKey _Nonnull IOSurfacePropertyKeyPixelSizeCastingAllowed = @"IOSurfacePixelSizeCastingAllowed";
IOSurfacePropertyKey _Nonnull IOSurfacePropertyKeyPlaneBase = @"IOSurfacePlaneBase";
IOSurfacePropertyKey _Nonnull IOSurfacePropertyKeyPlaneBytesPerElement = @"IOSurfacePlaneBytesPerElement";
IOSurfacePropertyKey _Nonnull IOSurfacePropertyKeyPlaneBytesPerRow = @"IOSurfacePlaneBytesPerRow";
IOSurfacePropertyKey _Nonnull IOSurfacePropertyKeyPlaneElementHeight = @"IOSurfacePlaneElementHeight";
IOSurfacePropertyKey _Nonnull IOSurfacePropertyKeyPlaneElementWidth = @"IOSurfacePlaneElementWidth";
IOSurfacePropertyKey _Nonnull IOSurfacePropertyKeyPlaneHeight = @"IOSurfacePlaneHeight";
IOSurfacePropertyKey _Nonnull IOSurfacePropertyKeyPlaneInfo = @"IOSurfacePlaneInfo";
IOSurfacePropertyKey _Nonnull IOSurfacePropertyKeyPlaneOffset = @"IOSurfacePlaneOffset";
IOSurfacePropertyKey _Nonnull IOSurfacePropertyKeyPlaneSize = @"IOSurfacePlaneSize";
IOSurfacePropertyKey _Nonnull IOSurfacePropertyKeyPlaneWidth = @"IOSurfacePlaneWidth";
IOSurfacePropertyKey _Nonnull IOSurfacePropertyKeyWidth = @"IOSurfaceWidth";
const CFStringRef _Nonnull kIOSurfaceAllocSize = CFSTR("IOSurfaceAllocSize");
const CFStringRef _Nonnull kIOSurfaceBytesPerElement = CFSTR("IOSurfaceBytesPerElement");
const CFStringRef _Nonnull kIOSurfaceBytesPerRow = CFSTR("IOSurfaceBytesPerRow");
const CFStringRef _Nonnull kIOSurfaceCacheMode = CFSTR("IOSurfaceCacheMode");
const CFStringRef _Nonnull kIOSurfaceColorSpace = CFSTR("IOSurfaceColorSpace");
const CFStringRef _Nonnull kIOSurfaceContentHeadroom = CFSTR("IOSurfaceContentHeadroom");
const CFStringRef _Nonnull kIOSurfaceElementHeight = CFSTR("IOSurfaceElementHeight");
const CFStringRef _Nonnull kIOSurfaceElementWidth = CFSTR("IOSurfaceElementWidth");
const CFStringRef _Nonnull kIOSurfaceHeight = CFSTR("IOSurfaceHeight");
const CFStringRef _Nonnull kIOSurfaceICCProfile = CFSTR("IOSurfaceICCProfile");
const CFStringRef _Nonnull kIOSurfaceIsGlobal = CFSTR("IOSurfaceIsGlobal");
const CFStringRef _Nonnull kIOSurfaceName = CFSTR("IOSurfaceName");
const CFStringRef _Nonnull kIOSurfaceOffset = CFSTR("IOSurfaceOffset");
const CFStringRef _Nonnull kIOSurfacePixelFormat = CFSTR("IOSurfacePixelFormat");
const CFStringRef _Nonnull kIOSurfacePixelSizeCastingAllowed = CFSTR("IOSurfacePixelSizeCastingAllowed");
const CFStringRef _Nonnull kIOSurfacePlaneBase = CFSTR("IOSurfacePlaneBase");
const CFStringRef _Nonnull kIOSurfacePlaneBitsPerElement = CFSTR("IOSurfacePlaneBitsPerElement");
const CFStringRef _Nonnull kIOSurfacePlaneBytesPerElement = CFSTR("IOSurfacePlaneBytesPerElement");
const CFStringRef _Nonnull kIOSurfacePlaneBytesPerRow = CFSTR("IOSurfacePlaneBytesPerRow");
const CFStringRef _Nonnull kIOSurfacePlaneComponentBitDepths = CFSTR("IOSurfacePlaneComponentBitDepths");
const CFStringRef _Nonnull kIOSurfacePlaneComponentBitOffsets = CFSTR("IOSurfacePlaneComponentBitOffsets");
const CFStringRef _Nonnull kIOSurfacePlaneComponentNames = CFSTR("IOSurfacePlaneComponentNames");
const CFStringRef _Nonnull kIOSurfacePlaneComponentRanges = CFSTR("IOSurfacePlaneComponentRanges");
const CFStringRef _Nonnull kIOSurfacePlaneComponentTypes = CFSTR("IOSurfacePlaneComponentTypes");
const CFStringRef _Nonnull kIOSurfacePlaneElementHeight = CFSTR("IOSurfacePlaneElementHeight");
const CFStringRef _Nonnull kIOSurfacePlaneElementWidth = CFSTR("IOSurfacePlaneElementWidth");
const CFStringRef _Nonnull kIOSurfacePlaneHeight = CFSTR("IOSurfacePlaneHeight");
const CFStringRef _Nonnull kIOSurfacePlaneInfo = CFSTR("IOSurfacePlaneInfo");
const CFStringRef _Nonnull kIOSurfacePlaneOffset = CFSTR("IOSurfacePlaneOffset");
const CFStringRef _Nonnull kIOSurfacePlaneSize = CFSTR("IOSurfacePlaneSize");
const CFStringRef _Nonnull kIOSurfacePlaneWidth = CFSTR("IOSurfacePlaneWidth");
const CFStringRef _Nonnull kIOSurfaceSubsampling = CFSTR("IOSurfaceSubsampling");
const CFStringRef _Nonnull kIOSurfaceWidth = CFSTR("IOSurfaceWidth");
