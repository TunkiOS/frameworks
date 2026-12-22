#pragma once
#include <os/availability.h>
#import <PDFKit/PDFKitPlatform.h>
#import <PDFKit/PDFPage.h>
#import <PDFKit/PDFAction.h>

/// What kind of annotation there is.
typedef NSString *const PDFAnnotationSubtype __attribute__((swift_wrapper(enum)));
/// The name of a value in an annotation's dictionary.
typedef NSString *const PDFAnnotationKey __attribute__((swift_wrapper(enum)));

#ifdef __cplusplus
extern "C" {
#endif

/// What the annotation looks like (`AP`).
__attribute__((visibility("default"))) extern PDFAnnotationKey PDFAnnotationKeyAppearanceDictionary API_AVAILABLE(macos(10.13));
/// Which of its looks is shown (`AS`).
__attribute__((visibility("default"))) extern PDFAnnotationKey PDFAnnotationKeyAppearanceState API_AVAILABLE(macos(10.13));
/// The border (`Border`).
__attribute__((visibility("default"))) extern PDFAnnotationKey PDFAnnotationKeyBorder API_AVAILABLE(macos(10.13));
/// The color (`C`).
__attribute__((visibility("default"))) extern PDFAnnotationKey PDFAnnotationKeyColor API_AVAILABLE(macos(10.13));
/// The text (`Contents`).
__attribute__((visibility("default"))) extern PDFAnnotationKey PDFAnnotationKeyContents API_AVAILABLE(macos(10.13));
/// Flags, such as for hidden ones (`F`).
__attribute__((visibility("default"))) extern PDFAnnotationKey PDFAnnotationKeyFlags API_AVAILABLE(macos(10.13));
/// When it was last changed (`M`).
__attribute__((visibility("default"))) extern PDFAnnotationKey PDFAnnotationKeyDate API_AVAILABLE(macos(10.13));
/// What tells it from others on its page (`NM`).
__attribute__((visibility("default"))) extern PDFAnnotationKey PDFAnnotationKeyName API_AVAILABLE(macos(10.13));
/// The page that it is on (`P`).
__attribute__((visibility("default"))) extern PDFAnnotationKey PDFAnnotationKeyPage API_AVAILABLE(macos(10.13));
/// Where on the page it is (`Rect`).
__attribute__((visibility("default"))) extern PDFAnnotationKey PDFAnnotationKeyRect API_AVAILABLE(macos(10.13));
/// What kind of annotation it is (`Subtype`).
__attribute__((visibility("default"))) extern PDFAnnotationKey PDFAnnotationKeySubtype API_AVAILABLE(macos(10.13));
/// What happens on a click (`A`).
__attribute__((visibility("default"))) extern PDFAnnotationKey PDFAnnotationKeyAction API_AVAILABLE(macos(10.13));
/// What happens at other times (`AA`).
__attribute__((visibility("default"))) extern PDFAnnotationKey PDFAnnotationKeyAdditionalActions API_AVAILABLE(macos(10.13));
/// The width and dashes of the border (`BS`).
__attribute__((visibility("default"))) extern PDFAnnotationKey PDFAnnotationKeyBorderStyle API_AVAILABLE(macos(10.13));
/// The font, size and color of the text (`DA`).
__attribute__((visibility("default"))) extern PDFAnnotationKey PDFAnnotationKeyDefaultAppearance API_AVAILABLE(macos(10.13));
/// Where a link goes (`Dest`).
__attribute__((visibility("default"))) extern PDFAnnotationKey PDFAnnotationKeyDestination API_AVAILABLE(macos(10.13));
/// How it looks while the mouse is down (`H`).
__attribute__((visibility("default"))) extern PDFAnnotationKey PDFAnnotationKeyHighlightingMode API_AVAILABLE(macos(10.13));
/// The lines of a drawing (`InkList`).
__attribute__((visibility("default"))) extern PDFAnnotationKey PDFAnnotationKeyInklist API_AVAILABLE(macos(10.13));
/// The color inside a shape (`IC`).
__attribute__((visibility("default"))) extern PDFAnnotationKey PDFAnnotationKeyInteriorColor API_AVAILABLE(macos(10.13));
/// The ends of a line (`L`).
__attribute__((visibility("default"))) extern PDFAnnotationKey PDFAnnotationKeyLinePoints API_AVAILABLE(macos(10.13));
/// The shapes at the ends of a line (`LE`).
__attribute__((visibility("default"))) extern PDFAnnotationKey PDFAnnotationKeyLineEndingStyles API_AVAILABLE(macos(10.13));
/// The icon of a note or stamp (`Name`).
__attribute__((visibility("default"))) extern PDFAnnotationKey PDFAnnotationKeyIconName API_AVAILABLE(macos(10.13));
/// Whether a note is open (`Open`).
__attribute__((visibility("default"))) extern PDFAnnotationKey PDFAnnotationKeyOpen API_AVAILABLE(macos(10.13));
/// The annotation that this one belongs to (`Parent`).
__attribute__((visibility("default"))) extern PDFAnnotationKey PDFAnnotationKeyParent API_AVAILABLE(macos(10.13));
/// The window of a note (`Popup`).
__attribute__((visibility("default"))) extern PDFAnnotationKey PDFAnnotationKeyPopup API_AVAILABLE(macos(10.13));
/// How the text is aligned (`Q`).
__attribute__((visibility("default"))) extern PDFAnnotationKey PDFAnnotationKeyQuadding API_AVAILABLE(macos(10.13));
/// The corners of the areas that are marked (`QuadPoints`).
__attribute__((visibility("default"))) extern PDFAnnotationKey PDFAnnotationKeyQuadPoints API_AVAILABLE(macos(10.13));
/// Who wrote it, or the name of a field (`T`).
__attribute__((visibility("default"))) extern PDFAnnotationKey PDFAnnotationKeyTextLabel API_AVAILABLE(macos(10.13));
/// The text of a button while the mouse is down (`AC`).
__attribute__((visibility("default"))) extern PDFAnnotationKey PDFAnnotationKeyWidgetDownCaption API_AVAILABLE(macos(10.13));
/// The color of a field's border (`BC`).
__attribute__((visibility("default"))) extern PDFAnnotationKey PDFAnnotationKeyWidgetBorderColor API_AVAILABLE(macos(10.13));
/// The color behind a field (`BG`).
__attribute__((visibility("default"))) extern PDFAnnotationKey PDFAnnotationKeyWidgetBackgroundColor API_AVAILABLE(macos(10.13));
/// The text of a button (`CA`).
__attribute__((visibility("default"))) extern PDFAnnotationKey PDFAnnotationKeyWidgetCaption API_AVAILABLE(macos(10.13));
/// What a field has when a form is reset (`DV`).
__attribute__((visibility("default"))) extern PDFAnnotationKey PDFAnnotationKeyWidgetDefaultValue API_AVAILABLE(macos(10.13));
/// How a field behaves (`Ff`).
__attribute__((visibility("default"))) extern PDFAnnotationKey PDFAnnotationKeyWidgetFieldFlags API_AVAILABLE(macos(10.13));
/// What kind of field it is (`FT`).
__attribute__((visibility("default"))) extern PDFAnnotationKey PDFAnnotationKeyWidgetFieldType API_AVAILABLE(macos(10.13));
/// The colors and texts of a field (`MK`).
__attribute__((visibility("default"))) extern PDFAnnotationKey PDFAnnotationKeyWidgetAppearanceDictionary API_AVAILABLE(macos(10.13));
/// How long a field's text can be (`MaxLen`).
__attribute__((visibility("default"))) extern PDFAnnotationKey PDFAnnotationKeyWidgetMaxLen API_AVAILABLE(macos(10.13));
/// What can be chosen in a list (`Opt`).
__attribute__((visibility("default"))) extern PDFAnnotationKey PDFAnnotationKeyWidgetOptions API_AVAILABLE(macos(10.13));
/// How far a field is turned (`R`).
__attribute__((visibility("default"))) extern PDFAnnotationKey PDFAnnotationKeyWidgetRotation API_AVAILABLE(macos(10.13));
/// The text of a button while the mouse is over it (`RC`).
__attribute__((visibility("default"))) extern PDFAnnotationKey PDFAnnotationKeyWidgetRolloverCaption API_AVAILABLE(macos(10.13));
/// The name of a field for people (`TU`).
__attribute__((visibility("default"))) extern PDFAnnotationKey PDFAnnotationKeyWidgetTextLabelUI API_AVAILABLE(macos(10.13));
/// What is in a field (`V`).
__attribute__((visibility("default"))) extern PDFAnnotationKey PDFAnnotationKeyWidgetValue API_AVAILABLE(macos(10.13));
@class PDFAction;
@class PDFBorder;
@class PDFPage;
@class PDFAnnotationPopup;

/// Something on a page that isn't part of it, such as a note, a link or a field.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.4))
@interface PDFAnnotation : NSObject <NSCopying, NSCoding>
/// Makes an annotation of a kind, with values for its dictionary.
- (nonnull instancetype)initWithBounds:(NSRect)bounds forType:(nonnull PDFAnnotationSubtype)annotationType withProperties:(nullable NSDictionary *)properties API_AVAILABLE(macos(10.13)) __attribute__((objc_designated_initializer));
/// The page that it is on.
@property (nonatomic, weak, nullable) PDFPage *page;
/// What kind of annotation it is.
@property (copy, nonatomic, nullable) NSString *type;
/// Where on the page it is.
@property (nonatomic) NSRect bounds;
/// Whether it is shown.
@property (nonatomic) BOOL shouldDisplay;
/// Whether it is printed.
@property (nonatomic) BOOL shouldPrint;
/// When it was last changed.
@property (copy, nonatomic, nullable) NSDate *modificationDate API_AVAILABLE(macos(10.5));
/// Who made it.
@property (copy, nonatomic, nullable) NSString *userName API_AVAILABLE(macos(10.5));
/// The window of a note.
@property (nonatomic, strong, nullable) PDFAnnotation *popup API_AVAILABLE(macos(10.5));
/// Its border, or nil.
@property (nonatomic, strong, nullable) PDFBorder *border API_AVAILABLE(macos(10.4));
/// Its color.
@property (copy, nonatomic) NSColor *color API_AVAILABLE(macos(10.4));
/// Its text.
@property (copy, nonatomic, nullable) NSString *contents API_AVAILABLE(macos(10.5));
/// What happens on a click.
@property (nonatomic, strong, nullable) PDFAction *action API_AVAILABLE(macos(10.5));
/// Whether the file says what it looks like.
@property (readonly, nonatomic) BOOL hasAppearanceStream;
/// Whether it is drawn as if the mouse was down on it.
@property (getter=isHighlighted, nonatomic) BOOL highlighted API_AVAILABLE(macos(10.13));
/// Draws it in the space of its page.
- (void)drawWithBox:(PDFDisplayBox)box inContext:(nonnull CGContextRef)context API_AVAILABLE(macos(10.12));
/// Sets a value of its dictionary, and returns whether that worked.
- (BOOL)setValue:(nonnull id)value forAnnotationKey:(nonnull PDFAnnotationKey)key API_AVAILABLE(macos(10.12));
/// Sets a value of its dictionary to true or false.
- (BOOL)setBoolean:(BOOL)value forAnnotationKey:(nonnull PDFAnnotationKey)key API_AVAILABLE(macos(10.12));
/// Sets a value of its dictionary to a rectangle.
- (BOOL)setRect:(NSRect)value forAnnotationKey:(nonnull PDFAnnotationKey)key API_AVAILABLE(macos(10.12));
/// All values of its dictionary.
@property (readonly, copy, nonatomic) NSDictionary *annotationKeyValues API_AVAILABLE(macos(10.13));
/// A value of its dictionary, or nil.
- (nullable id)valueForAnnotationKey:(nonnull PDFAnnotationKey)key API_AVAILABLE(macos(10.12));
/// Removes a value from its dictionary.
- (void)removeValueForAnnotationKey:(nonnull PDFAnnotationKey)key API_AVAILABLE(macos(10.12));
@end

/// Older ways to use annotations.
@interface PDFAnnotation(PDFAnnotationDeprecated)
/// Makes an annotation from a dictionary.
- (nonnull instancetype)initWithDictionary:(nonnull NSDictionary *)dictionary forPage:(nullable PDFPage *)page API_DEPRECATED("No longer supported.", macos(10.12, 10.13));
/// Makes an annotation of no kind.
- (nonnull instancetype)initWithBounds:(NSRect)bounds API_DEPRECATED("No longer supported.", macos(10.4, 10.12));
/// The text to show while the mouse is over it.
@property (readonly, nonatomic, nullable) NSString *toolTip API_DEPRECATED("No longer supported.", macos(10.5, 10.12));
/// What happens on a click. `action` has taken its place.
@property (nonatomic, strong, nullable) PDFAction *mouseUpAction API_DEPRECATED("No longer supported.", macos(10.5, 10.13));
/// Forgets what the file says it looks like.
- (void)removeAllAppearanceStreams API_DEPRECATED("No longer supported.", macos(10.5, 10.12));
/// Draws it in the current context.
- (void)drawWithBox:(PDFDisplayBox)box API_DEPRECATED("No longer supported.", macos(10.4, 10.12));
@end

/// What the annotation looks like (`AP`).
__attribute__((visibility("default"))) extern PDFAnnotationKey kPDFAnnotationKey_AppearanceDictionary API_DEPRECATED("No longer supported.", macos(10.12, 10.13));
/// Which of its looks is shown (`AS`).
__attribute__((visibility("default"))) extern PDFAnnotationKey kPDFAnnotationKey_AppearanceState API_DEPRECATED("No longer supported.", macos(10.12, 10.13));
/// The border (`Border`).
__attribute__((visibility("default"))) extern PDFAnnotationKey kPDFAnnotationKey_Border API_DEPRECATED("No longer supported.", macos(10.12, 10.13));
/// The color (`C`).
__attribute__((visibility("default"))) extern PDFAnnotationKey kPDFAnnotationKey_Color API_DEPRECATED("No longer supported.", macos(10.12, 10.13));
/// The text (`Contents`).
__attribute__((visibility("default"))) extern PDFAnnotationKey kPDFAnnotationKey_Contents API_DEPRECATED("No longer supported.", macos(10.12, 10.13));
/// Flags, such as for hidden ones (`F`).
__attribute__((visibility("default"))) extern PDFAnnotationKey kPDFAnnotationKey_Flags API_DEPRECATED("No longer supported.", macos(10.12, 10.13));
/// When it was last changed (`M`).
__attribute__((visibility("default"))) extern PDFAnnotationKey kPDFAnnotationKey_Date API_DEPRECATED("No longer supported.", macos(10.12, 10.13));
/// What tells it from others on its page (`NM`).
__attribute__((visibility("default"))) extern PDFAnnotationKey kPDFAnnotationKey_Name API_DEPRECATED("No longer supported.", macos(10.12, 10.13));
/// The page that it is on (`P`).
__attribute__((visibility("default"))) extern PDFAnnotationKey kPDFAnnotationKey_Page API_DEPRECATED("No longer supported.", macos(10.12, 10.13));
/// Where on the page it is (`Rect`).
__attribute__((visibility("default"))) extern PDFAnnotationKey kPDFAnnotationKey_Rect API_DEPRECATED("No longer supported.", macos(10.12, 10.13));
/// What kind of annotation it is (`Subtype`).
__attribute__((visibility("default"))) extern PDFAnnotationKey kPDFAnnotationKey_Subtype API_DEPRECATED("No longer supported.", macos(10.12, 10.13));
/// What happens on a click (`A`).
__attribute__((visibility("default"))) extern PDFAnnotationKey kPDFAnnotationKey_Action API_DEPRECATED("No longer supported.", macos(10.12, 10.13));
/// What happens at other times (`AA`).
__attribute__((visibility("default"))) extern PDFAnnotationKey kPDFAnnotationKey_AdditionalActions API_DEPRECATED("No longer supported.", macos(10.12, 10.13));
/// The width and dashes of the border (`BS`).
__attribute__((visibility("default"))) extern PDFAnnotationKey kPDFAnnotationKey_BorderStyle API_DEPRECATED("No longer supported.", macos(10.12, 10.13));
/// The font, size and color of the text (`DA`).
__attribute__((visibility("default"))) extern PDFAnnotationKey kPDFAnnotationKey_DefaultAppearance API_DEPRECATED("No longer supported.", macos(10.12, 10.13));
/// Where a link goes (`Dest`).
__attribute__((visibility("default"))) extern PDFAnnotationKey kPDFAnnotationKey_Destination API_DEPRECATED("No longer supported.", macos(10.12, 10.13));
/// How it looks while the mouse is down (`H`).
__attribute__((visibility("default"))) extern PDFAnnotationKey kPDFAnnotationKey_HighlightingMode API_DEPRECATED("No longer supported.", macos(10.12, 10.13));
/// The lines of a drawing (`InkList`).
__attribute__((visibility("default"))) extern PDFAnnotationKey kPDFAnnotationKey_Inklist API_DEPRECATED("No longer supported.", macos(10.12, 10.13));
/// The color inside a shape (`IC`).
__attribute__((visibility("default"))) extern PDFAnnotationKey kPDFAnnotationKey_InteriorColor API_DEPRECATED("No longer supported.", macos(10.12, 10.13));
/// The ends of a line (`L`).
__attribute__((visibility("default"))) extern PDFAnnotationKey kPDFAnnotationKey_LinePoints API_DEPRECATED("No longer supported.", macos(10.12, 10.13));
/// The shapes at the ends of a line (`LE`).
__attribute__((visibility("default"))) extern PDFAnnotationKey kPDFAnnotationKey_LineEndingStyles API_DEPRECATED("No longer supported.", macos(10.12, 10.13));
/// The icon of a note or stamp (`Name`).
__attribute__((visibility("default"))) extern PDFAnnotationKey kPDFAnnotationKey_IconName API_DEPRECATED("No longer supported.", macos(10.12, 10.13));
/// Whether a note is open (`Open`).
__attribute__((visibility("default"))) extern PDFAnnotationKey kPDFAnnotationKey_Open API_DEPRECATED("No longer supported.", macos(10.12, 10.13));
/// The annotation that this one belongs to (`Parent`).
__attribute__((visibility("default"))) extern PDFAnnotationKey kPDFAnnotationKey_Parent API_DEPRECATED("No longer supported.", macos(10.12, 10.13));
/// The window of a note (`Popup`).
__attribute__((visibility("default"))) extern PDFAnnotationKey kPDFAnnotationKey_Popup API_DEPRECATED("No longer supported.", macos(10.12, 10.13));
/// How the text is aligned (`Q`).
__attribute__((visibility("default"))) extern PDFAnnotationKey kPDFAnnotationKey_Quadding API_DEPRECATED("No longer supported.", macos(10.12, 10.13));
/// The corners of the areas that are marked (`QuadPoints`).
__attribute__((visibility("default"))) extern PDFAnnotationKey kPDFAnnotationKey_QuadPoints API_DEPRECATED("No longer supported.", macos(10.12, 10.13));
/// Who wrote it, or the name of a field (`T`).
__attribute__((visibility("default"))) extern PDFAnnotationKey kPDFAnnotationKey_TextLabel API_DEPRECATED("No longer supported.", macos(10.12, 10.13));
/// What a field has when a form is reset (`DV`).
__attribute__((visibility("default"))) extern PDFAnnotationKey kPDFAnnotationKey_WidgetDefaultValue API_DEPRECATED("No longer supported.", macos(10.12, 10.13));
/// How a field behaves (`Ff`).
__attribute__((visibility("default"))) extern PDFAnnotationKey kPDFAnnotationKey_WidgetFieldFlags API_DEPRECATED("No longer supported.", macos(10.12, 10.13));
/// What kind of field it is (`FT`).
__attribute__((visibility("default"))) extern PDFAnnotationKey kPDFAnnotationKey_WidgetFieldType API_DEPRECATED("No longer supported.", macos(10.12, 10.13));
/// The colors and texts of a field (`MK`).
__attribute__((visibility("default"))) extern PDFAnnotationKey kPDFAnnotationKey_WidgetAppearanceDictionary API_DEPRECATED("No longer supported.", macos(10.12, 10.13));
/// How long a field's text can be (`MaxLen`).
__attribute__((visibility("default"))) extern PDFAnnotationKey kPDFAnnotationKey_WidgetMaxLen API_DEPRECATED("No longer supported.", macos(10.12, 10.13));
/// What can be chosen in a list (`Opt`).
__attribute__((visibility("default"))) extern PDFAnnotationKey kPDFAnnotationKey_WidgetOptions API_DEPRECATED("No longer supported.", macos(10.12, 10.13));
/// The name of a field for people (`TU`).
__attribute__((visibility("default"))) extern PDFAnnotationKey kPDFAnnotationKey_WidgetTextLabelUI API_DEPRECATED("No longer supported.", macos(10.12, 10.13));
/// What is in a field (`V`).
__attribute__((visibility("default"))) extern PDFAnnotationKey kPDFAnnotationKey_WidgetValue API_DEPRECATED("No longer supported.", macos(10.12, 10.13));

#ifdef __cplusplus
}
#endif
