// The C functions. A reference is an object of the class.
#import "Internal.h"

static IOSFXSurface *Of(IOSurfaceRef buffer) { return IOSFXSurfaceOf((__bridge IOSurface *)buffer); }
static IOSFXLayout *Layout(IOSurfaceRef buffer) { return Of(buffer).layout; }
static IOSurfaceRef Created(IOSFXSurface *surface) { return (IOSurfaceRef)CFBridgingRetain(IOSFXObjectFor(surface)); }

CFTypeID IOSurfaceGetTypeID(void) { return IOSFXTypeID; }

// Making and finding surfaces.

IOSurfaceRef IOSurfaceCreate(CFDictionaryRef properties) {
    return properties ? Created([IOSFXSurface surfaceWithProperties:(__bridge NSDictionary *)properties]) : NULL;
}
IOSurfaceRef IOSurfaceLookup(IOSurfaceID csid) { return Created([IOSFXSurface surfaceWithID:csid]); }
IOSurfaceRef IOSurfaceLookupFromMachPort(mach_port_t port) { return Created([IOSFXSurface surfaceForPort:port]); }
IOSurfaceRef IOSurfaceLookupFromXPCObject(xpc_object_t xobj) { return xobj ? Created([IOSFXSurface surfaceForXPCObject:xobj]) : NULL; }
mach_port_t IOSurfaceCreateMachPort(IOSurfaceRef buffer) { return [Of(buffer) makePort]; }
xpc_object_t IOSurfaceCreateXPCObject(IOSurfaceRef aSurface) { return [Of(aSurface) makeXPCObject]; }
IOSurfaceID IOSurfaceGetID(IOSurfaceRef buffer) { return Of(buffer).number; }

// Its contents.

kern_return_t IOSurfaceLock(IOSurfaceRef buffer, IOSurfaceLockOptions options, uint32_t *seed) { return [Of(buffer) lock:options seed:seed]; }
kern_return_t IOSurfaceUnlock(IOSurfaceRef buffer, IOSurfaceLockOptions options, uint32_t *seed) { return [Of(buffer) unlock:options seed:seed]; }
uint32_t IOSurfaceGetSeed(IOSurfaceRef buffer) { return Of(buffer).seed; }
void *IOSurfaceGetBaseAddress(IOSurfaceRef buffer) { return Of(buffer).base + Layout(buffer).offset; }

// The surface as a whole.

size_t IOSurfaceGetAllocSize(IOSurfaceRef buffer) { return Layout(buffer).allocationSize; }
size_t IOSurfaceGetWidth(IOSurfaceRef buffer) { return Layout(buffer).width; }
size_t IOSurfaceGetHeight(IOSurfaceRef buffer) { return Layout(buffer).height; }
size_t IOSurfaceGetBytesPerElement(IOSurfaceRef buffer) { return Layout(buffer).bytesPerElement; }
size_t IOSurfaceGetBytesPerRow(IOSurfaceRef buffer) { return Layout(buffer).bytesPerRow; }
size_t IOSurfaceGetElementWidth(IOSurfaceRef buffer) { return Layout(buffer).elementWidth; }
size_t IOSurfaceGetElementHeight(IOSurfaceRef buffer) { return Layout(buffer).elementHeight; }
OSType IOSurfaceGetPixelFormat(IOSurfaceRef buffer) { return Layout(buffer).pixelFormat; }
IOSurfaceSubsampling IOSurfaceGetSubsampling(IOSurfaceRef buffer) { return (IOSurfaceSubsampling)Layout(buffer).subsampling; }
Boolean IOSurfaceAllowsPixelSizeCasting(IOSurfaceRef buffer) { return Layout(buffer).allowsPixelSizeCasting; }

// Its planes and their components. All of these answer 0 for a plane or a component that isn't there.

size_t IOSurfaceGetPlaneCount(IOSurfaceRef buffer) { return Layout(buffer).planeCount; }
size_t IOSurfaceGetWidthOfPlane(IOSurfaceRef buffer, size_t planeIndex) { return [Layout(buffer) widthOfPlane:planeIndex]; }
size_t IOSurfaceGetHeightOfPlane(IOSurfaceRef buffer, size_t planeIndex) { return [Layout(buffer) heightOfPlane:planeIndex]; }
size_t IOSurfaceGetBytesPerElementOfPlane(IOSurfaceRef buffer, size_t planeIndex) { return [Layout(buffer) bytesPerElementOfPlane:planeIndex]; }
size_t IOSurfaceGetBytesPerRowOfPlane(IOSurfaceRef buffer, size_t planeIndex) { return [Layout(buffer) bytesPerRowOfPlane:planeIndex]; }
size_t IOSurfaceGetElementWidthOfPlane(IOSurfaceRef buffer, size_t planeIndex) { return [Layout(buffer) elementWidthOfPlane:planeIndex]; }
size_t IOSurfaceGetElementHeightOfPlane(IOSurfaceRef buffer, size_t planeIndex) { return [Layout(buffer) elementHeightOfPlane:planeIndex]; }
void *IOSurfaceGetBaseAddressOfPlane(IOSurfaceRef buffer, size_t planeIndex) {
    NSInteger offset = [Layout(buffer) offsetOfPlane:planeIndex];
    return offset < 0 ? NULL : Of(buffer).base + offset;
}
size_t IOSurfaceGetNumberOfComponentsOfPlane(IOSurfaceRef buffer, size_t planeIndex) { return [Layout(buffer) componentsOfPlane:planeIndex]; }
IOSurfaceComponentName IOSurfaceGetNameOfComponentOfPlane(IOSurfaceRef buffer, size_t planeIndex, size_t componentIndex) {
    return (IOSurfaceComponentName)[Layout(buffer) nameOfComponent:componentIndex plane:planeIndex];
}
IOSurfaceComponentType IOSurfaceGetTypeOfComponentOfPlane(IOSurfaceRef buffer, size_t planeIndex, size_t componentIndex) {
    return (IOSurfaceComponentType)[Layout(buffer) typeOfComponent:componentIndex plane:planeIndex];
}
IOSurfaceComponentRange IOSurfaceGetRangeOfComponentOfPlane(IOSurfaceRef buffer, size_t planeIndex, size_t componentIndex) {
    return (IOSurfaceComponentRange)[Layout(buffer) rangeOfComponent:componentIndex plane:planeIndex];
}
size_t IOSurfaceGetBitDepthOfComponentOfPlane(IOSurfaceRef buffer, size_t planeIndex, size_t componentIndex) {
    return [Layout(buffer) bitDepthOfComponent:componentIndex plane:planeIndex];
}
size_t IOSurfaceGetBitOffsetOfComponentOfPlane(IOSurfaceRef buffer, size_t planeIndex, size_t componentIndex) {
    return [Layout(buffer) bitOffsetOfComponent:componentIndex plane:planeIndex];
}

// Values that are attached to it.

void IOSurfaceSetValue(IOSurfaceRef buffer, CFStringRef key, CFTypeRef value) { [Of(buffer) setValue:(__bridge id)value forName:(__bridge NSString *)key]; }
CFTypeRef IOSurfaceCopyValue(IOSurfaceRef buffer, CFStringRef key) { return CFBridgingRetain([Of(buffer) valueForName:(__bridge NSString *)key]); }
void IOSurfaceRemoveValue(IOSurfaceRef buffer, CFStringRef key) { [Of(buffer) setValue:nil forName:(__bridge NSString *)key]; }
void IOSurfaceSetValues(IOSurfaceRef buffer, CFDictionaryRef keysAndValues) { [Of(buffer) addValues:(__bridge NSDictionary *)keysAndValues]; }
CFDictionaryRef IOSurfaceCopyAllValues(IOSurfaceRef buffer) { return CFBridgingRetain([Of(buffer) allValues]); }
void IOSurfaceRemoveAllValues(IOSurfaceRef buffer) { [Of(buffer) removeAllValues]; }

// Who uses it.

void IOSurfaceIncrementUseCount(IOSurfaceRef buffer) { [Of(buffer) use]; }
void IOSurfaceDecrementUseCount(IOSurfaceRef buffer) { [Of(buffer) endUse]; }
int32_t IOSurfaceGetUseCount(IOSurfaceRef buffer) { return Of(buffer).localUseCount; }
Boolean IOSurfaceIsInUse(IOSurfaceRef buffer) { return Of(buffer).inUse; }
kern_return_t IOSurfaceSetPurgeable(IOSurfaceRef buffer, uint32_t newState, uint32_t *oldState) { return [Of(buffer) setPurgeable:newState old:oldState]; }
// Memory is always counted as that of the program that made it, which can't be changed.
kern_return_t IOSurfaceSetOwnershipIdentity(IOSurfaceRef buffer, task_id_token_t task_id_token, int newLedgerTag, uint32_t newLedgerOptions) {
    return kIOReturnBadArgument;
}

// What values properties can have.

size_t IOSurfaceGetPropertyMaximum(CFStringRef property) { return [IOSFXLayout maximumOf:(__bridge NSString *)property]; }
size_t IOSurfaceGetPropertyAlignment(CFStringRef property) { return [IOSFXLayout alignmentOf:(__bridge NSString *)property pageSize:vm_page_size]; }
size_t IOSurfaceAlignProperty(CFStringRef property, size_t value) {
    return [IOSFXLayout align:value for:(__bridge NSString *)property pageSize:vm_page_size];
}
