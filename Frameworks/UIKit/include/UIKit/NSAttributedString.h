#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// How a line under or through text is drawn: its style in the low byte, its pattern in the next, and whether it skips spaces.
typedef NS_OPTIONS(NSInteger, NSUnderlineStyle) {
    /// No line.
    NSUnderlineStyleNone = 0x00,
    /// One thin line.
    NSUnderlineStyleSingle NS_SWIFT_NAME(single) = 0x01,
    /// One thick line.
    NSUnderlineStyleThick NS_SWIFT_NAME(thick) API_AVAILABLE(macos(10.0), ios(7.0), tvos(9.0), watchos(2.0), visionos(1.0)) = 0x02,
    /// Two thin lines.
    NSUnderlineStyleDouble NS_SWIFT_NAME(double) API_AVAILABLE(macos(10.0), ios(7.0), tvos(9.0), watchos(2.0), visionos(1.0)) = 0x09,
    /// An unbroken line.
    NSUnderlineStylePatternSolid API_AVAILABLE(macos(10.0), ios(7.0), tvos(9.0), watchos(2.0), visionos(1.0)) = 0x0000,
    /// A dotted line.
    NSUnderlineStylePatternDot API_AVAILABLE(macos(10.0), ios(7.0), tvos(9.0), watchos(2.0), visionos(1.0)) = 0x0100,
    /// A dashed line.
    NSUnderlineStylePatternDash API_AVAILABLE(macos(10.0), ios(7.0), tvos(9.0), watchos(2.0), visionos(1.0)) = 0x0200,
    /// Dashes and dots in turn.
    NSUnderlineStylePatternDashDot API_AVAILABLE(macos(10.0), ios(7.0), tvos(9.0), watchos(2.0), visionos(1.0)) = 0x0300,
    /// A dash and two dots in turn.
    NSUnderlineStylePatternDashDotDot API_AVAILABLE(macos(10.0), ios(7.0), tvos(9.0), watchos(2.0), visionos(1.0)) = 0x0400,
    /// Only under words, not the spaces between them.
    NSUnderlineStyleByWord API_AVAILABLE(macos(10.0), ios(7.0), tvos(9.0), watchos(2.0), visionos(1.0)) = 0x8000,
} API_AVAILABLE(macos(10.0), ios(6.0), tvos(9.0), watchos(2.0), visionos(1.0));

/// The older name of an unbroken line's pattern.
static const NSUnderlineStyle NSUnderlinePatternSolid API_DEPRECATED_WITH_REPLACEMENT("NSUnderlineStylePatternSolid", macos(10.0, API_TO_BE_DEPRECATED), ios(7.0, API_TO_BE_DEPRECATED), watchos(2.0, API_TO_BE_DEPRECATED), tvos(9.0, API_TO_BE_DEPRECATED), visionos(1.0, 1.0)) = NSUnderlineStylePatternSolid;
/// The older name of the dotted pattern.
static const NSUnderlineStyle NSUnderlinePatternDot API_DEPRECATED_WITH_REPLACEMENT("NSUnderlineStylePatternDot", macos(10.0, API_TO_BE_DEPRECATED), ios(7.0, API_TO_BE_DEPRECATED), watchos(2.0, API_TO_BE_DEPRECATED), tvos(9.0, API_TO_BE_DEPRECATED), visionos(1.0, 1.0)) = NSUnderlineStylePatternDot;
/// The older name of the dashed pattern.
static const NSUnderlineStyle NSUnderlinePatternDash API_DEPRECATED_WITH_REPLACEMENT("NSUnderlineStylePatternDash", macos(10.0, API_TO_BE_DEPRECATED), ios(7.0, API_TO_BE_DEPRECATED), watchos(2.0, API_TO_BE_DEPRECATED), tvos(9.0, API_TO_BE_DEPRECATED), visionos(1.0, 1.0)) = NSUnderlineStylePatternDash;
/// The older name of the dash-dot pattern.
static const NSUnderlineStyle NSUnderlinePatternDashDot API_DEPRECATED_WITH_REPLACEMENT("NSUnderlineStylePatternDashDot", macos(10.0, API_TO_BE_DEPRECATED), ios(7.0, API_TO_BE_DEPRECATED), watchos(2.0, API_TO_BE_DEPRECATED), tvos(9.0, API_TO_BE_DEPRECATED), visionos(1.0, 1.0)) = NSUnderlineStylePatternDashDot;
/// The older name of the dash-dot-dot pattern.
static const NSUnderlineStyle NSUnderlinePatternDashDotDot API_DEPRECATED_WITH_REPLACEMENT("NSUnderlineStylePatternDashDotDot", macos(10.0, API_TO_BE_DEPRECATED), ios(7.0, API_TO_BE_DEPRECATED), watchos(2.0, API_TO_BE_DEPRECATED), tvos(9.0, API_TO_BE_DEPRECATED), visionos(1.0, 1.0)) = NSUnderlineStylePatternDashDotDot;
/// The older name of underlining words only.
static const NSUnderlineStyle NSUnderlineByWord API_DEPRECATED_WITH_REPLACEMENT("NSUnderlineStyleByWord", macos(10.0, API_TO_BE_DEPRECATED), ios(7.0, API_TO_BE_DEPRECATED), watchos(2.0, API_TO_BE_DEPRECATED), tvos(9.0, API_TO_BE_DEPRECATED), visionos(1.0, 1.0)) = NSUnderlineStyleByWord;

/// The kinds of document an attributed string is read from and written to.
typedef NSString * NSAttributedStringDocumentType NS_TYPED_EXTENSIBLE_ENUM NS_SWIFT_NAME(NSAttributedString.DocumentType) API_AVAILABLE(ios(7.0), macCatalyst(13.1));
/// The keys of the attributes that describe a document.
typedef NSString * NSAttributedStringDocumentAttributeKey NS_TYPED_EXTENSIBLE_ENUM NS_SWIFT_NAME(NSAttributedString.DocumentAttributeKey) API_AVAILABLE(ios(7.0), macCatalyst(13.1));
/// The keys of the options of reading a document.
typedef NSString * NSAttributedStringDocumentReadingOptionKey NS_TYPED_EXTENSIBLE_ENUM NS_SWIFT_NAME(NSAttributedString.DocumentReadingOptionKey) API_AVAILABLE(ios(6.0), macCatalyst(13.1));

/// The kinds of effect text can be drawn with.
typedef NSString * NSTextEffectStyle NS_TYPED_ENUM NS_SWIFT_NAME(NSAttributedString.TextEffectStyle) API_AVAILABLE(macos(10.10), ios(7.0), tvos(9.0), watchos(2.0), visionos(1.0));
/// Text that looks pressed into the page.
FOUNDATION_EXPORT NSTextEffectStyle const NSTextEffectLetterpressStyle API_AVAILABLE(macos(10.10), ios(7.0), tvos(9.0), watchos(2.0), visionos(1.0));

/// Plain text.
FOUNDATION_EXPORT NSAttributedStringDocumentType const NSPlainTextDocumentType NS_SWIFT_NAME(plain) API_AVAILABLE(ios(7.0), macCatalyst(13.1));
/// The document's kind.
FOUNDATION_EXPORT NSAttributedStringDocumentAttributeKey const NSDocumentTypeDocumentAttribute NS_SWIFT_NAME(documentType) API_AVAILABLE(ios(7.0), macCatalyst(13.1));
/// The string encoding of plain text, as a number.
FOUNDATION_EXPORT NSAttributedStringDocumentAttributeKey const NSCharacterEncodingDocumentAttribute NS_SWIFT_NAME(characterEncoding) API_AVAILABLE(ios(7.0), macCatalyst(13.1));
/// The kind of document to read, instead of guessing it.
FOUNDATION_EXPORT NSAttributedStringDocumentReadingOptionKey const NSDocumentTypeDocumentOption NS_SWIFT_NAME(documentType) API_AVAILABLE(ios(6.0), macCatalyst(13.1));
/// The string encoding to read plain text in, as a number.
FOUNDATION_EXPORT NSAttributedStringDocumentReadingOptionKey const NSCharacterEncodingDocumentOption NS_SWIFT_NAME(characterEncoding) API_AVAILABLE(ios(6.0), macCatalyst(13.1));
/// The attributes given to plain text that is read.
FOUNDATION_EXPORT NSAttributedStringDocumentReadingOptionKey const NSDefaultAttributesDocumentOption NS_SWIFT_NAME(defaultAttributes) API_AVAILABLE(ios(6.0), macCatalyst(13.1));

/// Reading and writing attributed strings as documents. Plain text is read and written; the archived attributed
/// string type is also offered to item providers. Rich text, RTFD, HTML and web archives are not read or written
/// here and end in an error.
@interface NSAttributedString (NSAttributedStringDocuments)
/// Reads a document at a URL; a missing file ends in the file's reading error.
- (nullable instancetype)initWithURL:(NSURL *)url options:(NSDictionary<NSAttributedStringDocumentReadingOptionKey, id> *)options documentAttributes:(NSDictionary<NSAttributedStringDocumentAttributeKey, id> * _Nullable * _Nullable)dict error:(NSError **)error API_AVAILABLE(ios(9.0));
/// Reads a document from data, as plain text when no type is given.
- (nullable instancetype)initWithData:(NSData *)data options:(NSDictionary<NSAttributedStringDocumentReadingOptionKey, id> *)options documentAttributes:(NSDictionary<NSAttributedStringDocumentAttributeKey, id> * _Nullable * _Nullable)dict error:(NSError **)error API_AVAILABLE(ios(7.0));
/// Writes a range as a document of the type the attributes name.
- (nullable NSData *)dataFromRange:(NSRange)range documentAttributes:(NSDictionary<NSAttributedStringDocumentAttributeKey, id> *)dict error:(NSError **)error API_AVAILABLE(ios(7.0));
/// Writes a range as a file wrapper holding the document's data.
- (nullable NSFileWrapper *)fileWrapperFromRange:(NSRange)range documentAttributes:(NSDictionary<NSAttributedStringDocumentAttributeKey, id> *)dict error:(NSError **)error API_AVAILABLE(ios(7.0));
/// Whether a range is better written as RTFD: when it holds attachments.
- (BOOL)prefersRTFDInRange:(NSRange)range API_AVAILABLE(ios(18.0));
/// The document reading of a file URL.
- (nullable instancetype)initWithFileURL:(NSURL *)url options:(NSDictionary *)options documentAttributes:(NSDictionary * _Nullable * _Nullable)dict error:(NSError **)error API_DEPRECATED_WITH_REPLACEMENT("initWithURL:options:documentAttributes:error:", ios(7.0, 9.0)) API_UNAVAILABLE(tvos, watchos, visionos);
/// The types an attributed string can be read from out of an item provider, in order of preference.
@property (class, nonatomic, readonly, copy) NSArray<NSString *> *readableTypeIdentifiersForItemProvider;
/// Makes an attributed string of item provider data of a type.
+ (nullable instancetype)objectWithItemProviderData:(NSData *)data typeIdentifier:(NSString *)typeIdentifier error:(NSError **)outError;
/// The types the string can be given to an item provider as, in order of preference.
@property (nonatomic, readonly, copy) NSArray<NSString *> *writableTypeIdentifiersForItemProvider;
/// Hands the string to an item provider as data of a type.
- (nullable NSProgress *)loadDataWithTypeIdentifier:(NSString *)typeIdentifier forItemProviderCompletionHandler:(void (^)(NSData * _Nullable data, NSError * _Nullable error))completionHandler;
@end

/// Reading a document into a mutable attributed string in place.
@interface NSMutableAttributedString (NSAttributedStringDocuments)
/// Replaces the text with a document at a URL.
- (BOOL)readFromURL:(NSURL *)url options:(NSDictionary<NSAttributedStringDocumentReadingOptionKey, id> *)opts documentAttributes:(NSDictionary<NSAttributedStringDocumentAttributeKey, id> * _Nullable * _Nullable)dict error:(NSError **)error API_AVAILABLE(ios(9.0));
/// Replaces the text with a document read from data.
- (BOOL)readFromData:(NSData *)data options:(NSDictionary<NSAttributedStringDocumentReadingOptionKey, id> *)opts documentAttributes:(NSDictionary<NSAttributedStringDocumentAttributeKey, id> * _Nullable * _Nullable)dict error:(NSError **)error API_AVAILABLE(ios(7.0));
/// The document reading of a file URL.
- (BOOL)readFromFileURL:(NSURL *)url options:(NSDictionary *)opts documentAttributes:(NSDictionary * _Nullable * _Nullable)dict error:(NSError **)error API_DEPRECATED_WITH_REPLACEMENT("readFromURL:options:documentAttributes:error:", ios(7.0, 9.0)) API_UNAVAILABLE(tvos, watchos, visionos);
@end

/// The look of highlighted text.
typedef NSString * NSTextHighlightStyle NS_TYPED_EXTENSIBLE_ENUM API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), watchos(11.0), visionos(2.0)) NS_SWIFT_NAME(NSAttributedString.TextHighlightStyle);
/// The colors highlighted text is drawn in.
typedef NSString * NSTextHighlightColorScheme NS_TYPED_EXTENSIBLE_ENUM API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), watchos(11.0), visionos(2.0)) NS_SWIFT_NAME(NSAttributedString.TextHighlightColorScheme);
/// The keys of a text layout section's description.
typedef NSString * NSTextLayoutSectionKey NS_TYPED_ENUM API_AVAILABLE(macos(10.7), ios(6.0), tvos(9.0), watchos(2.0), visionos(1.0)) NS_SWIFT_NAME(NSAttributedString.TextLayoutSectionKey);

NS_ASSUME_NONNULL_END
