// Placeholder bodies for what CoreVideo declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <CoreVideo/CoreVideo.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"ApplicationServices\"");
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");
__asm__(".linker_option \"-framework\", \"CoreGraphics\"");
__asm__(".linker_option \"-framework\", \"IOSurface\"");
__asm__(".linker_option \"-framework\", \"Metal\"");
__asm__(".linker_option \"-framework\", \"OpenGL\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "CoreVideo: %s is not implemented\n", name);
    abort();
}

CFTypeRef CVBufferCopyAttachment(CVBufferRef _Nonnull buffer, CFStringRef _Nonnull key, CVAttachmentMode * _Nullable attachmentMode) { Stop(__func__); }
CFDictionaryRef _Nullable CVBufferCopyAttachments(CVBufferRef _Nonnull buffer, CVAttachmentMode attachmentMode) { Stop(__func__); }
CFTypeRef _Nullable CVBufferGetAttachment(CVBufferRef _Nonnull buffer, CFStringRef _Nonnull key, CVAttachmentMode * _Nullable attachmentMode) { Stop(__func__); }
CFDictionaryRef _Nullable CVBufferGetAttachments(CVBufferRef _Nonnull buffer, CVAttachmentMode attachmentMode) { Stop(__func__); }
Boolean CVBufferHasAttachment(CVBufferRef _Nonnull buffer, CFStringRef _Nonnull key) { Stop(__func__); }
void CVBufferPropagateAttachments(CVBufferRef _Nonnull sourceBuffer, CVBufferRef _Nonnull destinationBuffer) { Stop(__func__); }
void CVBufferRelease(CVBufferRef _Nullable buffer) { Stop(__func__); }
void CVBufferRemoveAllAttachments(CVBufferRef _Nonnull buffer) { Stop(__func__); }
void CVBufferRemoveAttachment(CVBufferRef _Nonnull buffer, CFStringRef _Nonnull key) { Stop(__func__); }
CVBufferRef _Nullable CVBufferRetain(CVBufferRef _Nullable buffer) { Stop(__func__); }
void CVBufferSetAttachment(CVBufferRef _Nonnull buffer, CFStringRef _Nonnull key, CFTypeRef _Nonnull value, CVAttachmentMode attachmentMode) { Stop(__func__); }
void CVBufferSetAttachments(CVBufferRef _Nonnull buffer, CFDictionaryRef _Nonnull theAttachments, CVAttachmentMode attachmentMode) { Stop(__func__); }
int CVColorPrimariesGetIntegerCodePointForString(CFStringRef _Nullable colorPrimariesString) { Stop(__func__); }
CFStringRef _Nullable CVColorPrimariesGetStringForIntegerCodePoint(int colorPrimariesCodePoint) { Stop(__func__); }
CVReturn CVDisplayLinkCreateWithActiveCGDisplays(CVDisplayLinkRef _Nullable * _Nonnull displayLinkOut) { Stop(__func__); }
CVReturn CVDisplayLinkCreateWithCGDisplay(CGDirectDisplayID displayID, CVDisplayLinkRef _Nullable * _Nonnull displayLinkOut) { Stop(__func__); }
CVReturn CVDisplayLinkCreateWithCGDisplays(CGDirectDisplayID * _Nonnull displayArray, CFIndex count, CVDisplayLinkRef _Nullable * _Nonnull displayLinkOut) { Stop(__func__); }
CVReturn CVDisplayLinkCreateWithOpenGLDisplayMask(CGOpenGLDisplayMask mask, CVDisplayLinkRef _Nullable * _Nonnull displayLinkOut) { Stop(__func__); }
double CVDisplayLinkGetActualOutputVideoRefreshPeriod(CVDisplayLinkRef _Nonnull displayLink) { Stop(__func__); }
CGDirectDisplayID CVDisplayLinkGetCurrentCGDisplay(CVDisplayLinkRef _Nonnull displayLink) { Stop(__func__); }
CVReturn CVDisplayLinkGetCurrentTime(CVDisplayLinkRef _Nonnull displayLink, CVTimeStamp * _Nonnull outTime) { Stop(__func__); }
CVTime CVDisplayLinkGetNominalOutputVideoRefreshPeriod(CVDisplayLinkRef _Nonnull displayLink) { Stop(__func__); }
CVTime CVDisplayLinkGetOutputVideoLatency(CVDisplayLinkRef _Nonnull displayLink) { Stop(__func__); }
CFTypeID CVDisplayLinkGetTypeID(void) { Stop(__func__); }
Boolean CVDisplayLinkIsRunning(CVDisplayLinkRef _Nonnull displayLink) { Stop(__func__); }
void CVDisplayLinkRelease(CVDisplayLinkRef _Nullable displayLink) { Stop(__func__); }
CVDisplayLinkRef _Nullable CVDisplayLinkRetain(CVDisplayLinkRef _Nullable displayLink) { Stop(__func__); }
CVReturn CVDisplayLinkSetCurrentCGDisplay(CVDisplayLinkRef _Nonnull displayLink, CGDirectDisplayID displayID) { Stop(__func__); }
CVReturn CVDisplayLinkSetCurrentCGDisplayFromOpenGLContext(CVDisplayLinkRef _Nonnull displayLink, CGLContextObj _Nonnull cglContext, CGLPixelFormatObj _Nonnull cglPixelFormat) { Stop(__func__); }
CVReturn CVDisplayLinkSetOutputCallback(CVDisplayLinkRef _Nonnull displayLink, CVDisplayLinkOutputCallback _Nullable callback, void * _Nullable userInfo) { Stop(__func__); }
CVReturn CVDisplayLinkSetOutputHandler(CVDisplayLinkRef _Nonnull displayLink, CVDisplayLinkOutputHandler _Nonnull handler) { Stop(__func__); }
CVReturn CVDisplayLinkStart(CVDisplayLinkRef _Nonnull displayLink) { Stop(__func__); }
CVReturn CVDisplayLinkStop(CVDisplayLinkRef _Nonnull displayLink) { Stop(__func__); }
CVReturn CVDisplayLinkTranslateTime(CVDisplayLinkRef _Nonnull displayLink, const CVTimeStamp * _Nonnull inTime, CVTimeStamp * _Nonnull outTime) { Stop(__func__); }
uint64_t CVGetCurrentHostTime(void) { Stop(__func__); }
double CVGetHostClockFrequency(void) { Stop(__func__); }
uint32_t CVGetHostClockMinimumTimeDelta(void) { Stop(__func__); }
CGColorSpaceRef _Nullable CVImageBufferCreateColorSpaceFromAttachments(CFDictionaryRef _Nonnull attachments) { Stop(__func__); }
CGRect CVImageBufferGetCleanRect(CVImageBufferRef _Nonnull imageBuffer) { Stop(__func__); }
CGColorSpaceRef _Nullable CVImageBufferGetColorSpace(CVImageBufferRef _Nonnull imageBuffer) { Stop(__func__); }
CGSize CVImageBufferGetDisplaySize(CVImageBufferRef _Nonnull imageBuffer) { Stop(__func__); }
CGSize CVImageBufferGetEncodedSize(CVImageBufferRef _Nonnull imageBuffer) { Stop(__func__); }
Boolean CVImageBufferIsFlipped(CVImageBufferRef _Nonnull imageBuffer) { Stop(__func__); }
Boolean CVIsCompressedPixelFormatAvailable(OSType pixelFormatType) { Stop(__func__); }
CVReturn CVMetalBufferCacheCreate(CFAllocatorRef _Nullable allocator, CFDictionaryRef _Nullable cacheAttributes, id<MTLDevice> _Nonnull metalDevice, CVMetalBufferCacheRef _Nullable * _Nonnull cacheOut) { Stop(__func__); }
CVReturn CVMetalBufferCacheCreateBufferFromImage(CFAllocatorRef _Nullable allocator, CVMetalBufferCacheRef _Nonnull bufferCache, CVImageBufferRef _Nonnull imageBuffer, CVMetalBufferRef _Nullable * _Nonnull bufferOut) { Stop(__func__); }
void CVMetalBufferCacheFlush(CVMetalBufferCacheRef _Nonnull bufferCache, CVOptionFlags options) { Stop(__func__); }
CFTypeID CVMetalBufferCacheGetTypeID(void) { Stop(__func__); }
id<MTLBuffer> _Nullable CVMetalBufferGetBuffer(CVMetalBufferRef _Nonnull buffer) { Stop(__func__); }
CFTypeID CVMetalBufferGetTypeID(void) { Stop(__func__); }
CVReturn CVMetalTextureCacheCreate(CFAllocatorRef _Nullable allocator, CFDictionaryRef _Nullable cacheAttributes, id<MTLDevice> _Nonnull metalDevice, CFDictionaryRef _Nullable textureAttributes, CVMetalTextureCacheRef _Nullable * _Nonnull cacheOut) { Stop(__func__); }
CVReturn CVMetalTextureCacheCreateTextureFromImage(CFAllocatorRef _Nullable allocator, CVMetalTextureCacheRef _Nonnull textureCache, CVImageBufferRef _Nonnull sourceImage, CFDictionaryRef _Nullable textureAttributes, MTLPixelFormat pixelFormat, size_t width, size_t height, size_t planeIndex, CVMetalTextureRef _Nullable * _Nonnull textureOut) { Stop(__func__); }
void CVMetalTextureCacheFlush(CVMetalTextureCacheRef _Nonnull textureCache, CVOptionFlags options) { Stop(__func__); }
CFTypeID CVMetalTextureCacheGetTypeID(void) { Stop(__func__); }
void CVMetalTextureGetCleanTexCoords(CVMetalTextureRef _Nonnull image, float lowerLeft[_Nonnull 2], float lowerRight[_Nonnull 2], float upperRight[_Nonnull 2], float upperLeft[_Nonnull 2]) { Stop(__func__); }
id<MTLTexture> _Nullable CVMetalTextureGetTexture(CVMetalTextureRef _Nonnull image) { Stop(__func__); }
CFTypeID CVMetalTextureGetTypeID(void) { Stop(__func__); }
Boolean CVMetalTextureIsFlipped(CVMetalTextureRef _Nonnull image) { Stop(__func__); }
CVReturn CVOpenGLBufferAttach(CVOpenGLBufferRef _Nonnull openGLBuffer, CGLContextObj _Nonnull cglContext, GLenum face, GLint level, GLint screen) { Stop(__func__); }
CVReturn CVOpenGLBufferCreate(CFAllocatorRef _Nullable allocator, size_t width, size_t height, CFDictionaryRef _Nullable attributes, CVOpenGLBufferRef _Nullable * _Nonnull bufferOut) { Stop(__func__); }
CFDictionaryRef _Nullable CVOpenGLBufferGetAttributes(CVOpenGLBufferRef _Nonnull openGLBuffer) { Stop(__func__); }
CFTypeID CVOpenGLBufferGetTypeID(void) { Stop(__func__); }
CVReturn CVOpenGLBufferPoolCreate(CFAllocatorRef _Nullable allocator, CFDictionaryRef _Nullable poolAttributes, CFDictionaryRef _Nullable openGLBufferAttributes, CVOpenGLBufferPoolRef _Nullable * _Nonnull poolOut) { Stop(__func__); }
CVReturn CVOpenGLBufferPoolCreateOpenGLBuffer(CFAllocatorRef _Nullable allocator, CVOpenGLBufferPoolRef _Nonnull openGLBufferPool, CVOpenGLBufferRef _Nullable * _Nonnull openGLBufferOut) { Stop(__func__); }
CFDictionaryRef _Nullable CVOpenGLBufferPoolGetAttributes(CVOpenGLBufferPoolRef _Nonnull pool) { Stop(__func__); }
CFDictionaryRef _Nullable CVOpenGLBufferPoolGetOpenGLBufferAttributes(CVOpenGLBufferPoolRef _Nonnull pool) { Stop(__func__); }
CFTypeID CVOpenGLBufferPoolGetTypeID(void) { Stop(__func__); }
void CVOpenGLBufferPoolRelease(CVOpenGLBufferPoolRef _Nullable openGLBufferPool) { Stop(__func__); }
CVOpenGLBufferPoolRef _Nullable CVOpenGLBufferPoolRetain(CVOpenGLBufferPoolRef _Nullable openGLBufferPool) { Stop(__func__); }
void CVOpenGLBufferRelease(CVOpenGLBufferRef _Nullable buffer) { Stop(__func__); }
CVOpenGLBufferRef _Nullable CVOpenGLBufferRetain(CVOpenGLBufferRef _Nullable buffer) { Stop(__func__); }
CVReturn CVOpenGLTextureCacheCreate(CFAllocatorRef _Nullable allocator, CFDictionaryRef _Nullable cacheAttributes, CGLContextObj _Nonnull cglContext, CGLPixelFormatObj _Nonnull cglPixelFormat, CFDictionaryRef _Nullable textureAttributes, CVOpenGLTextureCacheRef _Nullable * _Nonnull cacheOut) { Stop(__func__); }
CVReturn CVOpenGLTextureCacheCreateTextureFromImage(CFAllocatorRef _Nullable allocator, CVOpenGLTextureCacheRef _Nonnull textureCache, CVImageBufferRef _Nonnull sourceImage, CFDictionaryRef _Nullable attributes, CVOpenGLTextureRef _Nullable * _Nonnull textureOut) { Stop(__func__); }
void CVOpenGLTextureCacheFlush(CVOpenGLTextureCacheRef _Nonnull textureCache, CVOptionFlags options) { Stop(__func__); }
CFTypeID CVOpenGLTextureCacheGetTypeID(void) { Stop(__func__); }
void CVOpenGLTextureCacheRelease(CVOpenGLTextureCacheRef _Nullable textureCache) { Stop(__func__); }
CVOpenGLTextureCacheRef _Nullable CVOpenGLTextureCacheRetain(CVOpenGLTextureCacheRef _Nullable textureCache) { Stop(__func__); }
void CVOpenGLTextureGetCleanTexCoords(CVOpenGLTextureRef _Nonnull image, GLfloat lowerLeft[_Nonnull 2], GLfloat lowerRight[_Nonnull 2], GLfloat upperRight[_Nonnull 2], GLfloat upperLeft[_Nonnull 2]) { Stop(__func__); }
GLuint CVOpenGLTextureGetName(CVOpenGLTextureRef _Nonnull image) { Stop(__func__); }
GLenum CVOpenGLTextureGetTarget(CVOpenGLTextureRef _Nonnull image) { Stop(__func__); }
CFTypeID CVOpenGLTextureGetTypeID(void) { Stop(__func__); }
Boolean CVOpenGLTextureIsFlipped(CVOpenGLTextureRef _Nonnull image) { Stop(__func__); }
void CVOpenGLTextureRelease(CVOpenGLTextureRef _Nullable texture) { Stop(__func__); }
CVOpenGLTextureRef _Nullable CVOpenGLTextureRetain(CVOpenGLTextureRef _Nullable texture) { Stop(__func__); }
CFDictionaryRef _Nonnull CVPixelBufferCopyCreationAttributes(CVPixelBufferRef _Nonnull pixelBuffer) { Stop(__func__); }
CVReturn CVPixelBufferCreate(CFAllocatorRef _Nullable allocator, size_t width, size_t height, OSType pixelFormatType, CFDictionaryRef _Nullable pixelBufferAttributes, CVPixelBufferRef _Nullable * _Nonnull pixelBufferOut) { Stop(__func__); }
CVReturn CVPixelBufferCreateResolvedAttributesDictionary(CFAllocatorRef _Nullable allocator, CFArrayRef _Nullable attributes, CFDictionaryRef _Nullable * _Nonnull resolvedDictionaryOut) { Stop(__func__); }
CVReturn CVPixelBufferCreateWithBytes(CFAllocatorRef _Nullable allocator, size_t width, size_t height, OSType pixelFormatType, void * _Nonnull baseAddress, size_t bytesPerRow, CVPixelBufferReleaseBytesCallback _Nullable releaseCallback, void * _Nullable releaseRefCon, CFDictionaryRef _Nullable pixelBufferAttributes, CVPixelBufferRef _Nullable * _Nonnull pixelBufferOut) { Stop(__func__); }
CVReturn CVPixelBufferCreateWithIOSurface(CFAllocatorRef _Nullable allocator, IOSurfaceRef _Nonnull surface, CFDictionaryRef _Nullable pixelBufferAttributes, CVPixelBufferRef _Nullable * _Nonnull pixelBufferOut) { Stop(__func__); }
CVReturn CVPixelBufferCreateWithPlanarBytes(CFAllocatorRef _Nullable allocator, size_t width, size_t height, OSType pixelFormatType, void * _Nullable dataPtr, size_t dataSize, size_t numberOfPlanes, void * _Nullable planeBaseAddress[_Nonnull], size_t planeWidth[_Nonnull], size_t planeHeight[_Nonnull], size_t planeBytesPerRow[_Nonnull], CVPixelBufferReleasePlanarBytesCallback _Nullable releaseCallback, void * _Nullable releaseRefCon, CFDictionaryRef _Nullable pixelBufferAttributes, CVPixelBufferRef _Nullable * _Nonnull pixelBufferOut) { Stop(__func__); }
CVReturn CVPixelBufferFillExtendedPixels(CVPixelBufferRef _Nonnull pixelBuffer) { Stop(__func__); }
void * _Nullable CVPixelBufferGetBaseAddress(CVPixelBufferRef _Nonnull pixelBuffer) { Stop(__func__); }
void * _Nullable CVPixelBufferGetBaseAddressOfPlane(CVPixelBufferRef _Nonnull pixelBuffer, size_t planeIndex) { Stop(__func__); }
size_t CVPixelBufferGetBytesPerRow(CVPixelBufferRef _Nonnull pixelBuffer) { Stop(__func__); }
size_t CVPixelBufferGetBytesPerRowOfPlane(CVPixelBufferRef _Nonnull pixelBuffer, size_t planeIndex) { Stop(__func__); }
size_t CVPixelBufferGetDataSize(CVPixelBufferRef _Nonnull pixelBuffer) { Stop(__func__); }
void CVPixelBufferGetExtendedPixels(CVPixelBufferRef _Nonnull pixelBuffer, size_t * _Nullable extraColumnsOnLeft, size_t * _Nullable extraColumnsOnRight, size_t * _Nullable extraRowsOnTop, size_t * _Nullable extraRowsOnBottom) { Stop(__func__); }
size_t CVPixelBufferGetHeight(CVPixelBufferRef _Nonnull pixelBuffer) { Stop(__func__); }
size_t CVPixelBufferGetHeightOfPlane(CVPixelBufferRef _Nonnull pixelBuffer, size_t planeIndex) { Stop(__func__); }
IOSurfaceRef _Nullable CVPixelBufferGetIOSurface(CVPixelBufferRef _Nullable pixelBuffer) { Stop(__func__); }
OSType CVPixelBufferGetPixelFormatType(CVPixelBufferRef _Nonnull pixelBuffer) { Stop(__func__); }
size_t CVPixelBufferGetPlaneCount(CVPixelBufferRef _Nonnull pixelBuffer) { Stop(__func__); }
CFTypeID CVPixelBufferGetTypeID(void) { Stop(__func__); }
size_t CVPixelBufferGetWidth(CVPixelBufferRef _Nonnull pixelBuffer) { Stop(__func__); }
size_t CVPixelBufferGetWidthOfPlane(CVPixelBufferRef _Nonnull pixelBuffer, size_t planeIndex) { Stop(__func__); }
Boolean CVPixelBufferIsCompatibleWithAttributes(CVPixelBufferRef _Nonnull pixelBuffer, CFDictionaryRef _Nullable attributes) { Stop(__func__); }
Boolean CVPixelBufferIsPlanar(CVPixelBufferRef _Nonnull pixelBuffer) { Stop(__func__); }
CVReturn CVPixelBufferLockBaseAddress(CVPixelBufferRef _Nonnull pixelBuffer, CVPixelBufferLockFlags lockFlags) { Stop(__func__); }
CVReturn CVPixelBufferPoolCreate(CFAllocatorRef _Nullable allocator, CFDictionaryRef _Nullable poolAttributes, CFDictionaryRef _Nullable pixelBufferAttributes, CVPixelBufferPoolRef _Nullable * _Nonnull poolOut) { Stop(__func__); }
CVReturn CVPixelBufferPoolCreatePixelBuffer(CFAllocatorRef _Nullable allocator, CVPixelBufferPoolRef _Nonnull pixelBufferPool, CVPixelBufferRef _Nullable * _Nonnull pixelBufferOut) { Stop(__func__); }
CVReturn CVPixelBufferPoolCreatePixelBufferWithAuxAttributes(CFAllocatorRef _Nullable allocator, CVPixelBufferPoolRef _Nonnull pixelBufferPool, CFDictionaryRef _Nullable auxAttributes, CVPixelBufferRef _Nullable * _Nonnull pixelBufferOut) { Stop(__func__); }
void CVPixelBufferPoolFlush(CVPixelBufferPoolRef _Nonnull pool, CVPixelBufferPoolFlushFlags options) { Stop(__func__); }
CFDictionaryRef _Nullable CVPixelBufferPoolGetAttributes(CVPixelBufferPoolRef _Nonnull pool) { Stop(__func__); }
CFDictionaryRef _Nullable CVPixelBufferPoolGetPixelBufferAttributes(CVPixelBufferPoolRef _Nonnull pool) { Stop(__func__); }
CFTypeID CVPixelBufferPoolGetTypeID(void) { Stop(__func__); }
void CVPixelBufferPoolRelease(CVPixelBufferPoolRef _Nullable pixelBufferPool) { Stop(__func__); }
CVPixelBufferPoolRef _Nullable CVPixelBufferPoolRetain(CVPixelBufferPoolRef _Nullable pixelBufferPool) { Stop(__func__); }
void CVPixelBufferRelease(CVPixelBufferRef _Nullable texture) { Stop(__func__); }
CVPixelBufferRef _Nullable CVPixelBufferRetain(CVPixelBufferRef _Nullable texture) { Stop(__func__); }
CVReturn CVPixelBufferUnlockBaseAddress(CVPixelBufferRef _Nonnull pixelBuffer, CVPixelBufferLockFlags unlockFlags) { Stop(__func__); }
CFArrayRef _Nullable CVPixelFormatDescriptionArrayCreateWithAllPixelFormatTypes(CFAllocatorRef _Nullable allocator) { Stop(__func__); }
CFDictionaryRef _Nullable CVPixelFormatDescriptionCreateWithPixelFormatType(CFAllocatorRef _Nullable allocator, OSType pixelFormat) { Stop(__func__); }
void CVPixelFormatDescriptionRegisterDescriptionWithPixelFormatType(CFDictionaryRef _Nonnull description, OSType pixelFormat) { Stop(__func__); }
CFStringRef _Nonnull CVPixelFormatTypeCopyFourCharCodeString(OSType pixelFormat) { Stop(__func__); }
int CVTransferFunctionGetIntegerCodePointForString(CFStringRef _Nullable transferFunctionString) { Stop(__func__); }
CFStringRef _Nullable CVTransferFunctionGetStringForIntegerCodePoint(int transferFunctionCodePoint) { Stop(__func__); }
int CVYCbCrMatrixGetIntegerCodePointForString(CFStringRef _Nullable yCbCrMatrixString) { Stop(__func__); }
CFStringRef _Nullable CVYCbCrMatrixGetStringForIntegerCodePoint(int yCbCrMatrixCodePoint) { Stop(__func__); }
