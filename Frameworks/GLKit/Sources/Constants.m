// The constants GLKit exports, with the values that Apple's library holds.
#import <GLKit/GLKit.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");
__asm__(".linker_option \"-framework\", \"CoreGraphics\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"ModelIO\"");
#if TARGET_OS_IPHONE
__asm__(".linker_option \"-framework\", \"OpenGLES\"");
__asm__(".linker_option \"-framework\", \"UIKit\"");
#else
__asm__(".linker_option \"-framework\", \"AppKit\"");
__asm__(".linker_option \"-framework\", \"OpenGL\"");
#endif

const GLKMatrix3 GLKMatrix3Identity = {{1, 0, 0, 0, 1, 0, 0, 0, 1}};
const GLKMatrix4 GLKMatrix4Identity = {{1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1}};
const GLKQuaternion GLKQuaternionIdentity = {{0, 0, 0, 1}};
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
