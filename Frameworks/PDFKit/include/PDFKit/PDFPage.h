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

/// What there is at a point.
enum PDFAreaOfInterest : NSInteger {
    /// Nothing.
    kPDFNoArea = 0,
    /// A page.
    kPDFPageArea = (1UL << 0),
    /// Text.
    kPDFTextArea = (1UL << 1),
    /// An annotation.
    kPDFAnnotationArea = (1UL << 2),
    /// A link.
    kPDFLinkArea = (1UL << 3),
    /// A button or another control.
    kPDFControlArea = (1UL << 4),
    /// A field for text.
    kPDFTextFieldArea = (1UL << 5),
    /// The icon of a note.
    kPDFIconArea = (1UL << 6),
    /// The window of a note.
    kPDFPopupArea = (1UL << 7),
    /// An image.
    kPDFImageArea = (1UL << 8),
    /// Any of these.
    kPDFAnyArea = 9223372036854775807L
};
enum __attribute__((enum_extensibility(open))) PDFDisplayBox : NSInteger;
typedef enum PDFDisplayBox PDFDisplayBox API_AVAILABLE(macos(10.4));

/// Which part of a page is meant.
enum PDFDisplayBox : NSInteger {
    /// The paper.
    kPDFDisplayBoxMediaBox = 0,
    /// What is shown.
    kPDFDisplayBoxCropBox = 1,
    /// What is printed before the paper is cut.
    kPDFDisplayBoxBleedBox = 2,
    /// The paper after it was cut.
    kPDFDisplayBoxTrimBox = 3,
    /// What the page is about.
    kPDFDisplayBoxArtBox = 4
};
/// The name of something that decides how an image becomes a page.
typedef NSString *PDFPageImageInitializationOption __attribute__((swift_name("PDFPage.ImageInitializationOption"))) __attribute__((swift_wrapper(enum)));

/// A page of a document.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.4))
@interface PDFPage : NSObject <NSCopying>
/// Makes an empty page.
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
/// Makes a page of an image, or returns nil.
- (nullable instancetype)initWithImage:(nonnull NSImage *)image options:(nonnull NSDictionary<PDFPageImageInitializationOption,id> *)options API_AVAILABLE(macos(13.0), ios(16.0)) __attribute__((objc_designated_initializer));
/// Makes a page of an image that has its size, or returns nil.
- (nullable instancetype)initWithImage:(nonnull NSImage *)image API_AVAILABLE(macos(10.5));
/// The document that it is in.
@property (readonly, nonatomic, weak, nullable) PDFDocument *document;
/// The page for Core Graphics.
@property (readonly, nonatomic, nullable) CGPDFPageRef pageRef;
/// The number that is printed on it, or another name.
@property (readonly, nonatomic, nullable) NSString *label;
/// The rectangle of a part of the page. A box that isn't set is one of the others.
- (NSRect)boundsForBox:(PDFDisplayBox)box;
/// Changes the rectangle of a part of the page.
- (void)setBounds:(NSRect)bounds forBox:(PDFDisplayBox)box;
/// How far it is turned, in degrees: 0, 90, 180 or 270.
@property (nonatomic) NSInteger rotation;
/// What is on it.
@property (readonly, nonatomic) NSArray<PDFAnnotation *> * _Nonnull annotations;
/// Whether annotations are drawn with it.
@property (nonatomic) BOOL displaysAnnotations;
/// Puts an annotation on it.
- (void)addAnnotation:(nonnull PDFAnnotation *)annotation;
/// Takes an annotation off it.
- (void)removeAnnotation:(nonnull PDFAnnotation *)annotation;
/// The annotation at a point, or nil.
- (nullable PDFAnnotation *)annotationAtPoint:(NSPoint)point;
/// From the space of the page to that of a part of it, turned as the page is.
- (CGAffineTransform)transformForBox:(PDFDisplayBox)box API_AVAILABLE(macos(10.12));
/// Draws the page, with a part of it at the origin.
- (void)drawWithBox:(PDFDisplayBox)box toContext:(nonnull CGContextRef)context API_AVAILABLE(macos(10.12));
/// Makes a context draw in the space of the page.
- (void)transformContext:(nonnull CGContextRef)context forBox:(PDFDisplayBox)box API_AVAILABLE(macos(10.12));
/// A small image of a part of the page.
- (nonnull NSImage *)thumbnailOfSize:(NSSize)size forBox:(PDFDisplayBox)box API_AVAILABLE(macos(10.13));
/// How long the text is.
@property (readonly, nonatomic) NSUInteger numberOfCharacters;
/// The text.
@property (readonly, nonatomic, nullable) NSString *string;
/// The text with its styles.
@property (readonly, nonatomic, nullable) NSAttributedString *attributedString;
/// Where a character is.
- (NSRect)characterBoundsAtIndex:(NSInteger)index;
/// The character at a point, or -1.
- (NSInteger)characterIndexAtPoint:(NSPoint)point;
/// The text in a rectangle.
- (nullable PDFSelection *)selectionForRect:(NSRect)rect;
/// The word at a point.
- (nullable PDFSelection *)selectionForWordAtPoint:(NSPoint)point;
/// The line at a point.
- (nullable PDFSelection *)selectionForLineAtPoint:(NSPoint)point;
/// The text between two points.
- (nullable PDFSelection *)selectionFromPoint:(NSPoint)startPoint toPoint:(NSPoint)endPoint;
/// Some of the characters.
- (nullable PDFSelection *)selectionForRange:(NSRange)range;
/// A document with only this page, as data.
@property (readonly, nonatomic, nullable) NSData *dataRepresentation;
@end

/// Older ways to draw pages.
@interface PDFPage(PDFPageDeprecated)
/// Draws the page in the current context.
- (void)drawWithBox:(PDFDisplayBox)box API_DEPRECATED("No longer supported.", macos(10.4, 10.12));
/// Makes the current context draw in the space of the page.
- (void)transformContextForBox:(PDFDisplayBox)box API_DEPRECATED("No longer supported.", macos(10.5, 10.12));
@end

/// The size of the page.
__attribute__((visibility("default"))) extern const PDFPageImageInitializationOption PDFPageImageInitializationOptionMediaBox __attribute__((swift_name("mediaBox"))) API_AVAILABLE(macos(13.0), ios(16.0));
/// How far to turn it, in degrees.
__attribute__((visibility("default"))) extern const PDFPageImageInitializationOption PDFPageImageInitializationOptionRotation __attribute__((swift_name("rotation"))) API_AVAILABLE(macos(13.0), ios(16.0));
/// Whether a small image is made to fill the page.
__attribute__((visibility("default"))) extern const PDFPageImageInitializationOption PDFPageImageInitializationOptionUpscaleIfSmaller __attribute__((swift_name("upscaleIfSmaller"))) API_AVAILABLE(macos(13.0), ios(16.0));
/// How well to keep the image, from 0 to 1.
__attribute__((visibility("default"))) extern const PDFPageImageInitializationOption PDFPageImageInitializationOptionCompressionQuality __attribute__((swift_name("compressionQuality"))) API_AVAILABLE(macos(13.0), ios(16.0));

#ifdef __cplusplus
}
#endif
