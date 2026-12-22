// The constants MetalKit exports, with the values the installed library holds.
// Written by Scripts/scaffold-framework.py.
#import <MetalKit/MetalKit.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AppKit\"");
__asm__(".linker_option \"-framework\", \"CoreGraphics\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"Metal\"");
__asm__(".linker_option \"-framework\", \"ModelIO\"");
__asm__(".linker_option \"-framework\", \"QuartzCore\"");

MTKModelError MTKModelErrorDomain = @"MTKModelErrorDomain";
MTKModelError MTKModelErrorKey = @"MTKModelErrorKey";
MTKTextureLoaderCubeLayout MTKTextureLoaderCubeLayoutVertical = @"MTKTextureLoaderCubeLayoutVertical";
MTKTextureLoaderError MTKTextureLoaderErrorDomain = @"MTKTextureLoaderErrorDomain";
MTKTextureLoaderError MTKTextureLoaderErrorKey = @"MTKTextureLoaderErrorKey";
MTKTextureLoaderOption MTKTextureLoaderOptionAllocateMipmaps = @"MTKTextureLoaderOptionAllocateMipmaps";
MTKTextureLoaderOption MTKTextureLoaderOptionCubeLayout = @"MTKTextureLoaderOptionCubeLayout";
MTKTextureLoaderOption MTKTextureLoaderOptionGenerateMipmaps = @"MTKTextureLoaderOptionGenerateMipmaps";
MTKTextureLoaderOption MTKTextureLoaderOptionLoadAsArray = @"MTKTextureLoaderOptionLoadAsArray";
MTKTextureLoaderOption MTKTextureLoaderOptionOrigin = @"MTKTextureLoaderOptionOrigin";
MTKTextureLoaderOption MTKTextureLoaderOptionSRGB = @"MTKTextureLoaderOptionSRGB";
MTKTextureLoaderOption MTKTextureLoaderOptionTextureCPUCacheMode = @"MTKTextureLoaderOptionTextureCPUCacheMode";
MTKTextureLoaderOption MTKTextureLoaderOptionTextureStorageMode = @"MTKTextureLoaderOptionTextureStorageMode";
MTKTextureLoaderOption MTKTextureLoaderOptionTextureUsage = @"MTKTextureLoaderOptionTextureUsage";
MTKTextureLoaderOrigin MTKTextureLoaderOriginBottomLeft = @"MTKTextureLoaderOriginBottomLeft";
MTKTextureLoaderOrigin MTKTextureLoaderOriginFlippedVertically = @"MTKTextureLoaderOriginFlippedVertically";
MTKTextureLoaderOrigin MTKTextureLoaderOriginTopLeft = @"MTKTextureLoaderOriginTopLeft";
