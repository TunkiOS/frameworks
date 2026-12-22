#pragma once
#include <os/availability.h>
#import <PencilKit/PKContentVersion.h>
#import <Cocoa/Cocoa.h>

#ifdef __cplusplus
extern "C" {
#endif

extern const CFStringRef _Nonnull PKAppleDrawingTypeIdentifier API_AVAILABLE(ios(13.0), macos(10.15));
@class PKStroke;
@class PKStrokePath;

API_AVAILABLE(ios(13.0), macos(10.15))
@interface PKDrawing : NSObject <NSCopying, NSSecureCoding>
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithStrokes:(nonnull NSArray<PKStroke *> *)strokes API_AVAILABLE(ios(14.0), macos(11.0));
- (nullable instancetype)initWithData:(nonnull NSData *)data error:(NSError * _Nullable * _Nullable)error __attribute__((objc_designated_initializer));
- (nonnull NSData *)dataRepresentation;
@property (readonly, nonatomic) NSArray<PKStroke *> * _Nonnull strokes API_AVAILABLE(ios(14.0), macos(11.0));
@property (readonly, nonatomic) CGRect bounds;
@property (readonly, nonatomic) PKContentVersion requiredContentVersion API_AVAILABLE(ios(17.0), macos(14.0));
- (nonnull NSImage *)imageFromRect:(CGRect)rect scale:(CGFloat)scale;
- (nonnull PKDrawing *)drawingByApplyingTransform:(CGAffineTransform)transform;
- (nonnull PKDrawing *)drawingByAppendingDrawing:(nonnull PKDrawing *)drawing;
- (nonnull PKDrawing *)drawingByAppendingStrokes:(nonnull NSArray<PKStroke *> *)strokes API_AVAILABLE(ios(14.0), macos(11.0));
- (nonnull PKDrawing *)drawingByErasingStrokePath:(nonnull PKStrokePath *)eraserPath mask:(nullable NSBezierPath *)mask transform:(CGAffineTransform)transform API_AVAILABLE(macos(27.0));
@end

#ifdef __cplusplus
}
#endif
