#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>

NS_ASSUME_NONNULL_BEGIN

@class UIImage;

CF_EXTERN_C_BEGIN

/// The context drawing goes to now, or NULL when nothing is being drawn into.
CG_EXTERN CGContextRef _Nullable UIGraphicsGetCurrentContext(void) CF_RETURNS_NOT_RETAINED;
/// Makes a context the current one, over the ones pushed before it.
CG_EXTERN void UIGraphicsPushContext(CGContextRef context);
/// Takes the current context off, making the one below it current again.
CG_EXTERN void UIGraphicsPopContext(void);

/// Starts a bitmap context of a size in points at scale 1, not opaque, and makes it current.
CG_EXTERN void UIGraphicsBeginImageContext(CGSize size);
/// Starts a bitmap context; a scale of 0 means the screen's. Its origin is at the top left.
CG_EXTERN void UIGraphicsBeginImageContextWithOptions(CGSize size, BOOL opaque, CGFloat scale);
/// An image of what has been drawn in the current image context, or nil without one.
CG_EXTERN UIImage * _Nullable UIGraphicsGetImageFromCurrentImageContext(void);
/// Ends the current image context.
CG_EXTERN void UIGraphicsEndImageContext(void);

/// Fills a rectangle with the current fill color, replacing what is there.
CG_EXTERN void UIRectFill(CGRect rect);
/// Fills a rectangle with the current fill color in a blend mode.
CG_EXTERN void UIRectFillUsingBlendMode(CGRect rect, CGBlendMode blendMode);
/// Draws a one-point frame inside a rectangle with the current stroke color.
CG_EXTERN void UIRectFrame(CGRect rect);
/// Draws a one-point frame inside a rectangle in a blend mode.
CG_EXTERN void UIRectFrameUsingBlendMode(CGRect rect, CGBlendMode blendMode);
/// Limits later drawing in the current context to a rectangle.
CG_EXTERN void UIRectClip(CGRect rect);

/// Starts a PDF context that writes into the data; empty bounds give US Letter pages.
CG_EXTERN void UIGraphicsBeginPDFContextToData(NSMutableData *data, CGRect bounds, NSDictionary * _Nullable documentInfo);
/// Starts a PDF context that writes a file; raises when the file cannot be made.
CG_EXTERN BOOL UIGraphicsBeginPDFContextToFile(NSString *path, CGRect bounds, NSDictionary * _Nullable documentInfo);
/// Ends the current page, if any, and begins one of the context's bounds.
CG_EXTERN void UIGraphicsBeginPDFPage(void);
/// Ends the current page, if any, and begins one of the bounds.
CG_EXTERN void UIGraphicsBeginPDFPageWithInfo(CGRect bounds, NSDictionary * _Nullable pageInfo);
/// Ends the page and the document and makes the context before it current.
CG_EXTERN void UIGraphicsEndPDFContext(void);
/// The bounds of the current PDF page, or zero with no PDF context.
CG_EXTERN CGRect UIGraphicsGetPDFContextBounds(void);
/// Makes a rectangle of the current page a link to a URL.
CG_EXTERN void UIGraphicsSetPDFContextURLForRect(NSURL *url, CGRect rect);
/// Names a point of the current page as a destination.
CG_EXTERN void UIGraphicsAddPDFContextDestinationAtPoint(NSString *name, CGPoint point);
/// Makes a rectangle of the current page a link to a named destination.
CG_EXTERN void UIGraphicsSetPDFContextDestinationForRect(NSString *name, CGRect rect);

CF_EXTERN_C_END

NS_ASSUME_NONNULL_END
