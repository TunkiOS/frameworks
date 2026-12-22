// Placeholder bodies for what PDFKit declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <PDFKit/PDFKit.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AppKit\"");
__asm__(".linker_option \"-framework\", \"Cocoa\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "PDFKit: %s is not implemented\n", name);
    abort();
}


@implementation PDFAction
- (NSString *)type { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation PDFActionGoTo
- (nonnull instancetype)initWithDestination:(nonnull PDFDestination *)destination { Stop(__func__); }
- (PDFDestination *)destination { Stop(__func__); }
- (void)setDestination:(PDFDestination *)value { Stop(__func__); }
@end

@implementation PDFActionNamed
- (nonnull instancetype)initWithName:(PDFActionNamedName)name { Stop(__func__); }
- (PDFActionNamedName)name { Stop(__func__); }
- (void)setName:(PDFActionNamedName)value { Stop(__func__); }
@end

@implementation PDFActionRemoteGoTo
- (nonnull instancetype)initWithPageIndex:(NSUInteger)pageIndex atPoint:(NSPoint)point fileURL:(nonnull NSURL *)url { Stop(__func__); }
- (NSUInteger)pageIndex { Stop(__func__); }
- (void)setPageIndex:(NSUInteger)value { Stop(__func__); }
- (NSPoint)point { Stop(__func__); }
- (void)setPoint:(NSPoint)value { Stop(__func__); }
- (NSURL *)URL { Stop(__func__); }
- (void)setURL:(NSURL *)value { Stop(__func__); }
@end

@implementation PDFActionResetForm
- (nonnull instancetype)init { Stop(__func__); }
- (NSArray<NSString *> *)fields { Stop(__func__); }
- (void)setFields:(NSArray<NSString *> *)value { Stop(__func__); }
- (BOOL)fieldsIncludedAreCleared { Stop(__func__); }
- (void)setFieldsIncludedAreCleared:(BOOL)value { Stop(__func__); }
@end

@implementation PDFActionURL
- (nonnull instancetype)initWithURL:(nonnull NSURL *)url { Stop(__func__); }
- (NSURL *)URL { Stop(__func__); }
- (void)setURL:(NSURL *)value { Stop(__func__); }
@end

@implementation PDFAnnotation
- (nonnull instancetype)initWithBounds:(NSRect)bounds forType:(nonnull PDFAnnotationSubtype)annotationType withProperties:(nullable NSDictionary *)properties { Stop(__func__); }
- (PDFPage *)page { Stop(__func__); }
- (void)setPage:(PDFPage *)value { Stop(__func__); }
- (NSString *)type { Stop(__func__); }
- (void)setType:(NSString *)value { Stop(__func__); }
- (NSRect)bounds { Stop(__func__); }
- (void)setBounds:(NSRect)value { Stop(__func__); }
- (BOOL)shouldDisplay { Stop(__func__); }
- (void)setShouldDisplay:(BOOL)value { Stop(__func__); }
- (BOOL)shouldPrint { Stop(__func__); }
- (void)setShouldPrint:(BOOL)value { Stop(__func__); }
- (NSDate *)modificationDate { Stop(__func__); }
- (void)setModificationDate:(NSDate *)value { Stop(__func__); }
- (NSString *)userName { Stop(__func__); }
- (void)setUserName:(NSString *)value { Stop(__func__); }
- (PDFAnnotation *)popup { Stop(__func__); }
- (void)setPopup:(PDFAnnotation *)value { Stop(__func__); }
- (PDFBorder *)border { Stop(__func__); }
- (void)setBorder:(PDFBorder *)value { Stop(__func__); }
- (NSColor *)color { Stop(__func__); }
- (void)setColor:(NSColor *)value { Stop(__func__); }
- (NSString *)contents { Stop(__func__); }
- (void)setContents:(NSString *)value { Stop(__func__); }
- (PDFAction *)action { Stop(__func__); }
- (void)setAction:(PDFAction *)value { Stop(__func__); }
- (BOOL)hasAppearanceStream { Stop(__func__); }
- (BOOL)isHighlighted { Stop(__func__); }
- (void)setHighlighted:(BOOL)value { Stop(__func__); }
- (void)drawWithBox:(PDFDisplayBox)box inContext:(nonnull CGContextRef)context { Stop(__func__); }
- (BOOL)setValue:(nonnull id)value forAnnotationKey:(nonnull PDFAnnotationKey)key { Stop(__func__); }
- (BOOL)setBoolean:(BOOL)value forAnnotationKey:(nonnull PDFAnnotationKey)key { Stop(__func__); }
- (BOOL)setRect:(NSRect)value forAnnotationKey:(nonnull PDFAnnotationKey)key { Stop(__func__); }
- (NSDictionary *)annotationKeyValues { Stop(__func__); }
- (nullable id)valueForAnnotationKey:(nonnull PDFAnnotationKey)key { Stop(__func__); }
- (void)removeValueForAnnotationKey:(nonnull PDFAnnotationKey)key { Stop(__func__); }
- (nonnull instancetype)initWithDictionary:(nonnull NSDictionary *)dictionary forPage:(nullable PDFPage *)page { Stop(__func__); }
- (nonnull instancetype)initWithBounds:(NSRect)bounds { Stop(__func__); }
- (NSString *)toolTip { Stop(__func__); }
- (PDFAction *)mouseUpAction { Stop(__func__); }
- (void)setMouseUpAction:(PDFAction *)value { Stop(__func__); }
- (void)removeAllAppearanceStreams { Stop(__func__); }
- (void)drawWithBox:(PDFDisplayBox)box { Stop(__func__); }
- (NSFont *)font { Stop(__func__); }
- (void)setFont:(NSFont *)value { Stop(__func__); }
- (NSColor *)fontColor { Stop(__func__); }
- (void)setFontColor:(NSColor *)value { Stop(__func__); }
- (NSColor *)interiorColor { Stop(__func__); }
- (void)setInteriorColor:(NSColor *)value { Stop(__func__); }
- (NSTextAlignment)alignment { Stop(__func__); }
- (void)setAlignment:(NSTextAlignment)value { Stop(__func__); }
- (NSPoint)startPoint { Stop(__func__); }
- (void)setStartPoint:(NSPoint)value { Stop(__func__); }
- (NSPoint)endPoint { Stop(__func__); }
- (void)setEndPoint:(NSPoint)value { Stop(__func__); }
- (PDFLineStyle)startLineStyle { Stop(__func__); }
- (void)setStartLineStyle:(PDFLineStyle)value { Stop(__func__); }
- (PDFLineStyle)endLineStyle { Stop(__func__); }
- (void)setEndLineStyle:(PDFLineStyle)value { Stop(__func__); }
+ (PDFLineStyle)lineStyleFromName:(nonnull NSString *)name { Stop(__func__); }
+ (nonnull NSString *)nameForLineStyle:(PDFLineStyle)style { Stop(__func__); }
- (PDFTextAnnotationIconType)iconType { Stop(__func__); }
- (void)setIconType:(PDFTextAnnotationIconType)value { Stop(__func__); }
- (NSArray<NSValue *> *)quadrilateralPoints { Stop(__func__); }
- (void)setQuadrilateralPoints:(NSArray<NSValue *> *)value { Stop(__func__); }
- (PDFMarkupType)markupType { Stop(__func__); }
- (void)setMarkupType:(PDFMarkupType)value { Stop(__func__); }
- (PDFAnnotationWidgetSubtype)widgetFieldType { Stop(__func__); }
- (void)setWidgetFieldType:(PDFAnnotationWidgetSubtype)value { Stop(__func__); }
- (PDFWidgetControlType)widgetControlType { Stop(__func__); }
- (void)setWidgetControlType:(PDFWidgetControlType)value { Stop(__func__); }
- (BOOL)isMultiline { Stop(__func__); }
- (void)setMultiline:(BOOL)value { Stop(__func__); }
- (BOOL)isActivatableTextField { Stop(__func__); }
- (BOOL)isPasswordField { Stop(__func__); }
- (BOOL)hasComb { Stop(__func__); }
- (void)setComb:(BOOL)value { Stop(__func__); }
- (NSInteger)maximumLength { Stop(__func__); }
- (void)setMaximumLength:(NSInteger)value { Stop(__func__); }
- (NSString *)widgetStringValue { Stop(__func__); }
- (void)setWidgetStringValue:(NSString *)value { Stop(__func__); }
- (NSString *)widgetDefaultStringValue { Stop(__func__); }
- (void)setWidgetDefaultStringValue:(NSString *)value { Stop(__func__); }
- (BOOL)allowsToggleToOff { Stop(__func__); }
- (void)setAllowsToggleToOff:(BOOL)value { Stop(__func__); }
- (BOOL)radiosInUnison { Stop(__func__); }
- (void)setRadiosInUnison:(BOOL)value { Stop(__func__); }
- (BOOL)isReadOnly { Stop(__func__); }
- (void)setReadOnly:(BOOL)value { Stop(__func__); }
- (BOOL)isListChoice { Stop(__func__); }
- (void)setListChoice:(BOOL)value { Stop(__func__); }
- (NSArray<NSString *> *)choices { Stop(__func__); }
- (void)setChoices:(NSArray<NSString *> *)value { Stop(__func__); }
- (NSArray<NSString *> *)values { Stop(__func__); }
- (void)setValues:(NSArray<NSString *> *)value { Stop(__func__); }
- (PDFWidgetCellState)buttonWidgetState { Stop(__func__); }
- (void)setButtonWidgetState:(PDFWidgetCellState)value { Stop(__func__); }
- (NSString *)buttonWidgetStateString { Stop(__func__); }
- (void)setButtonWidgetStateString:(NSString *)value { Stop(__func__); }
- (BOOL)isOpen { Stop(__func__); }
- (void)setOpen:(BOOL)value { Stop(__func__); }
- (NSArray<NSBezierPath *> *)paths { Stop(__func__); }
- (void)addBezierPath:(nonnull NSBezierPath *)path { Stop(__func__); }
- (void)removeBezierPath:(nonnull NSBezierPath *)path { Stop(__func__); }
- (PDFDestination *)destination { Stop(__func__); }
- (void)setDestination:(PDFDestination *)value { Stop(__func__); }
- (NSURL *)URL { Stop(__func__); }
- (void)setURL:(NSURL *)value { Stop(__func__); }
- (NSString *)fieldName { Stop(__func__); }
- (void)setFieldName:(NSString *)value { Stop(__func__); }
- (NSString *)caption { Stop(__func__); }
- (void)setCaption:(NSString *)value { Stop(__func__); }
- (NSColor *)backgroundColor { Stop(__func__); }
- (void)setBackgroundColor:(NSColor *)value { Stop(__func__); }
- (NSString *)stampName { Stop(__func__); }
- (void)setStampName:(NSString *)value { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
@end

@implementation PDFAnnotationButtonWidget
- (PDFWidgetControlType)controlType { Stop(__func__); }
- (void)setControlType:(PDFWidgetControlType)type { Stop(__func__); }
- (NSInteger)state { Stop(__func__); }
- (void)setState:(NSInteger)value { Stop(__func__); }
- (NSColor *)backgroundColor { Stop(__func__); }
- (void)setBackgroundColor:(NSColor *)color { Stop(__func__); }
- (BOOL)allowsToggleToOff { Stop(__func__); }
- (void)setAllowsToggleToOff:(BOOL)allowOff { Stop(__func__); }
- (NSFont *)font { Stop(__func__); }
- (void)setFont:(NSFont *)font { Stop(__func__); }
- (NSColor *)fontColor { Stop(__func__); }
- (void)setFontColor:(NSColor *)color { Stop(__func__); }
- (NSString *)caption { Stop(__func__); }
- (void)setCaption:(NSString *)name { Stop(__func__); }
- (NSString *)fieldName { Stop(__func__); }
- (void)setFieldName:(NSString *)name { Stop(__func__); }
- (NSString *)onStateValue { Stop(__func__); }
- (void)setOnStateValue:(NSString *)name { Stop(__func__); }
@end

@implementation PDFAnnotationChoiceWidget
- (NSString *)stringValue { Stop(__func__); }
- (void)setStringValue:(NSString *)value { Stop(__func__); }
- (NSColor *)backgroundColor { Stop(__func__); }
- (void)setBackgroundColor:(NSColor *)color { Stop(__func__); }
- (NSFont *)font { Stop(__func__); }
- (void)setFont:(NSFont *)font { Stop(__func__); }
- (NSColor *)fontColor { Stop(__func__); }
- (void)setFontColor:(NSColor *)color { Stop(__func__); }
- (NSString *)fieldName { Stop(__func__); }
- (void)setFieldName:(NSString *)name { Stop(__func__); }
- (BOOL)isListChoice { Stop(__func__); }
- (void)setIsListChoice:(BOOL)isList { Stop(__func__); }
- (NSArray *)choices { Stop(__func__); }
- (void)setChoices:(NSArray *)options { Stop(__func__); }
@end

@implementation PDFAnnotationCircle
- (NSColor *)interiorColor { Stop(__func__); }
- (void)setInteriorColor:(NSColor *)color { Stop(__func__); }
@end

@implementation PDFAnnotationFreeText
- (NSFont *)font { Stop(__func__); }
- (void)setFont:(NSFont *)font { Stop(__func__); }
- (NSColor *)fontColor { Stop(__func__); }
- (void)setFontColor:(NSColor *)color { Stop(__func__); }
- (NSTextAlignment)alignment { Stop(__func__); }
- (void)setAlignment:(NSTextAlignment)alignment { Stop(__func__); }
@end

@implementation PDFAnnotationInk
- (NSArray *)paths { Stop(__func__); }
- (void)addBezierPath:(NSBezierPath *)path { Stop(__func__); }
- (void)removeBezierPath:(NSBezierPath *)path { Stop(__func__); }
@end

@implementation PDFAnnotationLine
- (NSPoint)startPoint { Stop(__func__); }
- (void)setStartPoint:(NSPoint)point { Stop(__func__); }
- (NSPoint)endPoint { Stop(__func__); }
- (void)setEndPoint:(NSPoint)point { Stop(__func__); }
- (PDFLineStyle)startLineStyle { Stop(__func__); }
- (void)setStartLineStyle:(PDFLineStyle)style { Stop(__func__); }
- (PDFLineStyle)endLineStyle { Stop(__func__); }
- (void)setEndLineStyle:(PDFLineStyle)style { Stop(__func__); }
- (NSColor *)interiorColor { Stop(__func__); }
- (void)setInteriorColor:(NSColor *)color { Stop(__func__); }
@end

@implementation PDFAnnotationLink
- (PDFDestination *)destination { Stop(__func__); }
- (void)setDestination:(PDFDestination *)destination { Stop(__func__); }
- (NSURL *)URL { Stop(__func__); }
- (void)setURL:(NSURL *)url { Stop(__func__); }
@end

@implementation PDFAnnotationMarkup
- (NSArray *)quadrilateralPoints { Stop(__func__); }
- (void)setQuadrilateralPoints:(NSArray *)points { Stop(__func__); }
- (PDFMarkupType)markupType { Stop(__func__); }
- (void)setMarkupType:(PDFMarkupType)type { Stop(__func__); }
@end

@implementation PDFAnnotationPopup
- (BOOL)isOpen { Stop(__func__); }
- (void)setIsOpen:(BOOL)isOpen { Stop(__func__); }
@end

@implementation PDFAnnotationSquare
- (NSColor *)interiorColor { Stop(__func__); }
- (void)setInteriorColor:(NSColor *)color { Stop(__func__); }
@end

@implementation PDFAnnotationStamp
- (NSString *)name { Stop(__func__); }
- (void)setName:(NSString *)name { Stop(__func__); }
@end

@implementation PDFAnnotationText
- (PDFTextAnnotationIconType)iconType { Stop(__func__); }
- (void)setIconType:(PDFTextAnnotationIconType)type { Stop(__func__); }
@end

@implementation PDFAnnotationTextWidget
- (NSString *)stringValue { Stop(__func__); }
- (void)setStringValue:(NSString *)value { Stop(__func__); }
- (NSAttributedString *)attributedStringValue { Stop(__func__); }
- (void)setAttributedStringValue:(NSAttributedString *)value { Stop(__func__); }
- (NSColor *)backgroundColor { Stop(__func__); }
- (void)setBackgroundColor:(NSColor *)color { Stop(__func__); }
- (NSInteger)rotation { Stop(__func__); }
- (void)setRotation:(int)rotation { Stop(__func__); }
- (NSFont *)font { Stop(__func__); }
- (void)setFont:(NSFont *)font { Stop(__func__); }
- (NSColor *)fontColor { Stop(__func__); }
- (void)setFontColor:(NSColor *)color { Stop(__func__); }
- (NSTextAlignment)alignment { Stop(__func__); }
- (void)setAlignment:(NSTextAlignment)alignment { Stop(__func__); }
- (NSUInteger)maximumLength { Stop(__func__); }
- (void)setMaximumLength:(NSUInteger)maxLen { Stop(__func__); }
- (NSString *)fieldName { Stop(__func__); }
- (void)setFieldName:(NSString *)name { Stop(__func__); }
- (BOOL)isMultiline { Stop(__func__); }
- (void)setIsMultiline:(BOOL)multiline { Stop(__func__); }
@end

@implementation PDFAppearanceCharacteristics
- (PDFWidgetControlType)controlType { Stop(__func__); }
- (void)setControlType:(PDFWidgetControlType)value { Stop(__func__); }
- (NSColor *)backgroundColor { Stop(__func__); }
- (void)setBackgroundColor:(NSColor *)value { Stop(__func__); }
- (NSColor *)borderColor { Stop(__func__); }
- (void)setBorderColor:(NSColor *)value { Stop(__func__); }
- (NSInteger)rotation { Stop(__func__); }
- (void)setRotation:(NSInteger)value { Stop(__func__); }
- (NSString *)caption { Stop(__func__); }
- (void)setCaption:(NSString *)value { Stop(__func__); }
- (NSString *)rolloverCaption { Stop(__func__); }
- (void)setRolloverCaption:(NSString *)value { Stop(__func__); }
- (NSString *)downCaption { Stop(__func__); }
- (void)setDownCaption:(NSString *)value { Stop(__func__); }
- (NSDictionary *)appearanceCharacteristicsKeyValues { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation PDFBorder
- (PDFBorderStyle)style { Stop(__func__); }
- (void)setStyle:(PDFBorderStyle)value { Stop(__func__); }
- (CGFloat)lineWidth { Stop(__func__); }
- (void)setLineWidth:(CGFloat)value { Stop(__func__); }
- (NSArray *)dashPattern { Stop(__func__); }
- (void)setDashPattern:(NSArray *)value { Stop(__func__); }
- (NSDictionary *)borderKeyValues { Stop(__func__); }
- (void)drawInRect:(NSRect)rect { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
@end

@implementation PDFDestination
- (nonnull instancetype)initWithPage:(nonnull PDFPage *)page atPoint:(NSPoint)point { Stop(__func__); }
- (PDFPage *)page { Stop(__func__); }
- (NSPoint)point { Stop(__func__); }
- (CGFloat)zoom { Stop(__func__); }
- (void)setZoom:(CGFloat)value { Stop(__func__); }
- (NSComparisonResult)compare:(nonnull PDFDestination *)destination { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation PDFDocument
- (nonnull instancetype)init { Stop(__func__); }
- (nullable instancetype)initWithURL:(nonnull NSURL *)url { Stop(__func__); }
- (nullable instancetype)initWithData:(nonnull NSData *)data { Stop(__func__); }
- (NSURL *)documentURL { Stop(__func__); }
- (CGPDFDocumentRef)documentRef { Stop(__func__); }
- (NSDictionary *)documentAttributes { Stop(__func__); }
- (void)setDocumentAttributes:(NSDictionary *)value { Stop(__func__); }
- (NSInteger)majorVersion { Stop(__func__); }
- (NSInteger)minorVersion { Stop(__func__); }
- (BOOL)isEncrypted { Stop(__func__); }
- (BOOL)isLocked { Stop(__func__); }
- (BOOL)unlockWithPassword:(nonnull NSString *)password { Stop(__func__); }
- (BOOL)allowsPrinting { Stop(__func__); }
- (BOOL)allowsCopying { Stop(__func__); }
- (BOOL)allowsDocumentChanges { Stop(__func__); }
- (BOOL)allowsDocumentAssembly { Stop(__func__); }
- (BOOL)allowsContentAccessibility { Stop(__func__); }
- (BOOL)allowsCommenting { Stop(__func__); }
- (BOOL)allowsFormFieldEntry { Stop(__func__); }
- (PDFAccessPermissions)accessPermissions { Stop(__func__); }
- (PDFDocumentPermissions)permissionsStatus { Stop(__func__); }
- (NSString *)string { Stop(__func__); }
- (id<PDFDocumentDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<PDFDocumentDelegate>)value { Stop(__func__); }
- (nullable NSData *)dataRepresentation { Stop(__func__); }
- (nullable NSData *)dataRepresentationWithOptions:(nonnull NSDictionary *)options { Stop(__func__); }
- (BOOL)writeToFile:(nonnull NSString *)path { Stop(__func__); }
- (BOOL)writeToFile:(nonnull NSString *)path withOptions:(nullable NSDictionary<PDFDocumentWriteOption,id> *)options { Stop(__func__); }
- (BOOL)writeToURL:(nonnull NSURL *)url { Stop(__func__); }
- (BOOL)writeToURL:(nonnull NSURL *)url withOptions:(nullable NSDictionary<PDFDocumentWriteOption,id> *)options { Stop(__func__); }
- (PDFOutline *)outlineRoot { Stop(__func__); }
- (void)setOutlineRoot:(PDFOutline *)value { Stop(__func__); }
- (nullable PDFOutline *)outlineItemForSelection:(nonnull PDFSelection *)selection { Stop(__func__); }
- (NSUInteger)pageCount { Stop(__func__); }
- (nullable PDFPage *)pageAtIndex:(NSUInteger)index { Stop(__func__); }
- (NSUInteger)indexForPage:(nonnull PDFPage *)page { Stop(__func__); }
- (void)insertPage:(nonnull PDFPage *)page atIndex:(NSUInteger)index { Stop(__func__); }
- (void)removePageAtIndex:(NSUInteger)index { Stop(__func__); }
- (void)exchangePageAtIndex:(NSUInteger)indexA withPageAtIndex:(NSUInteger)indexB { Stop(__func__); }
- (Class)pageClass { Stop(__func__); }
- (nonnull NSArray<PDFSelection *> *)findString:(nonnull NSString *)string withOptions:(NSStringCompareOptions)options { Stop(__func__); }
- (void)beginFindString:(nonnull NSString *)string withOptions:(NSStringCompareOptions)options { Stop(__func__); }
- (void)beginFindStrings:(nonnull NSArray<NSString *> *)strings withOptions:(NSStringCompareOptions)options { Stop(__func__); }
- (nullable PDFSelection *)findString:(nonnull NSString *)string fromSelection:(nullable PDFSelection *)selection withOptions:(NSStringCompareOptions)options { Stop(__func__); }
- (BOOL)isFinding { Stop(__func__); }
- (void)cancelFindString { Stop(__func__); }
- (nullable NSPrintOperation *)printOperationForPrintInfo:(nullable NSPrintInfo *)printInfo scalingMode:(PDFPrintScalingMode)scaleMode autoRotate:(BOOL)doRotate { Stop(__func__); }
- (PDFSelection *)selectionForEntireDocument { Stop(__func__); }
- (nullable PDFSelection *)selectionFromPage:(nonnull PDFPage *)startPage atPoint:(NSPoint)startPoint toPage:(nonnull PDFPage *)endPage atPoint:(NSPoint)endPoint { Stop(__func__); }
- (nullable PDFSelection *)selectionFromPage:(nonnull PDFPage *)startPage atPoint:(NSPoint)startPoint toPage:(nonnull PDFPage *)endPage atPoint:(NSPoint)endPoint withGranularity:(PDFSelectionGranularity)granularity { Stop(__func__); }
- (nullable PDFSelection *)selectionFromPage:(nonnull PDFPage *)startPage atCharacterIndex:(NSUInteger)startCharacter toPage:(nonnull PDFPage *)endPage atCharacterIndex:(NSUInteger)endCharacter { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation PDFOutline
- (nonnull instancetype)init { Stop(__func__); }
- (PDFDocument *)document { Stop(__func__); }
- (PDFOutline *)parent { Stop(__func__); }
- (NSUInteger)numberOfChildren { Stop(__func__); }
- (NSUInteger)index { Stop(__func__); }
- (nullable PDFOutline *)childAtIndex:(NSUInteger)index { Stop(__func__); }
- (void)insertChild:(nonnull PDFOutline *)child atIndex:(NSUInteger)index { Stop(__func__); }
- (void)removeFromParent { Stop(__func__); }
- (NSString *)label { Stop(__func__); }
- (void)setLabel:(NSString *)value { Stop(__func__); }
- (BOOL)isOpen { Stop(__func__); }
- (void)setIsOpen:(BOOL)value { Stop(__func__); }
- (PDFDestination *)destination { Stop(__func__); }
- (void)setDestination:(PDFDestination *)value { Stop(__func__); }
- (PDFAction *)action { Stop(__func__); }
- (void)setAction:(PDFAction *)value { Stop(__func__); }
@end

@implementation PDFPage
- (nonnull instancetype)init { Stop(__func__); }
- (nullable instancetype)initWithImage:(nonnull NSImage *)image options:(nonnull NSDictionary<PDFPageImageInitializationOption,id> *)options { Stop(__func__); }
- (nullable instancetype)initWithImage:(nonnull NSImage *)image { Stop(__func__); }
- (PDFDocument *)document { Stop(__func__); }
- (CGPDFPageRef)pageRef { Stop(__func__); }
- (NSString *)label { Stop(__func__); }
- (NSRect)boundsForBox:(PDFDisplayBox)box { Stop(__func__); }
- (void)setBounds:(NSRect)bounds forBox:(PDFDisplayBox)box { Stop(__func__); }
- (NSInteger)rotation { Stop(__func__); }
- (void)setRotation:(NSInteger)value { Stop(__func__); }
- (NSArray<PDFAnnotation *> *)annotations { Stop(__func__); }
- (BOOL)displaysAnnotations { Stop(__func__); }
- (void)setDisplaysAnnotations:(BOOL)value { Stop(__func__); }
- (void)addAnnotation:(nonnull PDFAnnotation *)annotation { Stop(__func__); }
- (void)removeAnnotation:(nonnull PDFAnnotation *)annotation { Stop(__func__); }
- (nullable PDFAnnotation *)annotationAtPoint:(NSPoint)point { Stop(__func__); }
- (CGAffineTransform)transformForBox:(PDFDisplayBox)box { Stop(__func__); }
- (void)drawWithBox:(PDFDisplayBox)box toContext:(nonnull CGContextRef)context { Stop(__func__); }
- (void)transformContext:(nonnull CGContextRef)context forBox:(PDFDisplayBox)box { Stop(__func__); }
- (nonnull NSImage *)thumbnailOfSize:(NSSize)size forBox:(PDFDisplayBox)box { Stop(__func__); }
- (NSUInteger)numberOfCharacters { Stop(__func__); }
- (NSString *)string { Stop(__func__); }
- (NSAttributedString *)attributedString { Stop(__func__); }
- (NSRect)characterBoundsAtIndex:(NSInteger)index { Stop(__func__); }
- (NSInteger)characterIndexAtPoint:(NSPoint)point { Stop(__func__); }
- (nullable PDFSelection *)selectionForRect:(NSRect)rect { Stop(__func__); }
- (nullable PDFSelection *)selectionForWordAtPoint:(NSPoint)point { Stop(__func__); }
- (nullable PDFSelection *)selectionForLineAtPoint:(NSPoint)point { Stop(__func__); }
- (nullable PDFSelection *)selectionFromPoint:(NSPoint)startPoint toPoint:(NSPoint)endPoint { Stop(__func__); }
- (nullable PDFSelection *)selectionForRange:(NSRange)range { Stop(__func__); }
- (NSData *)dataRepresentation { Stop(__func__); }
- (void)drawWithBox:(PDFDisplayBox)box { Stop(__func__); }
- (void)transformContextForBox:(PDFDisplayBox)box { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation PDFSelection
- (nonnull instancetype)initWithDocument:(nonnull PDFDocument *)document { Stop(__func__); }
- (NSArray<PDFPage *> *)pages { Stop(__func__); }
- (NSColor *)color { Stop(__func__); }
- (void)setColor:(NSColor *)value { Stop(__func__); }
- (NSString *)string { Stop(__func__); }
- (NSAttributedString *)attributedString { Stop(__func__); }
- (NSRect)boundsForPage:(nonnull PDFPage *)page { Stop(__func__); }
- (NSUInteger)numberOfTextRangesOnPage:(nonnull PDFPage *)page { Stop(__func__); }
- (NSRange)rangeAtIndex:(NSUInteger)index onPage:(nonnull PDFPage *)page { Stop(__func__); }
- (nonnull NSArray<PDFSelection *> *)selectionsByLine { Stop(__func__); }
- (void)addSelection:(nonnull PDFSelection *)selection { Stop(__func__); }
- (void)addSelections:(nonnull NSArray<PDFSelection *> *)selections { Stop(__func__); }
- (void)extendSelectionAtEnd:(NSInteger)succeed { Stop(__func__); }
- (void)extendSelectionAtStart:(NSInteger)precede { Stop(__func__); }
- (void)extendSelectionForLineBoundaries { Stop(__func__); }
- (void)drawForPage:(nonnull PDFPage *)page active:(BOOL)active { Stop(__func__); }
- (void)drawForPage:(nonnull PDFPage *)page withBox:(PDFDisplayBox)box active:(BOOL)active { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation PDFThumbnailView
- (PDFView *)PDFView { Stop(__func__); }
- (void)setPDFView:(PDFView *)value { Stop(__func__); }
- (NSColor *)backgroundColor { Stop(__func__); }
- (void)setBackgroundColor:(NSColor *)value { Stop(__func__); }
- (NSArray<PDFPage *> *)selectedPages { Stop(__func__); }
- (NSSize)thumbnailSize { Stop(__func__); }
- (void)setThumbnailSize:(NSSize)value { Stop(__func__); }
- (NSUInteger)maximumNumberOfColumns { Stop(__func__); }
- (void)setMaximumNumberOfColumns:(NSUInteger)value { Stop(__func__); }
- (NSFont *)labelFont { Stop(__func__); }
- (void)setLabelFont:(NSFont *)value { Stop(__func__); }
- (BOOL)allowsDragging { Stop(__func__); }
- (void)setAllowsDragging:(BOOL)value { Stop(__func__); }
- (BOOL)allowsMultipleSelection { Stop(__func__); }
- (void)setAllowsMultipleSelection:(BOOL)value { Stop(__func__); }
@end

@implementation PDFView
- (PDFDocument *)document { Stop(__func__); }
- (void)setDocument:(PDFDocument *)value { Stop(__func__); }
- (BOOL)canGoToFirstPage { Stop(__func__); }
- (void)goToFirstPage:(nullable id)sender { Stop(__func__); }
- (BOOL)canGoToLastPage { Stop(__func__); }
- (void)goToLastPage:(nullable id)sender { Stop(__func__); }
- (BOOL)canGoToNextPage { Stop(__func__); }
- (void)goToNextPage:(nullable id)sender { Stop(__func__); }
- (BOOL)canGoToPreviousPage { Stop(__func__); }
- (void)goToPreviousPage:(nullable id)sender { Stop(__func__); }
- (BOOL)canGoBack { Stop(__func__); }
- (void)goBack:(nullable id)sender { Stop(__func__); }
- (BOOL)canGoForward { Stop(__func__); }
- (void)goForward:(nullable id)sender { Stop(__func__); }
- (PDFPage *)currentPage { Stop(__func__); }
- (void)goToPage:(nonnull PDFPage *)page { Stop(__func__); }
- (PDFDestination *)currentDestination { Stop(__func__); }
- (void)goToDestination:(nonnull PDFDestination *)destination { Stop(__func__); }
- (void)goToSelection:(nonnull PDFSelection *)selection { Stop(__func__); }
- (void)goToRect:(NSRect)rect onPage:(nonnull PDFPage *)page { Stop(__func__); }
- (PDFDisplayMode)displayMode { Stop(__func__); }
- (void)setDisplayMode:(PDFDisplayMode)value { Stop(__func__); }
- (PDFDisplayDirection)displayDirection { Stop(__func__); }
- (void)setDisplayDirection:(PDFDisplayDirection)value { Stop(__func__); }
- (BOOL)displaysPageBreaks { Stop(__func__); }
- (void)setDisplaysPageBreaks:(BOOL)value { Stop(__func__); }
- (NSEdgeInsets)pageBreakMargins { Stop(__func__); }
- (void)setPageBreakMargins:(NSEdgeInsets)value { Stop(__func__); }
- (PDFDisplayBox)displayBox { Stop(__func__); }
- (void)setDisplayBox:(PDFDisplayBox)value { Stop(__func__); }
- (BOOL)displaysAsBook { Stop(__func__); }
- (void)setDisplaysAsBook:(BOOL)value { Stop(__func__); }
- (BOOL)displaysRTL { Stop(__func__); }
- (void)setDisplaysRTL:(BOOL)value { Stop(__func__); }
- (NSColor *)backgroundColor { Stop(__func__); }
- (void)setBackgroundColor:(NSColor *)value { Stop(__func__); }
- (PDFInterpolationQuality)interpolationQuality { Stop(__func__); }
- (void)setInterpolationQuality:(PDFInterpolationQuality)value { Stop(__func__); }
- (BOOL)pageShadowsEnabled { Stop(__func__); }
- (void)enablePageShadows:(BOOL)value { Stop(__func__); }
- (id<PDFViewDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<PDFViewDelegate>)value { Stop(__func__); }
- (id<PDFPageOverlayViewProvider>)pageOverlayViewProvider { Stop(__func__); }
- (void)setPageOverlayViewProvider:(id<PDFPageOverlayViewProvider>)value { Stop(__func__); }
- (CGFloat)scaleFactor { Stop(__func__); }
- (void)setScaleFactor:(CGFloat)value { Stop(__func__); }
- (CGFloat)minScaleFactor { Stop(__func__); }
- (void)setMinScaleFactor:(CGFloat)value { Stop(__func__); }
- (CGFloat)maxScaleFactor { Stop(__func__); }
- (void)setMaxScaleFactor:(CGFloat)value { Stop(__func__); }
- (BOOL)autoScales { Stop(__func__); }
- (void)setAutoScales:(BOOL)value { Stop(__func__); }
- (CGFloat)scaleFactorForSizeToFit { Stop(__func__); }
- (void)zoomIn:(nullable id)sender { Stop(__func__); }
- (BOOL)canZoomIn { Stop(__func__); }
- (void)zoomOut:(nullable id)sender { Stop(__func__); }
- (BOOL)canZoomOut { Stop(__func__); }
- (PDFAreaOfInterest)areaOfInterestForMouse:(nonnull NSEvent *)event { Stop(__func__); }
- (PDFAreaOfInterest)areaOfInterestForPoint:(NSPoint)cursorLocation { Stop(__func__); }
- (void)setCursorForAreaOfInterest:(PDFAreaOfInterest)area { Stop(__func__); }
- (void)performAction:(nonnull PDFAction *)action { Stop(__func__); }
- (PDFSelection *)currentSelection { Stop(__func__); }
- (void)setCurrentSelection:(PDFSelection *)value { Stop(__func__); }
- (void)setCurrentSelection:(nullable PDFSelection *)selection animate:(BOOL)animate { Stop(__func__); }
- (void)clearSelection { Stop(__func__); }
- (void)selectAll:(nullable id)sender { Stop(__func__); }
- (void)scrollSelectionToVisible:(nullable id)sender { Stop(__func__); }
- (NSArray<PDFSelection *> *)highlightedSelections { Stop(__func__); }
- (void)setHighlightedSelections:(NSArray<PDFSelection *> *)value { Stop(__func__); }
- (void)drawPage:(nonnull PDFPage *)page toContext:(nonnull CGContextRef)context { Stop(__func__); }
- (void)drawPagePost:(nonnull PDFPage *)page toContext:(nonnull CGContextRef)context { Stop(__func__); }
- (void)copy:(nullable id)sender { Stop(__func__); }
- (void)printWithInfo:(nonnull NSPrintInfo *)printInfo autoRotate:(BOOL)doRotate { Stop(__func__); }
- (void)printWithInfo:(nonnull NSPrintInfo *)printInfo autoRotate:(BOOL)doRotate pageScaling:(PDFPrintScalingMode)scale { Stop(__func__); }
- (nullable PDFPage *)pageForPoint:(NSPoint)point nearest:(BOOL)nearest { Stop(__func__); }
- (NSPoint)convertPoint:(NSPoint)point toPage:(nonnull PDFPage *)page { Stop(__func__); }
- (NSRect)convertRect:(NSRect)rect toPage:(nonnull PDFPage *)page { Stop(__func__); }
- (NSPoint)convertPoint:(NSPoint)point fromPage:(nonnull PDFPage *)page { Stop(__func__); }
- (NSRect)convertRect:(NSRect)rect fromPage:(nonnull PDFPage *)page { Stop(__func__); }
- (NSView *)documentView { Stop(__func__); }
- (void)layoutDocumentView { Stop(__func__); }
- (void)annotationsChangedOnPage:(nonnull PDFPage *)page { Stop(__func__); }
- (NSSize)rowSizeForPage:(nonnull PDFPage *)page { Stop(__func__); }
- (BOOL)acceptsDraggedFiles { Stop(__func__); }
- (void)setAcceptsDraggedFiles:(BOOL)value { Stop(__func__); }
- (NSArray<PDFPage *> *)visiblePages { Stop(__func__); }
- (BOOL)enableDataDetectors { Stop(__func__); }
- (void)setEnableDataDetectors:(BOOL)value { Stop(__func__); }
- (BOOL)isInMarkupMode { Stop(__func__); }
- (void)setInMarkupMode:(BOOL)value { Stop(__func__); }
- (void)takePasswordFrom:(nonnull id)sender { Stop(__func__); }
- (void)drawPage:(nonnull PDFPage *)page { Stop(__func__); }
- (void)drawPagePost:(nonnull PDFPage *)page { Stop(__func__); }
- (BOOL)shouldAntiAlias { Stop(__func__); }
- (void)setShouldAntiAlias:(BOOL)value { Stop(__func__); }
- (CGFloat)greekingThreshold { Stop(__func__); }
- (void)setGreekingThreshold:(CGFloat)value { Stop(__func__); }
- (void)takeBackgroundColorFrom:(nonnull id)sender { Stop(__func__); }
- (BOOL)allowsDragging { Stop(__func__); }
- (void)setAllowsDragging:(BOOL)value { Stop(__func__); }
@end
