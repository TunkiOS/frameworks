#pragma once
#include <os/availability.h>
#import <PDFKit/PDFKitPlatform.h>
#import <PDFKit/PDFAnnotation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) PDFLineStyle : NSInteger;
typedef enum PDFLineStyle PDFLineStyle;

/// The shape at the end of a line.
enum PDFLineStyle : NSInteger {
    /// Nothing.
    kPDFLineStyleNone = 0,
    /// A square.
    kPDFLineStyleSquare = 1,
    /// A circle.
    kPDFLineStyleCircle = 2,
    /// A diamond.
    kPDFLineStyleDiamond = 3,
    /// The two strokes of an arrow.
    kPDFLineStyleOpenArrow = 4,
    /// The triangle of an arrow.
    kPDFLineStyleClosedArrow = 5
};
enum __attribute__((enum_extensibility(open))) PDFTextAnnotationIconType : NSInteger;
typedef enum PDFTextAnnotationIconType PDFTextAnnotationIconType;

/// The icon of a note.
enum PDFTextAnnotationIconType : NSInteger {
    /// A speech bubble.
    kPDFTextAnnotationIconComment = 0,
    /// A key.
    kPDFTextAnnotationIconKey = 1,
    /// A sheet of paper.
    kPDFTextAnnotationIconNote = 2,
    /// A question mark.
    kPDFTextAnnotationIconHelp = 3,
    /// The sign for a new paragraph.
    kPDFTextAnnotationIconNewParagraph = 4,
    /// The sign for a paragraph.
    kPDFTextAnnotationIconParagraph = 5,
    /// The sign for something to add.
    kPDFTextAnnotationIconInsert = 6
};
enum __attribute__((enum_extensibility(open))) PDFMarkupType : NSInteger;
typedef enum PDFMarkupType PDFMarkupType;

/// How text is marked.
enum PDFMarkupType : NSInteger {
    /// With a color behind it.
    kPDFMarkupTypeHighlight = 0,
    /// With a line through it.
    kPDFMarkupTypeStrikeOut = 1,
    /// With a line under it.
    kPDFMarkupTypeUnderline = 2,
    /// To be removed from the document.
    kPDFMarkupTypeRedact = 3
};
enum __attribute__((enum_extensibility(open))) PDFWidgetControlType : NSInteger;
typedef enum PDFWidgetControlType PDFWidgetControlType;

/// What kind of button a field is.
enum PDFWidgetControlType : NSInteger {
    /// Not a button.
    kPDFWidgetUnknownControl = -1,
    /// A button to press.
    kPDFWidgetPushButtonControl = 0,
    /// One of several of which one is on.
    kPDFWidgetRadioButtonControl = 1,
    /// One that is on or off.
    kPDFWidgetCheckBoxControl = 2
};
enum __attribute__((enum_extensibility(open))) PDFWidgetCellState : NSInteger;
typedef enum PDFWidgetCellState PDFWidgetCellState;

/// Whether a button is on.
enum PDFWidgetCellState : NSInteger {
    /// Partly.
    kPDFWidgetMixedState = -1,
    /// It is off.
    kPDFWidgetOffState = 0,
    /// It is on.
    kPDFWidgetOnState = 1
};
/// A note.
__attribute__((visibility("default"))) extern PDFAnnotationSubtype PDFAnnotationSubtypeText API_AVAILABLE(macos(10.13));
/// A link.
__attribute__((visibility("default"))) extern PDFAnnotationSubtype PDFAnnotationSubtypeLink API_AVAILABLE(macos(10.13));
/// Text on the page.
__attribute__((visibility("default"))) extern PDFAnnotationSubtype PDFAnnotationSubtypeFreeText API_AVAILABLE(macos(10.13));
/// A line.
__attribute__((visibility("default"))) extern PDFAnnotationSubtype PDFAnnotationSubtypeLine API_AVAILABLE(macos(10.13));
/// A rectangle.
__attribute__((visibility("default"))) extern PDFAnnotationSubtype PDFAnnotationSubtypeSquare API_AVAILABLE(macos(10.13));
/// An ellipse.
__attribute__((visibility("default"))) extern PDFAnnotationSubtype PDFAnnotationSubtypeCircle API_AVAILABLE(macos(10.13));
/// Text with a color behind it.
__attribute__((visibility("default"))) extern PDFAnnotationSubtype PDFAnnotationSubtypeHighlight API_AVAILABLE(macos(10.13));
/// Text with a line under it.
__attribute__((visibility("default"))) extern PDFAnnotationSubtype PDFAnnotationSubtypeUnderline API_AVAILABLE(macos(10.13));
/// Text with a line through it.
__attribute__((visibility("default"))) extern PDFAnnotationSubtype PDFAnnotationSubtypeStrikeOut API_AVAILABLE(macos(10.13));
/// Lines drawn by hand.
__attribute__((visibility("default"))) extern PDFAnnotationSubtype PDFAnnotationSubtypeInk API_AVAILABLE(macos(10.13));
/// A stamp.
__attribute__((visibility("default"))) extern PDFAnnotationSubtype PDFAnnotationSubtypeStamp API_AVAILABLE(macos(10.13));
/// The window of a note.
__attribute__((visibility("default"))) extern PDFAnnotationSubtype PDFAnnotationSubtypePopup API_AVAILABLE(macos(10.13));
/// A field of a form.
__attribute__((visibility("default"))) extern PDFAnnotationSubtype PDFAnnotationSubtypeWidget API_AVAILABLE(macos(10.13));
/// What kind of field there is.
typedef NSString *const PDFAnnotationWidgetSubtype __attribute__((swift_wrapper(enum)));
/// A button, check box or radio button.
__attribute__((visibility("default"))) extern PDFAnnotationWidgetSubtype PDFAnnotationWidgetSubtypeButton API_AVAILABLE(macos(10.13));
/// A list or menu.
__attribute__((visibility("default"))) extern PDFAnnotationWidgetSubtype PDFAnnotationWidgetSubtypeChoice API_AVAILABLE(macos(10.13));
/// A signature.
__attribute__((visibility("default"))) extern PDFAnnotationWidgetSubtype PDFAnnotationWidgetSubtypeSignature API_AVAILABLE(macos(10.13));
/// Text.
__attribute__((visibility("default"))) extern PDFAnnotationWidgetSubtype PDFAnnotationWidgetSubtypeText API_AVAILABLE(macos(10.13));
/// The shape at the end of a line, as it is called in the file.
typedef NSString *const PDFAnnotationLineEndingStyle __attribute__((swift_wrapper(enum)));
/// Nothing.
__attribute__((visibility("default"))) extern PDFAnnotationLineEndingStyle PDFAnnotationLineEndingStyleNone API_AVAILABLE(macos(10.13));
/// A square.
__attribute__((visibility("default"))) extern PDFAnnotationLineEndingStyle PDFAnnotationLineEndingStyleSquare API_AVAILABLE(macos(10.13));
/// A circle.
__attribute__((visibility("default"))) extern PDFAnnotationLineEndingStyle PDFAnnotationLineEndingStyleCircle API_AVAILABLE(macos(10.13));
/// A diamond.
__attribute__((visibility("default"))) extern PDFAnnotationLineEndingStyle PDFAnnotationLineEndingStyleDiamond API_AVAILABLE(macos(10.13));
/// The two strokes of an arrow.
__attribute__((visibility("default"))) extern PDFAnnotationLineEndingStyle PDFAnnotationLineEndingStyleOpenArrow API_AVAILABLE(macos(10.13));
/// The triangle of an arrow.
__attribute__((visibility("default"))) extern PDFAnnotationLineEndingStyle PDFAnnotationLineEndingStyleClosedArrow API_AVAILABLE(macos(10.13));
/// The icon of a note, as it is called in the file.
typedef NSString *const PDFAnnotationTextIconType __attribute__((swift_wrapper(enum)));
/// A speech bubble.
__attribute__((visibility("default"))) extern PDFAnnotationTextIconType PDFAnnotationTextIconTypeComment API_AVAILABLE(macos(10.13));
/// A key.
__attribute__((visibility("default"))) extern PDFAnnotationTextIconType PDFAnnotationTextIconTypeKey API_AVAILABLE(macos(10.13));
/// A sheet of paper.
__attribute__((visibility("default"))) extern PDFAnnotationTextIconType PDFAnnotationTextIconTypeNote API_AVAILABLE(macos(10.13));
/// A question mark.
__attribute__((visibility("default"))) extern PDFAnnotationTextIconType PDFAnnotationTextIconTypeHelp API_AVAILABLE(macos(10.13));
/// The sign for a new paragraph.
__attribute__((visibility("default"))) extern PDFAnnotationTextIconType PDFAnnotationTextIconTypeNewParagraph API_AVAILABLE(macos(10.13));
/// The sign for a paragraph.
__attribute__((visibility("default"))) extern PDFAnnotationTextIconType PDFAnnotationTextIconTypeParagraph API_AVAILABLE(macos(10.13));
/// The sign for something to add.
__attribute__((visibility("default"))) extern PDFAnnotationTextIconType PDFAnnotationTextIconTypeInsert API_AVAILABLE(macos(10.13));
/// How a button or link looks while the mouse is down.
typedef NSString *const PDFAnnotationHighlightingMode __attribute__((swift_wrapper(enum)));
/// The same.
__attribute__((visibility("default"))) extern PDFAnnotationHighlightingMode PDFAnnotationHighlightingModeNone API_AVAILABLE(macos(10.13));
/// With its colors inverted.
__attribute__((visibility("default"))) extern PDFAnnotationHighlightingMode PDFAnnotationHighlightingModeInvert API_AVAILABLE(macos(10.13));
/// With its border inverted.
__attribute__((visibility("default"))) extern PDFAnnotationHighlightingMode PDFAnnotationHighlightingModeOutline API_AVAILABLE(macos(10.13));
/// As if it was pressed down.
__attribute__((visibility("default"))) extern PDFAnnotationHighlightingMode PDFAnnotationHighlightingModePush API_AVAILABLE(macos(10.13));
@class PDFDestination;

/// What only some kinds of annotations have.
@interface PDFAnnotation(PDFAnnotationUtilities)
/// The font of the text.
@property (copy, nonatomic, nullable) NSFont *font;
/// The color of the text.
@property (copy, nonatomic, nullable) NSColor *fontColor;
/// The color inside a shape or the ends of a line.
@property (copy, nonatomic, nullable) NSColor *interiorColor;
/// How the text is aligned.
@property (nonatomic) NSTextAlignment alignment;
/// Where a line starts, from the lower left corner of the annotation.
@property (nonatomic) NSPoint startPoint;
/// Where a line ends, from the lower left corner of the annotation.
@property (nonatomic) NSPoint endPoint;
/// The shape at the start of a line.
@property (nonatomic) PDFLineStyle startLineStyle;
/// The shape at the end of a line.
@property (nonatomic) PDFLineStyle endLineStyle;
/// The shape that a name in a file stands for.
+ (PDFLineStyle)lineStyleFromName:(nonnull NSString *)name;
/// The name of a shape in a file.
+ (nonnull NSString *)nameForLineStyle:(PDFLineStyle)style;
/// The icon of a note.
@property (nonatomic) PDFTextAnnotationIconType iconType;
/// The corners of the areas that are marked, four for each.
@property (copy, nonatomic, nullable) NSArray<NSValue *> *quadrilateralPoints;
/// How text is marked.
@property (nonatomic) PDFMarkupType markupType;
/// What kind of field it is.
@property (copy, nonatomic) PDFAnnotationWidgetSubtype _Nonnull widgetFieldType;
/// What kind of button it is.
@property (nonatomic) PDFWidgetControlType widgetControlType;
/// Whether a field for text has several lines.
@property (getter=isMultiline, nonatomic) BOOL multiline;
/// Whether the user can type in the field.
@property (readonly, getter=isActivatableTextField) BOOL activatableTextField;
/// Whether what is typed isn't shown.
@property (readonly, nonatomic) BOOL isPasswordField;
/// Whether each letter has a box of its own.
@property (getter=hasComb, nonatomic) BOOL comb;
/// How long the text of a field can be, or 0 for any length.
@property (nonatomic) NSInteger maximumLength;
/// What is in a field.
@property (copy, nonatomic, nullable) NSString *widgetStringValue;
/// What a field has when the form is reset.
@property (copy, nonatomic, nullable) NSString *widgetDefaultStringValue;
/// Whether a radio button can be turned off by a click.
@property (nonatomic) BOOL allowsToggleToOff;
/// Whether radio buttons with the same value turn on together.
@property (nonatomic) BOOL radiosInUnison;
/// Whether the user can't change the field.
@property (getter=isReadOnly, nonatomic) BOOL readOnly;
/// Whether it is a list, not a menu.
@property (getter=isListChoice, nonatomic) BOOL listChoice;
/// What the user can choose from.
@property (copy, nonatomic, nullable) NSArray<NSString *> *choices;
/// What stands for each choice in the file.
@property (copy, nonatomic, nullable) NSArray<NSString *> *values;
/// Whether a button is on.
@property (nonatomic) PDFWidgetCellState buttonWidgetState;
/// The value of the field while the button is on.
@property (copy, nonatomic) NSString * _Nonnull buttonWidgetStateString;
/// Whether the window of a note is open.
@property (getter=isOpen, nonatomic) BOOL open;
/// The lines of a drawing.
@property (readonly, nonatomic, nullable) NSArray<NSBezierPath *> *paths;
/// Adds a line to a drawing.
- (void)addBezierPath:(nonnull NSBezierPath *)path;
/// Removes a line from a drawing.
- (void)removeBezierPath:(nonnull NSBezierPath *)path;
/// The place in the document that a link goes to.
@property (nonatomic, strong, nullable) PDFDestination *destination;
/// The URL that a link opens.
@property (copy, nonatomic, nullable) NSURL *URL;
/// The name of a field. Fields with the same name have the same value.
@property (copy, nonatomic, nullable) NSString *fieldName;
/// The text on a button.
@property (copy, nonatomic, nullable) NSString *caption;
/// The color behind a field.
@property (copy, nonatomic, nullable) NSColor *backgroundColor;
/// Which stamp it is.
@property (copy, nonatomic, nullable) NSString *stampName;
@end

#ifdef __cplusplus
}
#endif
