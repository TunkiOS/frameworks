#pragma once
#include <os/availability.h>
#import <PDFKit/PDFKitPlatform.h>

@class PDFBorderPrivateVars;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) PDFBorderStyle : NSInteger;
typedef enum PDFBorderStyle PDFBorderStyle API_AVAILABLE(macos(10.4));

/// How a border is drawn.
enum PDFBorderStyle : NSInteger {
    /// As a line.
    kPDFBorderStyleSolid = 0,
    /// As dashes.
    kPDFBorderStyleDashed = 1,
    /// As if the inside was higher.
    kPDFBorderStyleBeveled = 2,
    /// As if the inside was lower.
    kPDFBorderStyleInset = 3,
    /// Only at the bottom.
    kPDFBorderStyleUnderline = 4
};
/// The name of a value in a border's dictionary.
typedef NSString *const PDFBorderKey __attribute__((swift_wrapper(enum)));
/// How wide it is (`W`).
__attribute__((visibility("default"))) extern PDFBorderKey PDFBorderKeyLineWidth API_AVAILABLE(macos(10.13));
/// How it is drawn (`S`).
__attribute__((visibility("default"))) extern PDFBorderKey PDFBorderKeyStyle API_AVAILABLE(macos(10.13));
/// The lengths of dashes and gaps (`D`).
__attribute__((visibility("default"))) extern PDFBorderKey PDFBorderKeyDashPattern API_AVAILABLE(macos(10.13));

/// The border of an annotation.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.4))
@interface PDFBorder : NSObject <NSCopying, NSCoding> {
@private
    PDFBorderPrivateVars *_private;
}
/// How it is drawn.
@property (nonatomic) PDFBorderStyle style;
/// How wide it is in points.
@property (nonatomic) CGFloat lineWidth;
/// The lengths of dashes and gaps.
@property (copy, nonatomic, nullable) NSArray *dashPattern;
/// All values as they are in the file.
@property (readonly, copy, nonatomic) NSDictionary * _Nonnull borderKeyValues;
/// Draws the border in the current context.
- (void)drawInRect:(NSRect)rect;
@end

#ifdef __cplusplus
}
#endif
