#pragma once
#include <os/availability.h>
#import <OpenGLES/EAGL.h>
#import <IOSurface/IOSurfaceRef.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Textures from surfaces.
API_DEPRECATED("No longer supported.", ios(11.0, 12.0), tvos(11.0, 12.0))
@interface EAGLContext(IOSurface)
/// Fills the bound texture from a plane of a surface. The texture is a copy, and doesn't change with the surface.
- (BOOL)texImageIOSurface:(nonnull IOSurfaceRef)ioSurface target:(NSUInteger)target internalFormat:(NSUInteger)internalFormat width:(uint32_t)width height:(uint32_t)height format:(NSUInteger)format type:(NSUInteger)type plane:(uint32_t)plane API_AVAILABLE(ios(11.0));
@end

#ifdef __cplusplus
}
#endif
