#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>
#import <AppKit/NSAttributedString.h>
#import <AppKit/NSFontManager.h>
#import <AppKit/NSText.h>
#import <AppKit/NSTextAttachment.h>

@class NSTextBlock, NSTextTable, NSTextList, NSAdaptiveImageGlyph;

NS_ASSUME_NONNULL_BEGIN

// Mac Catalyst has these from UIKit's headers, as with the SDK: they are declared here for macOS only.
#if !TARGET_OS_IPHONE

/// Reading and writing attributed strings as documents: plain text, Rich
/// Text Format, RTFD (Rich Text Format with its attachments in a directory)
/// and HTML. The document type is taken from the options, or found from the
/// data. Word, OpenDocument and web archive documents are not read or
/// written; asking for them fails with an error.
@interface NSAttributedString (NSAttributedStringDocumentFormats)
/// Reads the file at the URL.
- (nullable instancetype)initWithURL:(NSURL *)url options:(NSDictionary<NSAttributedStringDocumentReadingOptionKey, id> *)options documentAttributes:(NSDictionary<NSAttributedStringDocumentAttributeKey, id> * __nullable * __nullable)dict error:(NSError **)error API_AVAILABLE(macos(10.4));
/// Reads the data.
- (nullable instancetype)initWithData:(NSData *)data options:(NSDictionary<NSAttributedStringDocumentReadingOptionKey, id> *)options documentAttributes:(NSDictionary<NSAttributedStringDocumentAttributeKey, id> * __nullable * __nullable)dict error:(NSError **)error API_AVAILABLE(macos(10.0));
/// The range as a document of the type the attributes name.
- (nullable NSData *)dataFromRange:(NSRange)range documentAttributes:(NSDictionary<NSAttributedStringDocumentAttributeKey, id> *)dict error:(NSError **)error API_AVAILABLE(macos(10.0));
/// The range as a file wrapper: a directory for RTFD, a regular file for the others.
- (nullable NSFileWrapper *)fileWrapperFromRange:(NSRange)range documentAttributes:(NSDictionary<NSAttributedStringDocumentAttributeKey, id> *)dict error:(NSError **)error API_AVAILABLE(macos(10.0));
@end

/// Reading a document into a mutable attributed string, in place of its text.
@interface NSMutableAttributedString (NSMutableAttributedStringDocumentFormats)
/// Replaces the text with the file at the URL.
- (BOOL)readFromURL:(NSURL *)url options:(NSDictionary<NSAttributedStringDocumentReadingOptionKey, id> *)opts documentAttributes:(NSDictionary<NSAttributedStringDocumentAttributeKey, id> * __nullable * __nullable)dict error:(NSError **)error NS_SWIFT_NAME(read(from:options:documentAttributes:)) API_AVAILABLE(macos(10.5));
/// Replaces the text with the document in the data.
- (BOOL)readFromData:(NSData *)data options:(NSDictionary<NSAttributedStringDocumentReadingOptionKey, id> *)opts documentAttributes:(NSDictionary<NSAttributedStringDocumentAttributeKey, id> * __nullable * __nullable)dict error:(NSError **)error NS_SWIFT_NAME(read(from:options:documentAttributes:)) API_AVAILABLE(macos(10.0));
@end

/// Questions about attachments.
@interface NSAttributedString (NSAttributedStringKitAdditions)
/// Whether an attachment is in the range.
- (BOOL)containsAttachmentsInRange:(NSRange)range API_AVAILABLE(macos(10.11));
/// Whether the range is best kept as RTFD: it holds an attachment or an adaptive image glyph.
- (BOOL)prefersRTFDInRange:(NSRange)range API_AVAILABLE(macos(15.0));
@end

/// Fixing attributes after an edit.
@interface NSMutableAttributedString (NSAttributedStringAttributeFixing)
/// Fixes the fonts, the paragraph styles and the attachments of the range.
- (void)fixAttributesInRange:(NSRange)range API_AVAILABLE(macos(10.0));
@end

/// The three parts of fixing attributes.
@interface NSMutableAttributedString (NSAttributedStringAppKitAttributeFixing)
/// Gives characters the font has no glyphs for a font that has them.
- (void)fixFontAttributeInRange:(NSRange)range;
/// Makes each paragraph have one paragraph style, its first character's.
- (void)fixParagraphStyleAttributeInRange:(NSRange)range;
/// Removes attachments from characters other than the attachment character.
- (void)fixAttachmentAttributeInRange:(NSRange)range;
@end

/// The document formats as older initializers and writers.
@interface NSAttributedString (NSAttributedStringAppKitDocumentFormats)
/// Reads Rich Text Format.
- (nullable instancetype)initWithRTF:(NSData *)data documentAttributes:(NSDictionary<NSAttributedStringDocumentAttributeKey, id> * _Nullable * _Nullable)dict;
/// Reads RTFD in its flat, serialized form.
- (nullable instancetype)initWithRTFD:(NSData *)data documentAttributes:(NSDictionary<NSAttributedStringDocumentAttributeKey, id> * _Nullable * _Nullable)dict;
/// Reads HTML.
- (nullable instancetype)initWithHTML:(NSData *)data documentAttributes:(NSDictionary<NSAttributedStringDocumentAttributeKey, id> * _Nullable * _Nullable)dict;
/// Reads HTML whose links are relative to the URL.
- (nullable instancetype)initWithHTML:(NSData *)data baseURL:(NSURL *)base documentAttributes:(NSDictionary<NSAttributedStringDocumentAttributeKey, id> * _Nullable * _Nullable)dict;
/// Reads a Word document; not supported, so always nil.
- (nullable instancetype)initWithDocFormat:(NSData *)data documentAttributes:(NSDictionary<NSAttributedStringDocumentAttributeKey, id> * _Nullable * _Nullable)dict;
/// Reads HTML with options.
- (nullable instancetype)initWithHTML:(NSData *)data options:(NSDictionary<NSAttributedStringDocumentReadingOptionKey, id> *)options documentAttributes:(NSDictionary<NSAttributedStringDocumentAttributeKey, id> * _Nullable * _Nullable)dict;
/// Reads an RTFD directory.
- (nullable instancetype)initWithRTFDFileWrapper:(NSFileWrapper *)wrapper documentAttributes:(NSDictionary<NSAttributedStringDocumentAttributeKey, id> * _Nullable * _Nullable)dict;
/// The range as Rich Text Format, attachments left out.
- (nullable NSData *)RTFFromRange:(NSRange)range documentAttributes:(NSDictionary<NSAttributedStringDocumentAttributeKey, id> *)dict;
/// The range as serialized RTFD.
- (nullable NSData *)RTFDFromRange:(NSRange)range documentAttributes:(NSDictionary<NSAttributedStringDocumentAttributeKey, id> *)dict;
/// The range as an RTFD directory.
- (nullable NSFileWrapper *)RTFDFileWrapperFromRange:(NSRange)range documentAttributes:(NSDictionary<NSAttributedStringDocumentAttributeKey, id> *)dict;
/// The range as a Word document; not supported, so always nil.
- (nullable NSData *)docFormatFromRange:(NSRange)range documentAttributes:(NSDictionary<NSAttributedStringDocumentAttributeKey, id> *)dict;
@end

/// Text questions the text system asks.
@interface NSAttributedString (NSAttributedStringAppKitAdditions)
/// The character attributes at the start of the range: everything but the paragraph style.
- (NSDictionary<NSAttributedStringKey, id> *)fontAttributesInRange:(NSRange)range;
/// The paragraph attributes at the start of the range: the paragraph style.
- (NSDictionary<NSAttributedStringKey, id> *)rulerAttributesInRange:(NSRange)range;
/// The last place before the location, within the range, where a line may break, or NSNotFound.
- (NSUInteger)lineBreakBeforeIndex:(NSUInteger)location withinRange:(NSRange)aRange;
/// The last place before the location where a line may break, splitting a word with a hyphen if need be, or NSNotFound.
- (NSUInteger)lineBreakByHyphenatingBeforeIndex:(NSUInteger)location withinRange:(NSRange)aRange;
/// The word a double click at the location selects.
- (NSRange)doubleClickAtIndex:(NSUInteger)location;
/// The end of the next word, or the start of the previous one.
- (NSUInteger)nextWordFromIndex:(NSUInteger)location forward:(BOOL)isForward;
/// The range of the paragraphs in the text block at the location.
- (NSRange)rangeOfTextBlock:(NSTextBlock *)block atIndex:(NSUInteger)location;
/// The range of the paragraphs in the table at the location.
- (NSRange)rangeOfTextTable:(NSTextTable *)table atIndex:(NSUInteger)location;
/// The range of the paragraphs in the list at the location.
- (NSRange)rangeOfTextList:(NSTextList *)list atIndex:(NSUInteger)location;
/// The number of the list item at the location.
- (NSInteger)itemNumberInTextList:(NSTextList *)list atIndex:(NSUInteger)location;
@end

/// The types attributed strings are read from.
@interface NSAttributedString (NSAttributedStringPasteboardAdditions)
/// The type identifiers of the documents that can be read.
@property(class, readonly, copy) NSArray<NSString *> *textTypes API_AVAILABLE(macos(10.5));
/// The same, with plain text in any encoding.
@property(class, readonly, copy) NSArray<NSString *> *textUnfilteredTypes API_AVAILABLE(macos(10.5));
@end

/// Changes the text system makes to ranges.
@interface NSMutableAttributedString (NSMutableAttributedStringAppKitAdditions)
/// Raises the range one superscript level.
- (void)superscriptRange:(NSRange)range;
/// Lowers the range one superscript level.
- (void)subscriptRange:(NSRange)range;
/// Puts the range back on the baseline.
- (void)unscriptRange:(NSRange)range;
/// Converts the fonts of the range with the font manager.
- (void)applyFontTraits:(NSFontTraitMask)traitMask range:(NSRange)range;
/// Aligns the paragraphs of the range.
- (void)setAlignment:(NSTextAlignment)alignment range:(NSRange)range;
/// Sets the writing direction of the paragraphs of the range.
- (void)setBaseWritingDirection:(NSWritingDirection)writingDirection range:(NSRange)range;
@end

/// Older ways to ask the same.
@interface NSAttributedString (NSDeprecatedKitAdditions)
/// Whether there is an attachment anywhere.
@property (readonly) BOOL containsAttachments;
/// The file types that can be read.
+ (NSArray *)textFileTypes;
/// The pasteboard types that can be read.
+ (NSArray *)textPasteboardTypes;
/// The file types that can be read, plain text in any encoding included.
+ (NSArray *)textUnfilteredFileTypes;
/// The pasteboard types that can be read, plain text in any encoding included.
+ (NSArray *)textUnfilteredPasteboardTypes;
/// Reads the file at the URL.
- (nullable instancetype)initWithURL:(NSURL *)url documentAttributes:(NSDictionary* _Nullable * _Nullable)dict API_DEPRECATED("Use -initWithURL:options:documentAttributes:error: instead", macos(10.0,10.11));
/// Reads the file at the path.
- (nullable instancetype)initWithPath:(NSString *)path documentAttributes:(NSDictionary* _Nullable * _Nullable)dict API_DEPRECATED("Use -initWithURL:options:documentAttributes:error: instead", macos(10.0,10.11));
/// The link at the location, from a link attribute or a URL in the text.
- (nullable NSURL *)URLAtIndex:(NSUInteger)location effectiveRange:(NSRangePointer)effectiveRange API_DEPRECATED("Use NSDataDetector instead", macos(10.5,10.11));
@end

/// Older reading.
@interface NSMutableAttributedString (NSDeprecatedKitAdditions)
/// Replaces the text with the file at the URL.
- (BOOL)readFromURL:(NSURL *)url options:(NSDictionary *)options documentAttributes:(NSDictionary* _Nullable * _Nullable)dict NS_SWIFT_NAME(read(fromURL:options:documentAttributes:)) API_DEPRECATED("Use -readFromURL:options:documentAttributes:error: instead", macos(10.0,10.11));
/// Replaces the text with the document in the data.
- (BOOL)readFromData:(NSData *)data options:(NSDictionary *)options documentAttributes:(NSDictionary* _Nullable * _Nullable)dict NS_SWIFT_NAME(read(fromData:options:documentAttributes:)) API_DEPRECATED("Use -readFromData:options:documentAttributes:error: instead", macos(10.0,10.11));
@end

/// Attachments with attributes.
@interface NSAttributedString (NSAttributedStringAttachmentAttributes)
/// One attachment character with the attachment and the attributes.
+ (instancetype)attributedStringWithAttachment:(NSTextAttachment *)attachment attributes:(NSDictionary<NSAttributedStringKey, id> *)attributes API_AVAILABLE(macos(15.0));
@end

/// Reloading attachments from files.
@interface NSMutableAttributedString (NSMutableAttributedStringAttachmentConveniences)
/// Reloads each attachment whose file wrapper names a file in the directory at the path.
- (void)updateAttachmentsFromPath:(NSString *)path;
@end

/// Adaptive image glyphs in text.
@interface NSAttributedString (NSAttributedStringAdaptiveImageGlyphConveniences)
/// One attachment character with the glyph and the attributes.
+ (instancetype)attributedStringWithAdaptiveImageGlyph:(NSAdaptiveImageGlyph *)adaptiveImageGlyph attributes:(NSDictionary<NSAttributedStringKey, id> *)attributes API_AVAILABLE(macos(15.0));
@end

#endif

NS_ASSUME_NONNULL_END
