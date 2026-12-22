#pragma once
#include <os/availability.h>
#import <PDFKit/PDFKitPlatform.h>

@class PDFDocument;
@class PDFAnnotation;
@class PDFSelection;
@class PDFAccessibilityNode;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) PDFAreaOfInterest : NSInteger;
typedef enum PDFAreaOfInterest PDFAreaOfInterest API_AVAILABLE(macos(10.4));

enum PDFAreaOfInterest : NSInteger {
    kPDFNoArea = 0,
    kPDFPageArea = (1UL << 0),
    kPDFTextArea = (1UL << 1),
    kPDFAnnotationArea = (1UL << 2),
    kPDFLinkArea = (1UL << 3),
    kPDFControlArea = (1UL << 4),
    kPDFTextFieldArea = (1UL << 5),
    kPDFIconArea = (1UL << 6),
    kPDFPopupArea = (1UL << 7),
    kPDFImageArea = (1UL << 8),
    kPDFAnyArea = 9223372036854775807L
};
enum __attribute__((enum_extensibility(open))) PDFDisplayBox : NSInteger;
typedef enum PDFDisplayBox PDFDisplayBox API_AVAILABLE(macos(10.4));

enum PDFDisplayBox : NSInteger {
    kPDFDisplayBoxMediaBox = 0,
    kPDFDisplayBoxCropBox = 1,
    kPDFDisplayBoxBleedBox = 2,
    kPDFDisplayBoxTrimBox = 3,
    kPDFDisplayBoxArtBox = 4
};
typedef NSString *PDFPageImageInitializationOption __attribute__((swift_name("PDFPage.ImageInitializationOption"))) __attribute__((swift_wrapper(enum)));

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.4))
@interface PDFPage : NSObject <NSCopying>
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
- (nullable instancetype)initWithImage:(nonnull NSImage *)image options:(nonnull NSDictionary<PDFPageImageInitializationOption,id> *)options API_AVAILABLE(macos(13.0), ios(16.0)) __attribute__((objc_designated_initializer));
- (nullable instancetype)initWithImage:(nonnull NSImage *)image API_AVAILABLE(macos(10.5));
@property (readonly, nonatomic, weak, nullable) PDFDocument *document;
@property (readonly, nonatomic, nullable) CGPDFPageRef pageRef;
@property (readonly, nonatomic, nullable) NSString *label;
- (NSRect)boundsForBox:(PDFDisplayBox)box;
- (void)setBounds:(NSRect)bounds forBox:(PDFDisplayBox)box;
@property (nonatomic) NSInteger rotation;
@property (readonly, nonatomic) NSArray<PDFAnnotation *> * _Nonnull annotations;
@property (nonatomic) BOOL displaysAnnotations;
- (void)addAnnotation:(nonnull PDFAnnotation *)annotation;
- (void)removeAnnotation:(nonnull PDFAnnotation *)annotation;
- (nullable PDFAnnotation *)annotationAtPoint:(NSPoint)point;
- (CGAffineTransform)transformForBox:(PDFDisplayBox)box API_AVAILABLE(macos(10.12));
- (void)drawWithBox:(PDFDisplayBox)box toContext:(nonnull CGContextRef)context API_AVAILABLE(macos(10.12));
- (void)transformContext:(nonnull CGContextRef)context forBox:(PDFDisplayBox)box API_AVAILABLE(macos(10.12));
- (nonnull NSImage *)thumbnailOfSize:(NSSize)size forBox:(PDFDisplayBox)box API_AVAILABLE(macos(10.13));
@property (readonly, nonatomic) NSUInteger numberOfCharacters;
@property (readonly, nonatomic, nullable) NSString *string;
@property (readonly, nonatomic, nullable) NSAttributedString *attributedString;
- (NSRect)characterBoundsAtIndex:(NSInteger)index;
- (NSInteger)characterIndexAtPoint:(NSPoint)point;
- (nullable PDFSelection *)selectionForRect:(NSRect)rect;
- (nullable PDFSelection *)selectionForWordAtPoint:(NSPoint)point;
- (nullable PDFSelection *)selectionForLineAtPoint:(NSPoint)point;
- (nullable PDFSelection *)selectionFromPoint:(NSPoint)startPoint toPoint:(NSPoint)endPoint;
- (nullable PDFSelection *)selectionForRange:(NSRange)range;
@property (readonly, nonatomic, nullable) NSData *dataRepresentation;
@end

@interface PDFPage(PDFPageDeprecated)
- (void)drawWithBox:(PDFDisplayBox)box API_DEPRECATED("No longer supported.", macos(10.4, 10.12));
- (void)transformContextForBox:(PDFDisplayBox)box API_DEPRECATED("No longer supported.", macos(10.5, 10.12));
@end

__attribute__((visibility("default"))) extern const PDFPageImageInitializationOption PDFPageImageInitializationOptionMediaBox __attribute__((swift_name("mediaBox"))) API_AVAILABLE(macos(13.0), ios(16.0));
__attribute__((visibility("default"))) extern const PDFPageImageInitializationOption PDFPageImageInitializationOptionRotation __attribute__((swift_name("rotation"))) API_AVAILABLE(macos(13.0), ios(16.0));
__attribute__((visibility("default"))) extern const PDFPageImageInitializationOption PDFPageImageInitializationOptionUpscaleIfSmaller __attribute__((swift_name("upscaleIfSmaller"))) API_AVAILABLE(macos(13.0), ios(16.0));
__attribute__((visibility("default"))) extern const PDFPageImageInitializationOption PDFPageImageInitializationOptionCompressionQuality __attribute__((swift_name("compressionQuality"))) API_AVAILABLE(macos(13.0), ios(16.0));

#ifdef __cplusplus
}
#endif
