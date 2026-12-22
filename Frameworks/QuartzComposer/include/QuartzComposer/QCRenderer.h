#pragma once
#include <os/availability.h>
#import <QuartzComposer/QuartzComposerDefines.h>
#import <Foundation/Foundation.h>
#import <OpenGL/OpenGL.h>
#import <QuartzComposer/QCCompositionRepository.h>
#import <QuartzComposer/QCPlugIn.h>

#ifdef __cplusplus
extern "C" {
#endif

extern NSString *const QCRendererEventKey API_DEPRECATED("No longer supported.", macos(10.4, 10.15));
extern NSString *const QCRendererMouseLocationKey API_DEPRECATED("No longer supported.", macos(10.4, 10.15));
@class NSOpenGLContext;
@class NSOpenGLPixelFormat;
@class NSImage;

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.15))
@protocol QCCompositionRenderer
- (NSDictionary *)attributes;
- (NSArray *)inputKeys;
- (NSArray *)outputKeys;
- (BOOL)setValue:(id)value forInputKey:(NSString *)key;
- (id)valueForInputKey:(NSString *)key;
- (id)valueForOutputKey:(NSString *)key;
- (id)valueForOutputKey:(NSString *)key ofType:(NSString *)type;
- (id)propertyListFromInputValues;
- (void)setInputValuesWithPropertyList:(id)plist;
- (NSMutableDictionary *)userInfo;
@end

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.15))
@interface QCRenderer : NSObject <QCCompositionRenderer> {
@private
    void *_QCRendererPrivate;
}
- (id)initWithComposition:(QCComposition *)composition colorSpace:(CGColorSpaceRef)colorSpace;
- (id)initWithCGLContext:(CGLContextObj)context pixelFormat:(CGLPixelFormatObj)format colorSpace:(CGColorSpaceRef)colorSpace composition:(QCComposition *)composition API_DEPRECATED("No longer supported.", macos(10.5, 10.14));
- (id)initOffScreenWithSize:(NSSize)size colorSpace:(CGColorSpaceRef)colorSpace composition:(QCComposition *)composition;
- (id)initWithOpenGLContext:(NSOpenGLContext *)context pixelFormat:(NSOpenGLPixelFormat *)format file:(NSString *)path;
- (BOOL)renderAtTime:(NSTimeInterval)time arguments:(NSDictionary *)arguments;
- (NSTimeInterval)renderingTimeForTime:(NSTimeInterval)time arguments:(NSDictionary *)arguments;
- (QCComposition *)composition;
- (NSImage *)snapshotImage;
- (id)createSnapshotImageOfType:(NSString *)type __attribute__((ns_returns_retained));
@end

#ifdef __cplusplus
}
#endif
