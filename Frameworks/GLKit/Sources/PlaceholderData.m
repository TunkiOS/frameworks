// The constants GLKit exports, with the values the installed library holds.
// Written by Scripts/scaffold-framework.py.
#import <GLKit/GLKit.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AppKit\"");
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");
__asm__(".linker_option \"-framework\", \"CoreGraphics\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"ModelIO\"");
__asm__(".linker_option \"-framework\", \"OpenGL\"");

const GLKMatrix3 GLKMatrix3Identity;
const GLKMatrix4 GLKMatrix4Identity;
const GLKQuaternion GLKQuaternionIdentity;
NSString *const GLKTextureLoaderApplyPremultiplication = @"GLKTextureLoaderApplyPremultiplication";
NSString *const GLKTextureLoaderErrorDomain = @"GLKTextureLoaderErrorDomain";
NSString *const GLKTextureLoaderErrorKey = @"GLKTextureLoaderErrorKey";
NSString *const GLKTextureLoaderGLErrorKey = @"GLKTextureLoaderGLErrorKey";
NSString *const GLKTextureLoaderGenerateMipmaps = @"GLKTextureLoaderGenerateMipmaps";
NSString *const _Nonnull GLKTextureLoaderGrayscaleAsAlpha = @"GLKTextureLoaderGrayscaleAsAlpha";
NSString *const GLKTextureLoaderOriginBottomLeft = @"GLKTextureLoaderOriginBottomLeft";
NSString *const GLKTextureLoaderSRGB = @"GLKTextureLoaderSRGB";
NSString *const kGLKModelErrorDomain = @"GLKModelErrorDomain";
NSString *const kGLKModelErrorKey = @"GLKModelErrorKey";
