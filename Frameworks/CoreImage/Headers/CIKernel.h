#import <CoreImage/CoreImageDefines.h>
#import <CoreImage/CIImage.h>
#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// Gives the part of input image `index` that is needed to render a rectangle of the output.
typedef CGRect (^CIKernelROICallback)(int index, CGRect destRect);

@class CIImage;

/// A program that computes pixels. Programs in Core Image's kernel language
/// and in Metal are not compiled by this implementation: the methods that
/// make kernels from source give nil (with an error where there is a
/// parameter for one), and a kernel applied to images gives nil. The built-in
/// blend kernels of `CIBlendKernel` are the exception.
NS_SWIFT_SENDABLE
@interface CIKernel : NSObject

/// Makes the kernels of a program in the kernel language; the program is not compiled, so nil.
+ (nullable NSArray<CIKernel *> *)kernelsWithString:(NSString *)string NS_SWIFT_NAME(makeKernels(source:)) NS_DEPRECATED(10_4, 10_14, 8_0, 12_0);
/// Makes the kernels of a Metal program; it is not compiled, so nil and an error.
+ (nullable NSArray<CIKernel *> *)kernelsWithMetalString:(NSString *)source error:(NSError **)error NS_AVAILABLE(12_0, 15_0);
/// Makes a kernel of a program in the kernel language; the program is not compiled, so nil.
+ (nullable instancetype)kernelWithString:(NSString *)string NS_SWIFT_NAME(kernel(source:)) NS_DEPRECATED(10_10, 10_14, 8_0, 12_0);
/// Makes a kernel of a function in a Metal library's data; the library is not read, so nil and an error.
+ (nullable instancetype)kernelWithFunctionName:(NSString *)name fromMetalLibraryData:(NSData *)data error:(NSError **)error;
/// Makes a kernel of a function in a Metal library's data, with an output pixel format; the library is not read, so nil and an error.
+ (nullable instancetype)kernelWithFunctionName:(NSString *)name fromMetalLibraryData:(NSData *)data outputPixelFormat:(CIFormat)format
                                          error:(NSError **)error;
/// The names of the kernels in a Metal library's data; the library is not read, so the array is empty.
+ (NSArray<NSString *> *)kernelNamesFromMetalLibraryData:(NSData *)data;

/// The kernel's name.
@property (atomic, readonly) NSString *name;
/// Names the method that gives the region of interest for the kernel; it is kept and not used.
- (void)setROISelector:(SEL)method;
/// Applies the kernel to arguments over an extent; kernels are not run here, so nil.
- (nullable CIImage *)applyWithExtent:(CGRect)extent roiCallback:(CIKernelROICallback)callback arguments:(nullable NSArray<id> *)args
    NS_SWIFT_NAME(apply(extent:roiCallback:arguments:));

@end

/// A kernel that makes each pixel from the pixels at the same place in its inputs.
NS_SWIFT_SENDABLE
@interface CIColorKernel : CIKernel

/// Makes a color kernel of a program in the kernel language; the program is not compiled, so nil.
+ (nullable instancetype)kernelWithString:(NSString *)string NS_SWIFT_NAME(kernel(source:)) NS_DEPRECATED(10_10, 10_14, 8_0, 12_0);
/// Applies the kernel over an extent; kernels are not run here, so nil.
- (nullable CIImage *)applyWithExtent:(CGRect)extent arguments:(nullable NSArray<id> *)args NS_SWIFT_NAME(apply(extent:arguments:));

@end

/// A kernel that moves pixels: each output pixel reads a place of the input.
NS_SWIFT_SENDABLE
@interface CIWarpKernel : CIKernel

/// Makes a warp kernel of a program in the kernel language; the program is not compiled, so nil.
+ (nullable instancetype)kernelWithString:(NSString *)string NS_SWIFT_NAME(kernel(source:)) NS_DEPRECATED(10_10, 10_14, 8_0, 12_0);
/// Applies the kernel to an image over an extent; kernels are not run here, so nil.
- (nullable CIImage *)applyWithExtent:(CGRect)extent roiCallback:(CIKernelROICallback)callback inputImage:(CIImage *)image
                            arguments:(nullable NSArray<id> *)args NS_SWIFT_NAME(apply(extent:roiCallback:image:arguments:));

@end

/// A kernel that blends a foreground image with a background one. The built-in blends in the class properties below
/// are made of the compositing rules of this implementation; those it does not have give nil when applied.
NS_SWIFT_SENDABLE
@interface CIBlendKernel : CIColorKernel

/// Makes a blend kernel of a program in the kernel language; the program is not compiled, so nil.
+ (nullable instancetype)kernelWithString:(NSString *)string NS_SWIFT_NAME(kernel(source:)) NS_DEPRECATED(10_10, 10_14, 8_0, 12_0);
/// Blends a foreground image over a background one; nil for a blend that is not made here.
- (nullable CIImage *)applyWithForeground:(CIImage *)foreground background:(CIImage *)background NS_SWIFT_NAME(apply(foreground:background:));
/// Blends a foreground image over a background one in a color space; the space is not used.
- (nullable CIImage *)applyWithForeground:(CIImage *)foreground background:(CIImage *)background colorSpace:(CGColorSpaceRef)colorSpace
    NS_SWIFT_NAME(apply(foreground:background:colorSpace:));

@end

@interface CIBlendKernel (BuiltIn)

/// The blend that adds the components of the two colors.
@property (class, strong, readonly) CIBlendKernel *componentAdd;
/// The blend that multiplies the components.
@property (class, strong, readonly) CIBlendKernel *componentMultiply;
/// The blend that takes the lesser of each component.
@property (class, strong, readonly) CIBlendKernel *componentMin;
/// The blend that takes the greater of each component.
@property (class, strong, readonly) CIBlendKernel *componentMax;
/// The blend that makes nothing.
@property (class, strong, readonly) CIBlendKernel *clear;
/// The blend that keeps the foreground.
@property (class, strong, readonly) CIBlendKernel *source;
/// The blend that keeps the background.
@property (class, strong, readonly) CIBlendKernel *destination;
/// The blend that the foreground over the background.
@property (class, strong, readonly) CIBlendKernel *sourceOver;
/// The blend that the background over the foreground.
@property (class, strong, readonly) CIBlendKernel *destinationOver;
/// The blend that the foreground where the background is.
@property (class, strong, readonly) CIBlendKernel *sourceIn;
/// The blend that the background where the foreground is.
@property (class, strong, readonly) CIBlendKernel *destinationIn;
/// The blend that the foreground where the background is not.
@property (class, strong, readonly) CIBlendKernel *sourceOut;
/// The blend that the background where the foreground is not.
@property (class, strong, readonly) CIBlendKernel *destinationOut;
/// The blend that the foreground over the background, only where the background is.
@property (class, strong, readonly) CIBlendKernel *sourceAtop;
/// The blend that the background over the foreground, only where the foreground is.
@property (class, strong, readonly) CIBlendKernel *destinationAtop;
/// The blend that each where the other is not.
@property (class, strong, readonly) CIBlendKernel *exclusiveOr;
/// The blend that the multiply blend.
@property (class, strong, readonly) CIBlendKernel *multiply;
/// The blend that the screen blend.
@property (class, strong, readonly) CIBlendKernel *screen;
/// The blend that the overlay blend.
@property (class, strong, readonly) CIBlendKernel *overlay;
/// The blend that the darken blend.
@property (class, strong, readonly) CIBlendKernel *darken;
/// The blend that the lighten blend.
@property (class, strong, readonly) CIBlendKernel *lighten;
/// The blend that the color dodge blend.
@property (class, strong, readonly) CIBlendKernel *colorDodge;
/// The blend that the color burn blend.
@property (class, strong, readonly) CIBlendKernel *colorBurn;
/// The blend that the hard light blend.
@property (class, strong, readonly) CIBlendKernel *hardLight;
/// The blend that the soft light blend.
@property (class, strong, readonly) CIBlendKernel *softLight;
/// The blend that the difference blend.
@property (class, strong, readonly) CIBlendKernel *difference;
/// The blend that the exclusion blend.
@property (class, strong, readonly) CIBlendKernel *exclusion;
/// The blend that the hue blend.
@property (class, strong, readonly) CIBlendKernel *hue;
/// The blend that the saturation blend.
@property (class, strong, readonly) CIBlendKernel *saturation;
/// The blend that the color blend.
@property (class, strong, readonly) CIBlendKernel *color;
/// The blend that the luminosity blend.
@property (class, strong, readonly) CIBlendKernel *luminosity;
/// The blend that subtracts the foreground from the background.
@property (class, strong, readonly) CIBlendKernel *subtract;
/// The blend that divides the background by the foreground.
@property (class, strong, readonly) CIBlendKernel *divide;
/// The blend that the linear burn blend.
@property (class, strong, readonly) CIBlendKernel *linearBurn;
/// The blend that the linear dodge blend.
@property (class, strong, readonly) CIBlendKernel *linearDodge;
/// The blend that the vivid light blend.
@property (class, strong, readonly) CIBlendKernel *vividLight;
/// The blend that the linear light blend.
@property (class, strong, readonly) CIBlendKernel *linearLight;
/// The blend that the pin light blend.
@property (class, strong, readonly) CIBlendKernel *pinLight;
/// The blend that the hard mix blend.
@property (class, strong, readonly) CIBlendKernel *hardMix;
/// The blend that the darker of the two colors.
@property (class, strong, readonly) CIBlendKernel *darkerColor;
/// The blend that the lighter of the two colors.
@property (class, strong, readonly) CIBlendKernel *lighterColor;

@end

NS_ASSUME_NONNULL_END
