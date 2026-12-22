#pragma once
#include <os/availability.h>
#import <QuartzComposer/QuartzComposerDefines.h>
#import <Foundation/Foundation.h>
#import <ApplicationServices/ApplicationServices.h>
#import <OpenGL/OpenGL.h>
#import <OpenGL/gl.h>

#ifdef __cplusplus
extern "C" {
#endif

extern NSString *const QCPlugInAttributeNameKey API_DEPRECATED("No longer supported.", macos(10.4, 10.15));
extern NSString *const QCPlugInAttributeDescriptionKey API_DEPRECATED("No longer supported.", macos(10.4, 10.15));
extern NSString *const QCPlugInAttributeCopyrightKey API_DEPRECATED("No longer supported.", macos(10.4, 10.15));
extern NSString *const QCPlugInAttributeCategoriesKey API_DEPRECATED("No longer supported.", macos(10.4, 10.15));
extern NSString *const QCPlugInAttributeExamplesKey API_DEPRECATED("No longer supported.", macos(10.4, 10.15));
extern NSString *const QCPortAttributeTypeKey API_DEPRECATED("No longer supported.", macos(10.4, 10.15));
extern NSString *const QCPortAttributeNameKey API_DEPRECATED("No longer supported.", macos(10.4, 10.15));
extern NSString *const QCPortAttributeMinimumValueKey API_DEPRECATED("No longer supported.", macos(10.4, 10.15));
extern NSString *const QCPortAttributeMaximumValueKey API_DEPRECATED("No longer supported.", macos(10.4, 10.15));
extern NSString *const QCPortAttributeDefaultValueKey API_DEPRECATED("No longer supported.", macos(10.4, 10.15));
extern NSString *const QCPortAttributeMenuItemsKey API_DEPRECATED("No longer supported.", macos(10.4, 10.15));
extern NSString *const QCPortTypeBoolean API_DEPRECATED("No longer supported.", macos(10.4, 10.15));
extern NSString *const QCPortTypeIndex API_DEPRECATED("No longer supported.", macos(10.4, 10.15));
extern NSString *const QCPortTypeNumber API_DEPRECATED("No longer supported.", macos(10.4, 10.15));
extern NSString *const QCPortTypeString API_DEPRECATED("No longer supported.", macos(10.4, 10.15));
extern NSString *const QCPortTypeColor API_DEPRECATED("No longer supported.", macos(10.4, 10.15));
extern NSString *const QCPortTypeImage API_DEPRECATED("No longer supported.", macos(10.4, 10.15));
extern NSString *const QCPortTypeStructure API_DEPRECATED("No longer supported.", macos(10.4, 10.15));
extern NSString *const QCPlugInPixelFormatARGB8 API_DEPRECATED("No longer supported.", macos(10.4, 10.15));
extern NSString *const QCPlugInPixelFormatBGRA8 API_DEPRECATED("No longer supported.", macos(10.4, 10.15));
extern NSString *const QCPlugInPixelFormatRGBAf API_DEPRECATED("No longer supported.", macos(10.4, 10.15));
extern NSString *const QCPlugInPixelFormatI8 API_DEPRECATED("No longer supported.", macos(10.4, 10.15));
extern NSString *const QCPlugInPixelFormatIf API_DEPRECATED("No longer supported.", macos(10.4, 10.15));
extern NSString *const QCPlugInExecutionArgumentEventKey API_DEPRECATED("No longer supported.", macos(10.4, 10.15));
extern NSString *const QCPlugInExecutionArgumentMouseLocationKey API_DEPRECATED("No longer supported.", macos(10.4, 10.15));

typedef enum {
    kQCPlugInExecutionModeProvider = 1,
    kQCPlugInExecutionModeProcessor,
    kQCPlugInExecutionModeConsumer
} QCPlugInExecutionMode API_DEPRECATED("No longer supported.", macos(10.4, 10.15));

typedef enum {
    kQCPlugInTimeModeNone = 0,
    kQCPlugInTimeModeIdle,
    kQCPlugInTimeModeTimeBase
} QCPlugInTimeMode API_DEPRECATED("No longer supported.", macos(10.4, 10.15));
typedef void (*QCPlugInBufferReleaseCallback)(const void *, void *) API_DEPRECATED("No longer supported.", macos(10.4, 10.15));
typedef void (*QCPlugInTextureReleaseCallback)(CGLContextObj, GLuint, void *) API_DEPRECATED("No longer supported.", macos(10.4, 10.15));

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.15))
@protocol QCPlugInContext
- (NSURL *)compositionURL;
- (void)logMessage:(NSString *)format, ...;
- (NSMutableDictionary *)userInfo;
- (CGColorSpaceRef)colorSpace;
- (NSRect)bounds;
- (CGLContextObj)CGLContextObj API_DEPRECATED("No longer supported.", macos(10.5, 10.14));
- (id)outputImageProviderFromBufferWithPixelFormat:(NSString *)format pixelsWide:(NSUInteger)width pixelsHigh:(NSUInteger)height baseAddress:(const void *)baseAddress bytesPerRow:(NSUInteger)rowBytes releaseCallback:(QCPlugInBufferReleaseCallback)callback releaseContext:(void *)context colorSpace:(CGColorSpaceRef)colorSpace shouldColorMatch:(BOOL)colorMatch;
- (id)outputImageProviderFromTextureWithPixelFormat:(NSString *)format pixelsWide:(NSUInteger)width pixelsHigh:(NSUInteger)height name:(GLuint)name flipped:(BOOL)flipped releaseCallback:(QCPlugInTextureReleaseCallback)callback releaseContext:(void *)context colorSpace:(CGColorSpaceRef)colorSpace shouldColorMatch:(BOOL)colorMatch API_DEPRECATED("No longer supported.", macos(10.5, 10.14));
@end

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.15))
@protocol QCPlugInInputImageSource
- (NSRect)imageBounds;
- (CGColorSpaceRef)imageColorSpace;
- (BOOL)shouldColorMatch;
- (BOOL)lockBufferRepresentationWithPixelFormat:(NSString *)format colorSpace:(CGColorSpaceRef)colorSpace forBounds:(NSRect)bounds;
- (NSUInteger)bufferPixelsWide;
- (NSUInteger)bufferPixelsHigh;
- (NSString *)bufferPixelFormat;
- (CGColorSpaceRef)bufferColorSpace;
- (const void *)bufferBaseAddress;
- (NSUInteger)bufferBytesPerRow;
- (void)unlockBufferRepresentation;
- (BOOL)lockTextureRepresentationWithColorSpace:(CGColorSpaceRef)colorSpace forBounds:(NSRect)bounds API_DEPRECATED("No longer supported.", macos(10.5, 10.14));
- (NSUInteger)texturePixelsWide API_DEPRECATED("No longer supported.", macos(10.5, 10.14));
- (NSUInteger)texturePixelsHigh API_DEPRECATED("No longer supported.", macos(10.5, 10.14));
- (GLenum)textureTarget API_DEPRECATED("No longer supported.", macos(10.5, 10.14));
- (GLuint)textureName API_DEPRECATED("No longer supported.", macos(10.5, 10.14));
- (CGColorSpaceRef)textureColorSpace API_DEPRECATED("No longer supported.", macos(10.5, 10.14));
- (BOOL)textureFlipped API_DEPRECATED("No longer supported.", macos(10.5, 10.14));
- (const GLfloat *)textureMatrix API_DEPRECATED("No longer supported.", macos(10.5, 10.14));
- (void)bindTextureRepresentationToCGLContext:(CGLContextObj)cgl_ctx textureUnit:(GLenum)unit normalizeCoordinates:(BOOL)flag API_DEPRECATED("No longer supported.", macos(10.5, 10.14));
- (void)unbindTextureRepresentationFromCGLContext:(CGLContextObj)cgl_ctx textureUnit:(GLenum)unit API_DEPRECATED("No longer supported.", macos(10.5, 10.14));
- (void)unlockTextureRepresentation API_DEPRECATED("No longer supported.", macos(10.5, 10.14));
@end

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.15))
@protocol QCPlugInOutputImageProvider
- (NSRect)imageBounds;
- (CGColorSpaceRef)imageColorSpace;
@optional
- (BOOL)shouldColorMatch;
- (NSArray *)supportedBufferPixelFormats;
- (BOOL)renderToBuffer:(void *)baseAddress withBytesPerRow:(NSUInteger)rowBytes pixelFormat:(NSString *)format forBounds:(NSRect)bounds;
- (NSArray *)supportedRenderedTexturePixelFormats API_DEPRECATED("No longer supported.", macos(10.5, 10.14));
- (GLuint)copyRenderedTextureForCGLContext:(CGLContextObj)cgl_ctx pixelFormat:(NSString *)format bounds:(NSRect)bounds isFlipped:(BOOL *)flipped API_DEPRECATED("No longer supported.", macos(10.5, 10.14));
- (void)releaseRenderedTexture:(GLuint)name forCGLContext:(CGLContextObj)cgl_ctx API_DEPRECATED("No longer supported.", macos(10.5, 10.14));
- (BOOL)canRenderWithCGLContext:(CGLContextObj)cgl_ctx API_DEPRECATED("No longer supported.", macos(10.5, 10.14));
- (BOOL)renderWithCGLContext:(CGLContextObj)cgl_ctx forBounds:(NSRect)bounds API_DEPRECATED("No longer supported.", macos(10.5, 10.14));
@end

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.15))
@interface QCPlugIn : NSObject {
@private
    void *_private;
}
+ (NSDictionary *)attributes;
+ (NSDictionary *)attributesForPropertyPortWithKey:(NSString *)key;
+ (NSArray *)sortedPropertyPortKeys;
+ (QCPlugInExecutionMode)executionMode;
+ (QCPlugInTimeMode)timeMode;
+ (NSArray *)plugInKeys;
- (BOOL)startExecution:(id<QCPlugInContext>)context;
- (void)enableExecution:(id<QCPlugInContext>)context;
- (NSTimeInterval)executionTimeForContext:(id<QCPlugInContext>)context atTime:(NSTimeInterval)time withArguments:(NSDictionary *)arguments;
- (BOOL)execute:(id<QCPlugInContext>)context atTime:(NSTimeInterval)time withArguments:(NSDictionary *)arguments;
- (void)disableExecution:(id<QCPlugInContext>)context;
- (void)stopExecution:(id<QCPlugInContext>)context;
- (id)serializedValueForKey:(NSString *)key;
- (void)setSerializedValue:(id)serializedValue forKey:(NSString *)key;
@end

API_DEPRECATED("No longer supported.", macos(10.4, 10.15))
@interface QCPlugIn(Ports)
- (BOOL)didValueForInputKeyChange:(NSString *)key;
- (id)valueForInputKey:(NSString *)key;
- (BOOL)setValue:(id)value forOutputKey:(NSString *)key;
- (void)addInputPortWithType:(NSString *)type forKey:(NSString *)key withAttributes:(NSDictionary *)attributes;
- (void)removeInputPortForKey:(NSString *)key;
- (void)addOutputPortWithType:(NSString *)type forKey:(NSString *)key withAttributes:(NSDictionary *)attributes;
- (void)removeOutputPortForKey:(NSString *)key;
@end

API_DEPRECATED("No longer supported.", macos(10.4, 10.15))
@interface QCPlugIn(Registry)
+ (BOOL)loadPlugInAtPath:(NSString *)path;
+ (void)registerPlugInClass:(Class)aClass;
@end

#ifdef __cplusplus
}
#endif
