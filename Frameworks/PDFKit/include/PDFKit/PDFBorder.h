#pragma once
#include <os/availability.h>
#import <PDFKit/PDFKitPlatform.h>

@class PDFBorderPrivateVars;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) PDFBorderStyle : NSInteger;
typedef enum PDFBorderStyle PDFBorderStyle API_AVAILABLE(macos(10.4));

enum PDFBorderStyle : NSInteger {
    kPDFBorderStyleSolid = 0,
    kPDFBorderStyleDashed = 1,
    kPDFBorderStyleBeveled = 2,
    kPDFBorderStyleInset = 3,
    kPDFBorderStyleUnderline = 4
};
typedef NSString *const PDFBorderKey __attribute__((swift_wrapper(enum)));
__attribute__((visibility("default"))) extern PDFBorderKey PDFBorderKeyLineWidth API_AVAILABLE(macos(10.13));
__attribute__((visibility("default"))) extern PDFBorderKey PDFBorderKeyStyle API_AVAILABLE(macos(10.13));
__attribute__((visibility("default"))) extern PDFBorderKey PDFBorderKeyDashPattern API_AVAILABLE(macos(10.13));

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.4))
@interface PDFBorder : NSObject <NSCopying, NSCoding> {
@private
    PDFBorderPrivateVars *_private;
}
@property (nonatomic) PDFBorderStyle style;
@property (nonatomic) CGFloat lineWidth;
@property (copy, nonatomic, nullable) NSArray *dashPattern;
@property (readonly, copy, nonatomic) NSDictionary * _Nonnull borderKeyValues;
- (void)drawInRect:(NSRect)rect;
@end

#ifdef __cplusplus
}
#endif
