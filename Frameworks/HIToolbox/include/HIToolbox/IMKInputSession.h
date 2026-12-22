/// The protocols an input method uses to talk to a client text session.
#ifndef __IMKINPUTSESSION__
#define __IMKINPUTSESSION__

#ifdef __OBJC__
#import <Foundation/Foundation.h>
#include <HIToolbox/HIToolboxDependencies.h>
#include <HIToolbox/TextServices.h>

#ifdef __cplusplus
extern "C" {
#endif

/// IMK values.
enum {
    /// IMK: mouse tracking mode.
    kIMKMouseTrackingMode = (1 << 0),
    /// IMK: nearest boundary mode.
    kIMKNearestBoundaryMode = (1 << 1)
};

/// The IMK location to offset mapping mode type.
typedef NSInteger IMKLocationToOffsetMappingMode;

/// IMK text orientation name.
extern const NSString *IMKTextOrientationName;

@class IMKClient;

/// Messages of the IMK text input protocol.
@protocol IMKTextInput
/// Insert text.
- (void)insertText:(id)string replacementRange:(NSRange)replacementRange;
/// Set marked text.
- (void)setMarkedText:(id)string selectionRange:(NSRange)selectionRange replacementRange:(NSRange)replacementRange;
/// Selected range.
- (NSRange)selectedRange;
/// Marked range.
- (NSRange)markedRange;
/// Attributed substring from range.
- (NSAttributedString *)attributedSubstringFromRange:(NSRange)range;
/// Length.
- (NSInteger)length;
/// Character index for point.
- (NSInteger)characterIndexForPoint:(NSPoint)point tracking:(IMKLocationToOffsetMappingMode)mappingMode inMarkedRange:(BOOL *)inMarkedRange;
/// Attributes for character index.
- (NSDictionary *)attributesForCharacterIndex:(NSUInteger)index lineHeightRectangle:(NSRect *)lineRect;
/// Valid attributes for marked text.
- (NSArray *)validAttributesForMarkedText;
/// Override keyboard with keyboard named.
- (void)overrideKeyboardWithKeyboardNamed:(NSString *)keyboardUniqueName;
/// Select input mode.
- (void)selectInputMode:(NSString *)modeIdentifier;
/// Supports unicode.
- (BOOL)supportsUnicode;
/// Bundle identifier.
- (NSString *)bundleIdentifier;
/// Window level.
- (CGWindowLevel)windowLevel;
/// Supports property.
- (BOOL)supportsProperty:(TSMDocumentPropertyTag)property;
/// Unique client identifier string.
- (NSString *)uniqueClientIdentifierString AVAILABLE_MAC_OS_X_VERSION_10_7_AND_LATER;
/// String from range.
- (NSString *)stringFromRange:(NSRange)range actualRange:(NSRangePointer)actualRange AVAILABLE_MAC_OS_X_VERSION_10_7_AND_LATER;
/// First rect for character range.
- (NSRect)firstRectForCharacterRange:(NSRange)aRange actualRange:(NSRangePointer)actualRange AVAILABLE_MAC_OS_X_VERSION_10_7_AND_LATER;
@end

/// Messages of the IMK unicode text input protocol.
@protocol IMKUnicodeTextInput
/// Insert text.
- (void)insertText:(id)string;
@end

#ifdef __cplusplus
}
#endif

#endif /* __OBJC__ */
#endif /* __IMKINPUTSESSION__ */
