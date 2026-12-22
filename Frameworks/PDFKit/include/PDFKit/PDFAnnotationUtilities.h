#pragma once
#include <os/availability.h>
#import <PDFKit/PDFKitPlatform.h>
#import <PDFKit/PDFAnnotation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) PDFLineStyle : NSInteger;
typedef enum PDFLineStyle PDFLineStyle;

enum PDFLineStyle : NSInteger {
    kPDFLineStyleNone = 0,
    kPDFLineStyleSquare = 1,
    kPDFLineStyleCircle = 2,
    kPDFLineStyleDiamond = 3,
    kPDFLineStyleOpenArrow = 4,
    kPDFLineStyleClosedArrow = 5
};
enum __attribute__((enum_extensibility(open))) PDFTextAnnotationIconType : NSInteger;
typedef enum PDFTextAnnotationIconType PDFTextAnnotationIconType;

enum PDFTextAnnotationIconType : NSInteger {
    kPDFTextAnnotationIconComment = 0,
    kPDFTextAnnotationIconKey = 1,
    kPDFTextAnnotationIconNote = 2,
    kPDFTextAnnotationIconHelp = 3,
    kPDFTextAnnotationIconNewParagraph = 4,
    kPDFTextAnnotationIconParagraph = 5,
    kPDFTextAnnotationIconInsert = 6
};
enum __attribute__((enum_extensibility(open))) PDFMarkupType : NSInteger;
typedef enum PDFMarkupType PDFMarkupType;

enum PDFMarkupType : NSInteger {
    kPDFMarkupTypeHighlight = 0,
    kPDFMarkupTypeStrikeOut = 1,
    kPDFMarkupTypeUnderline = 2,
    kPDFMarkupTypeRedact = 3
};
enum __attribute__((enum_extensibility(open))) PDFWidgetControlType : NSInteger;
typedef enum PDFWidgetControlType PDFWidgetControlType;

enum PDFWidgetControlType : NSInteger {
    kPDFWidgetUnknownControl = -1,
    kPDFWidgetPushButtonControl = 0,
    kPDFWidgetRadioButtonControl = 1,
    kPDFWidgetCheckBoxControl = 2
};
enum __attribute__((enum_extensibility(open))) PDFWidgetCellState : NSInteger;
typedef enum PDFWidgetCellState PDFWidgetCellState;

enum PDFWidgetCellState : NSInteger {
    kPDFWidgetMixedState = -1,
    kPDFWidgetOffState = 0,
    kPDFWidgetOnState = 1
};
__attribute__((visibility("default"))) extern PDFAnnotationSubtype PDFAnnotationSubtypeText API_AVAILABLE(macos(10.13));
__attribute__((visibility("default"))) extern PDFAnnotationSubtype PDFAnnotationSubtypeLink API_AVAILABLE(macos(10.13));
__attribute__((visibility("default"))) extern PDFAnnotationSubtype PDFAnnotationSubtypeFreeText API_AVAILABLE(macos(10.13));
__attribute__((visibility("default"))) extern PDFAnnotationSubtype PDFAnnotationSubtypeLine API_AVAILABLE(macos(10.13));
__attribute__((visibility("default"))) extern PDFAnnotationSubtype PDFAnnotationSubtypeSquare API_AVAILABLE(macos(10.13));
__attribute__((visibility("default"))) extern PDFAnnotationSubtype PDFAnnotationSubtypeCircle API_AVAILABLE(macos(10.13));
__attribute__((visibility("default"))) extern PDFAnnotationSubtype PDFAnnotationSubtypeHighlight API_AVAILABLE(macos(10.13));
__attribute__((visibility("default"))) extern PDFAnnotationSubtype PDFAnnotationSubtypeUnderline API_AVAILABLE(macos(10.13));
__attribute__((visibility("default"))) extern PDFAnnotationSubtype PDFAnnotationSubtypeStrikeOut API_AVAILABLE(macos(10.13));
__attribute__((visibility("default"))) extern PDFAnnotationSubtype PDFAnnotationSubtypeInk API_AVAILABLE(macos(10.13));
__attribute__((visibility("default"))) extern PDFAnnotationSubtype PDFAnnotationSubtypeStamp API_AVAILABLE(macos(10.13));
__attribute__((visibility("default"))) extern PDFAnnotationSubtype PDFAnnotationSubtypePopup API_AVAILABLE(macos(10.13));
__attribute__((visibility("default"))) extern PDFAnnotationSubtype PDFAnnotationSubtypeWidget API_AVAILABLE(macos(10.13));
typedef NSString *const PDFAnnotationWidgetSubtype __attribute__((swift_wrapper(enum)));
__attribute__((visibility("default"))) extern PDFAnnotationWidgetSubtype PDFAnnotationWidgetSubtypeButton API_AVAILABLE(macos(10.13));
__attribute__((visibility("default"))) extern PDFAnnotationWidgetSubtype PDFAnnotationWidgetSubtypeChoice API_AVAILABLE(macos(10.13));
__attribute__((visibility("default"))) extern PDFAnnotationWidgetSubtype PDFAnnotationWidgetSubtypeSignature API_AVAILABLE(macos(10.13));
__attribute__((visibility("default"))) extern PDFAnnotationWidgetSubtype PDFAnnotationWidgetSubtypeText API_AVAILABLE(macos(10.13));
typedef NSString *const PDFAnnotationLineEndingStyle __attribute__((swift_wrapper(enum)));
__attribute__((visibility("default"))) extern PDFAnnotationLineEndingStyle PDFAnnotationLineEndingStyleNone API_AVAILABLE(macos(10.13));
__attribute__((visibility("default"))) extern PDFAnnotationLineEndingStyle PDFAnnotationLineEndingStyleSquare API_AVAILABLE(macos(10.13));
__attribute__((visibility("default"))) extern PDFAnnotationLineEndingStyle PDFAnnotationLineEndingStyleCircle API_AVAILABLE(macos(10.13));
__attribute__((visibility("default"))) extern PDFAnnotationLineEndingStyle PDFAnnotationLineEndingStyleDiamond API_AVAILABLE(macos(10.13));
__attribute__((visibility("default"))) extern PDFAnnotationLineEndingStyle PDFAnnotationLineEndingStyleOpenArrow API_AVAILABLE(macos(10.13));
__attribute__((visibility("default"))) extern PDFAnnotationLineEndingStyle PDFAnnotationLineEndingStyleClosedArrow API_AVAILABLE(macos(10.13));
typedef NSString *const PDFAnnotationTextIconType __attribute__((swift_wrapper(enum)));
__attribute__((visibility("default"))) extern PDFAnnotationTextIconType PDFAnnotationTextIconTypeComment API_AVAILABLE(macos(10.13));
__attribute__((visibility("default"))) extern PDFAnnotationTextIconType PDFAnnotationTextIconTypeKey API_AVAILABLE(macos(10.13));
__attribute__((visibility("default"))) extern PDFAnnotationTextIconType PDFAnnotationTextIconTypeNote API_AVAILABLE(macos(10.13));
__attribute__((visibility("default"))) extern PDFAnnotationTextIconType PDFAnnotationTextIconTypeHelp API_AVAILABLE(macos(10.13));
__attribute__((visibility("default"))) extern PDFAnnotationTextIconType PDFAnnotationTextIconTypeNewParagraph API_AVAILABLE(macos(10.13));
__attribute__((visibility("default"))) extern PDFAnnotationTextIconType PDFAnnotationTextIconTypeParagraph API_AVAILABLE(macos(10.13));
__attribute__((visibility("default"))) extern PDFAnnotationTextIconType PDFAnnotationTextIconTypeInsert API_AVAILABLE(macos(10.13));
typedef NSString *const PDFAnnotationHighlightingMode __attribute__((swift_wrapper(enum)));
__attribute__((visibility("default"))) extern PDFAnnotationHighlightingMode PDFAnnotationHighlightingModeNone API_AVAILABLE(macos(10.13));
__attribute__((visibility("default"))) extern PDFAnnotationHighlightingMode PDFAnnotationHighlightingModeInvert API_AVAILABLE(macos(10.13));
__attribute__((visibility("default"))) extern PDFAnnotationHighlightingMode PDFAnnotationHighlightingModeOutline API_AVAILABLE(macos(10.13));
__attribute__((visibility("default"))) extern PDFAnnotationHighlightingMode PDFAnnotationHighlightingModePush API_AVAILABLE(macos(10.13));
@class PDFDestination;

@interface PDFAnnotation(PDFAnnotationUtilities)
@property (copy, nonatomic, nullable) NSFont *font;
@property (copy, nonatomic, nullable) NSColor *fontColor;
@property (copy, nonatomic, nullable) NSColor *interiorColor;
@property (nonatomic) NSTextAlignment alignment;
@property (nonatomic) NSPoint startPoint;
@property (nonatomic) NSPoint endPoint;
@property (nonatomic) PDFLineStyle startLineStyle;
@property (nonatomic) PDFLineStyle endLineStyle;
+ (PDFLineStyle)lineStyleFromName:(nonnull NSString *)name;
+ (nonnull NSString *)nameForLineStyle:(PDFLineStyle)style;
@property (nonatomic) PDFTextAnnotationIconType iconType;
@property (copy, nonatomic, nullable) NSArray<NSValue *> *quadrilateralPoints;
@property (nonatomic) PDFMarkupType markupType;
@property (copy, nonatomic) PDFAnnotationWidgetSubtype _Nonnull widgetFieldType;
@property (nonatomic) PDFWidgetControlType widgetControlType;
@property (getter=isMultiline, nonatomic) BOOL multiline;
@property (readonly, getter=isActivatableTextField) BOOL activatableTextField;
@property (readonly, nonatomic) BOOL isPasswordField;
@property (getter=hasComb, nonatomic) BOOL comb;
@property (nonatomic) NSInteger maximumLength;
@property (copy, nonatomic, nullable) NSString *widgetStringValue;
@property (copy, nonatomic, nullable) NSString *widgetDefaultStringValue;
@property (nonatomic) BOOL allowsToggleToOff;
@property (nonatomic) BOOL radiosInUnison;
@property (getter=isReadOnly, nonatomic) BOOL readOnly;
@property (getter=isListChoice, nonatomic) BOOL listChoice;
@property (copy, nonatomic, nullable) NSArray<NSString *> *choices;
@property (copy, nonatomic, nullable) NSArray<NSString *> *values;
@property (nonatomic) PDFWidgetCellState buttonWidgetState;
@property (copy, nonatomic) NSString * _Nonnull buttonWidgetStateString;
@property (getter=isOpen, nonatomic) BOOL open;
@property (readonly, nonatomic, nullable) NSArray<NSBezierPath *> *paths;
- (void)addBezierPath:(nonnull NSBezierPath *)path;
- (void)removeBezierPath:(nonnull NSBezierPath *)path;
@property (nonatomic, strong, nullable) PDFDestination *destination;
@property (copy, nonatomic, nullable) NSURL *URL;
@property (copy, nonatomic, nullable) NSString *fieldName;
@property (copy, nonatomic, nullable) NSString *caption;
@property (copy, nonatomic, nullable) NSColor *backgroundColor;
@property (copy, nonatomic, nullable) NSString *stampName;
@end

#ifdef __cplusplus
}
#endif
