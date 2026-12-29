/* Strings whose characters have attributes, and Markdown read as one. See
 * NSAttributedString, NSMutableAttributedString and NSPresentationIntent in
 * Apple's Foundation documentation. */
#ifndef _SYSROOT_NS_ATTRIBUTEDSTRING_H
#define _SYSROOT_NS_ATTRIBUTEDSTRING_H

#include <Foundation/NSDictionary.h>
#include <Foundation/NSString.h>

@class NSError, NSLocale, NSURL;

NS_ASSUME_NONNULL_BEGIN

/* An attribute's name. */
typedef NSString *NSAttributedStringKey NS_TYPED_EXTENSIBLE_ENUM NS_SWIFT_NAME(NSAttributedString.Key);

FOUNDATION_EXPORT
@interface NSAttributedString : NSObject <NSCopying, NSMutableCopying, NSSecureCoding>

/* The methods a subclass must have. The range is one around the index with
 * the same attributes, not always the longest. */
@property (readonly, copy) NSString *string;
- (NSDictionary<NSAttributedStringKey, id> *)attributesAtIndex:(NSUInteger)index
                                                effectiveRange:(nullable NSRangePointer)range;

@end

typedef NS_OPTIONS(NSUInteger, NSAttributedStringEnumerationOptions) {
    NSAttributedStringEnumerationReverse = 1UL << 1,
    NSAttributedStringEnumerationLongestEffectiveRangeNotRequired = 1UL << 20
} NS_SWIFT_NAME(NSAttributedString.EnumerationOptions);

@interface NSAttributedString (NSExtendedAttributedString)

@property (readonly) NSUInteger length;
- (nullable id)attribute:(NSAttributedStringKey)name
                 atIndex:(NSUInteger)index
          effectiveRange:(nullable NSRangePointer)range;
- (NSAttributedString *)attributedSubstringFromRange:(NSRange)range;

/* The longest range within limits. */
- (NSDictionary<NSAttributedStringKey, id> *)attributesAtIndex:(NSUInteger)index
                                         longestEffectiveRange:(nullable NSRangePointer)range
                                                       inRange:(NSRange)limits;
- (nullable id)attribute:(NSAttributedStringKey)name
                  atIndex:(NSUInteger)index
    longestEffectiveRange:(nullable NSRangePointer)range
                  inRange:(NSRange)limits;

- (BOOL)isEqualToAttributedString:(NSAttributedString *)other;

- (instancetype)initWithString:(NSString *)string;
- (instancetype)initWithString:(NSString *)string attributes:(nullable NSDictionary<NSAttributedStringKey, id> *)attributes;
- (instancetype)initWithAttributedString:(NSAttributedString *)string;

/* Run by run, of all attributes or of one. */
- (void)enumerateAttributesInRange:(NSRange)range
                           options:(NSAttributedStringEnumerationOptions)options
                        usingBlock:(void(NS_NOESCAPE ^)(NSDictionary<NSAttributedStringKey, id> *attributes, NSRange range,
                                                        BOOL *stop))block;
- (void)enumerateAttribute:(NSAttributedStringKey)name
                   inRange:(NSRange)range
                   options:(NSAttributedStringEnumerationOptions)options
                usingBlock:(void(NS_NOESCAPE ^)(id _Nullable value, NSRange range, BOOL *stop))block;

@end

FOUNDATION_EXPORT
@interface NSMutableAttributedString : NSAttributedString
/* The methods a subclass must add. */
- (void)replaceCharactersInRange:(NSRange)range withString:(NSString *)string;
- (void)setAttributes:(nullable NSDictionary<NSAttributedStringKey, id> *)attributes range:(NSRange)range;
@end

@interface NSMutableAttributedString (NSExtendedMutableAttributedString)

/* The text: an edit to it moves the attributes along. */
@property (readonly, retain) NSMutableString *mutableString;

- (void)addAttribute:(NSAttributedStringKey)name value:(id)value range:(NSRange)range;
- (void)addAttributes:(NSDictionary<NSAttributedStringKey, id> *)attributes range:(NSRange)range;
- (void)removeAttribute:(NSAttributedStringKey)name range:(NSRange)range;

- (void)replaceCharactersInRange:(NSRange)range withAttributedString:(NSAttributedString *)string;
- (void)insertAttributedString:(NSAttributedString *)string atIndex:(NSUInteger)index;
- (void)appendAttributedString:(NSAttributedString *)string;
- (void)deleteCharactersInRange:(NSRange)range;
- (void)setAttributedString:(NSAttributedString *)string;

/* Around many edits, so that they are taken together. */
- (void)beginEditing;
- (void)endEditing;

@end

/* How a format's arguments are put into it: with their own attributes alone,
 * and with each marked by the index of the argument it came from. */
typedef NS_OPTIONS(NSUInteger, NSAttributedStringFormattingOptions) {
    NSAttributedStringFormattingInsertArgumentAttributesWithoutMerging = 1UL << 0,
    NSAttributedStringFormattingApplyReplacementIndexAttribute = 1UL << 1
} NS_REFINED_FOR_SWIFT;

@interface NSAttributedString (NSAttributedStringFormatting)

/* An attributed format with its arguments put in, for a locale. */
- (instancetype)initWithFormat:(NSAttributedString *)format
                       options:(NSAttributedStringFormattingOptions)options
                        locale:(nullable NSLocale *)locale, ... NS_REFINED_FOR_SWIFT;
- (instancetype)initWithFormat:(NSAttributedString *)format
                       options:(NSAttributedStringFormattingOptions)options
                        locale:(nullable NSLocale *)locale
                     arguments:(va_list)arguments NS_REFINED_FOR_SWIFT;

@end

/* What Markdown says of characters in a paragraph, and the attribute that
 * says it. */
typedef NS_OPTIONS(NSUInteger, NSInlinePresentationIntent) {
    NSInlinePresentationIntentEmphasized = 1UL << 0,
    NSInlinePresentationIntentStronglyEmphasized = 1UL << 1,
    NSInlinePresentationIntentCode = 1UL << 2,
    NSInlinePresentationIntentStrikethrough = 1UL << 5,
    NSInlinePresentationIntentSoftBreak = 1UL << 6,
    NSInlinePresentationIntentLineBreak = 1UL << 7,
    NSInlinePresentationIntentInlineHTML = 1UL << 8,
    NSInlinePresentationIntentBlockHTML = 1UL << 9
} NS_SWIFT_NAME(InlinePresentationIntent);

FOUNDATION_EXPORT const NSAttributedStringKey NSInlinePresentationIntentAttributeName NS_SWIFT_NAME(inlinePresentationIntent);
FOUNDATION_EXPORT const NSAttributedStringKey NSPresentationIntentAttributeName;
FOUNDATION_EXPORT const NSAttributedStringKey NSAlternateDescriptionAttributeName NS_SWIFT_NAME(alternateDescription);
FOUNDATION_EXPORT const NSAttributedStringKey NSImageURLAttributeName NS_SWIFT_NAME(imageURL);
FOUNDATION_EXPORT const NSAttributedStringKey NSLanguageIdentifierAttributeName NS_SWIFT_NAME(languageIdentifier);
FOUNDATION_EXPORT const NSAttributedStringKey NSMarkdownSourcePositionAttributeName NS_SWIFT_NAME(markdownSourcePosition);

/* Where in the Markdown a run came from: lines and columns, from 1, in
 * UTF-8, the end included. Swift's is a structure of its own. */
FOUNDATION_EXPORT NS_REFINED_FOR_SWIFT
@interface NSAttributedStringMarkdownSourcePosition : NSObject <NSCopying, NSSecureCoding>
@property (readonly) NSInteger startLine;
@property (readonly) NSInteger startColumn;
@property (readonly) NSInteger endLine;
@property (readonly) NSInteger endColumn;
- (instancetype)initWithStartLine:(NSInteger)startLine
                      startColumn:(NSInteger)startColumn
                          endLine:(NSInteger)endLine
                        endColumn:(NSInteger)endColumn;
- (NSRange)rangeInString:(NSString *)markdown;
@end

/* What becomes of Markdown with mistakes in it. */
typedef NS_ENUM(NSInteger, NSAttributedStringMarkdownParsingFailurePolicy) {
    NSAttributedStringMarkdownParsingFailureReturnError = 0,
    NSAttributedStringMarkdownParsingFailureReturnPartiallyParsedIfPossible = 1
} NS_REFINED_FOR_SWIFT;

/* How much of Markdown is read: all, or what is inside a paragraph. */
typedef NS_ENUM(NSInteger, NSAttributedStringMarkdownInterpretedSyntax) {
    NSAttributedStringMarkdownInterpretedSyntaxFull = 0,
    NSAttributedStringMarkdownInterpretedSyntaxInlineOnly = 1,
    NSAttributedStringMarkdownInterpretedSyntaxInlineOnlyPreservingWhitespace = 2
} NS_REFINED_FOR_SWIFT;

FOUNDATION_EXPORT NS_REFINED_FOR_SWIFT
@interface NSAttributedStringMarkdownParsingOptions : NSObject <NSCopying>
- (instancetype)init;
@property BOOL allowsExtendedAttributes;
@property NSAttributedStringMarkdownInterpretedSyntax interpretedSyntax;
@property NSAttributedStringMarkdownParsingFailurePolicy failurePolicy;
@property (nullable, copy) NSString *languageCode;
@property BOOL appliesSourcePositionAttributes;
@end

@interface NSAttributedString (NSAttributedStringCreateFromMarkdown)
- (nullable instancetype)initWithContentsOfMarkdownFileAtURL:(NSURL *)url
                                                     options:(nullable NSAttributedStringMarkdownParsingOptions *)options
                                                     baseURL:(nullable NSURL *)base
                                                       error:(NSError **)error NS_REFINED_FOR_SWIFT;
- (nullable instancetype)initWithMarkdown:(NSData *)markdown
                                  options:(nullable NSAttributedStringMarkdownParsingOptions *)options
                                  baseURL:(nullable NSURL *)base
                                    error:(NSError **)error NS_REFINED_FOR_SWIFT;
- (nullable instancetype)initWithMarkdownString:(NSString *)markdown
                                        options:(nullable NSAttributedStringMarkdownParsingOptions *)options
                                        baseURL:(nullable NSURL *)base
                                          error:(NSError **)error NS_REFINED_FOR_SWIFT;
@end

/* What the blocks of a document are: a paragraph, a list, a table. */
typedef NS_ENUM(NSInteger, NSPresentationIntentKind) {
    NSPresentationIntentKindParagraph,
    NSPresentationIntentKindHeader,
    NSPresentationIntentKindOrderedList,
    NSPresentationIntentKindUnorderedList,
    NSPresentationIntentKindListItem,
    NSPresentationIntentKindCodeBlock,
    NSPresentationIntentKindBlockQuote,
    NSPresentationIntentKindThematicBreak,
    NSPresentationIntentKindTable,
    NSPresentationIntentKindTableHeaderRow,
    NSPresentationIntentKindTableRow,
    NSPresentationIntentKindTableCell
} NS_REFINED_FOR_SWIFT;

typedef NS_ENUM(NSInteger, NSPresentationIntentTableColumnAlignment) {
    NSPresentationIntentTableColumnAlignmentLeft,
    NSPresentationIntentTableColumnAlignmentCenter,
    NSPresentationIntentTableColumnAlignmentRight
} NS_REFINED_FOR_SWIFT;

/* A block and those it is in. Runs of one block have the same identity. */
FOUNDATION_EXPORT NS_REFINED_FOR_SWIFT
@interface NSPresentationIntent : NSObject <NSCopying, NSSecureCoding>

@property (readonly) NSPresentationIntentKind intentKind;
@property (readonly, nullable, strong) NSPresentationIntent *parentIntent;
@property (readonly) NSInteger identity;
- (instancetype)init NS_UNAVAILABLE;

+ (NSPresentationIntent *)paragraphIntentWithIdentity:(NSInteger)identity
                                   nestedInsideIntent:(nullable NSPresentationIntent *)parent;
+ (NSPresentationIntent *)headerIntentWithIdentity:(NSInteger)identity
                                             level:(NSInteger)level
                                nestedInsideIntent:(nullable NSPresentationIntent *)parent;
+ (NSPresentationIntent *)codeBlockIntentWithIdentity:(NSInteger)identity
                                         languageHint:(nullable NSString *)language
                                   nestedInsideIntent:(nullable NSPresentationIntent *)parent;
+ (NSPresentationIntent *)thematicBreakIntentWithIdentity:(NSInteger)identity
                                       nestedInsideIntent:(nullable NSPresentationIntent *)parent;
+ (NSPresentationIntent *)orderedListIntentWithIdentity:(NSInteger)identity
                                     nestedInsideIntent:(nullable NSPresentationIntent *)parent;
+ (NSPresentationIntent *)unorderedListIntentWithIdentity:(NSInteger)identity
                                       nestedInsideIntent:(nullable NSPresentationIntent *)parent;
+ (NSPresentationIntent *)listItemIntentWithIdentity:(NSInteger)identity
                                             ordinal:(NSInteger)ordinal
                                  nestedInsideIntent:(nullable NSPresentationIntent *)parent;
+ (NSPresentationIntent *)blockQuoteIntentWithIdentity:(NSInteger)identity
                                    nestedInsideIntent:(nullable NSPresentationIntent *)parent;
+ (NSPresentationIntent *)tableIntentWithIdentity:(NSInteger)identity
                                      columnCount:(NSInteger)count
                                       alignments:(NSArray<NSNumber *> *)alignments
                               nestedInsideIntent:(nullable NSPresentationIntent *)parent;
+ (NSPresentationIntent *)tableHeaderRowIntentWithIdentity:(NSInteger)identity
                                        nestedInsideIntent:(nullable NSPresentationIntent *)parent;
+ (NSPresentationIntent *)tableRowIntentWithIdentity:(NSInteger)identity
                                                 row:(NSInteger)row
                                  nestedInsideIntent:(nullable NSPresentationIntent *)parent;
+ (NSPresentationIntent *)tableCellIntentWithIdentity:(NSInteger)identity
                                               column:(NSInteger)column
                                   nestedInsideIntent:(nullable NSPresentationIntent *)parent;

/* What some kinds have besides: a list item's number, a table's columns, a
 * header's level, a code block's language, a cell's place. */
@property (readonly) NSInteger ordinal;
@property (nullable, readonly) NSArray<NSNumber *> *columnAlignments;
@property (readonly) NSInteger columnCount;
@property (readonly) NSInteger headerLevel;
@property (nullable, readonly, copy) NSString *languageHint;
@property (readonly) NSInteger column;
@property (readonly) NSInteger row;

/* How many lists and quotes it is in. */
@property (readonly) NSInteger indentationLevel;
- (BOOL)isEquivalentToPresentationIntent:(NSPresentationIntent *)other;

@end

NS_ASSUME_NONNULL_END

#endif
