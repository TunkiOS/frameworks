#import <UIKit/UIKit.h>

// Attributed strings read from and written to documents and item providers.
// Expectations were recorded from the system's UIKit on Mac Catalyst 27.0 and
// are pinned by Tests/TextInputTests.swift.

#pragma clang diagnostic ignored "-Wdeprecated-implementations"

NSAttributedStringDocumentType const NSPlainTextDocumentType = @"NSPlainText";
NSAttributedStringDocumentAttributeKey const NSDocumentTypeDocumentAttribute = @"DocumentType";
NSAttributedStringDocumentAttributeKey const NSCharacterEncodingDocumentAttribute = @"CharacterEncoding";
NSAttributedStringDocumentReadingOptionKey const NSDocumentTypeDocumentOption = @"DocumentType";
NSAttributedStringDocumentReadingOptionKey const NSCharacterEncodingDocumentOption = @"CharacterEncoding";
NSAttributedStringDocumentReadingOptionKey const NSDefaultAttributesDocumentOption = @"DefaultAttributes";

static NSString *const UIKitCompatArchivedStringType = @"com.apple.uikit.attributedstring";
static NSString *const UIKitCompatUTF8TextType = @"public.utf8-plain-text";
static NSString *const UIKitCompatTextType = @"public.plain-text";

/// The error of a document type that is not read or written here: the text system's inapplicable document type
/// errors of writing (66062) and of reading (65806).
static NSError *UIKitCompatInapplicableType(BOOL writing) {
    return [NSError errorWithDomain:NSCocoaErrorDomain code:writing ? 66062 : 65806 userInfo:nil];
}

/// The text of plain text data: in the encoding asked for, or else UTF-8, or else Mac OS Roman, which reads any bytes.
/// QUIRK: data that is not UTF-8 reads as Mac OS Roman and reports encoding 30; observed on Mac Catalyst 27.0,
/// pinned by TextInputTests.
static NSString *UIKitCompatDecodePlainText(NSData *data, NSNumber *asked, NSStringEncoding *used) {
    NSStringEncoding tries[3] = { asked != nil ? asked.unsignedIntegerValue : NSUTF8StringEncoding, NSUTF8StringEncoding, NSMacOSRomanStringEncoding };
    for (int index = 0; index < 3; index++) {
        NSString *text = [[NSString alloc] initWithData:data encoding:tries[index]];
        if (text != nil) { *used = tries[index]; return text; }
    }
    *used = NSMacOSRomanStringEncoding;
    return @"";
}

/// Reads a document's data into an attributed string, filling in its document attributes.
static NSAttributedString *UIKitCompatReadDocument(NSData *data, NSDictionary<NSAttributedStringDocumentReadingOptionKey, id> *options, NSDictionary<NSAttributedStringDocumentAttributeKey, id> **attributes, NSError **error) {
    NSString *type = options[NSDocumentTypeDocumentOption];
    if (type != nil && ![type isEqual:NSPlainTextDocumentType]) {
        if (error) *error = UIKitCompatInapplicableType(NO);
        return nil;
    }
    NSStringEncoding used = 0;
    NSString *text = UIKitCompatDecodePlainText(data, options[NSCharacterEncodingDocumentOption], &used);
    NSDictionary *defaults = options[NSDefaultAttributesDocumentOption];
    NSMutableDictionary *textAttributes = [NSMutableDictionary dictionaryWithDictionary:defaults ?: @{}];
    // Helvetica 12 is the documented font of text that names none.
    if (textAttributes[NSFontAttributeName] == nil) {
        UIFont *font = [UIFont fontWithName:@"Helvetica" size:12];
        if (font != nil) textAttributes[NSFontAttributeName] = font;
    }
    // QUIRK: plain text reports its type identifier under the key "UTI"; observed on Mac Catalyst 27.0, pinned by
    // TextInputTests.
    if (attributes) *attributes = @{ NSDocumentTypeDocumentAttribute: NSPlainTextDocumentType, NSCharacterEncodingDocumentAttribute: @(used), @"UTI": UIKitCompatTextType };
    return [[NSAttributedString alloc] initWithString:text attributes:textAttributes];
}

/// Reads the data at a URL, which must be a file.
static NSData *UIKitCompatReadURL(NSURL *url, NSError **error) {
    return [NSData dataWithContentsOfURL:url options:0 error:error];
}

@implementation NSAttributedString (NSAttributedStringDocuments)

- (instancetype)initWithURL:(NSURL *)url options:(NSDictionary<NSAttributedStringDocumentReadingOptionKey, id> *)options documentAttributes:(NSDictionary<NSAttributedStringDocumentAttributeKey, id> **)dict error:(NSError **)error {
    NSData *data = UIKitCompatReadURL(url, error);
    if (data == nil) return nil;
    return [self initWithData:data options:options documentAttributes:dict error:error];
}

- (instancetype)initWithFileURL:(NSURL *)url options:(NSDictionary *)options documentAttributes:(NSDictionary **)dict error:(NSError **)error {
    return [self initWithURL:url options:options documentAttributes:dict error:error];
}

- (instancetype)initWithData:(NSData *)data options:(NSDictionary<NSAttributedStringDocumentReadingOptionKey, id> *)options documentAttributes:(NSDictionary<NSAttributedStringDocumentAttributeKey, id> **)dict error:(NSError **)error {
    NSAttributedString *read = UIKitCompatReadDocument(data, options, dict, error);
    if (read == nil) return nil;
    return [self initWithAttributedString:read];
}

/// QUIRK: plain text is written in Mac OS Roman unless an encoding is given; observed on Mac Catalyst 27.0, pinned by
/// TextInputTests.
- (NSData *)dataFromRange:(NSRange)range documentAttributes:(NSDictionary *)dict error:(NSError **)error {
    if (![dict[NSDocumentTypeDocumentAttribute] isEqual:NSPlainTextDocumentType]) {
        if (error) *error = UIKitCompatInapplicableType(YES);
        return nil;
    }
    NSNumber *encoding = dict[NSCharacterEncodingDocumentAttribute];
    NSString *text = [self.string substringWithRange:range];
    return [text dataUsingEncoding:encoding != nil ? encoding.unsignedIntegerValue : NSMacOSRomanStringEncoding allowLossyConversion:YES];
}

- (NSFileWrapper *)fileWrapperFromRange:(NSRange)range documentAttributes:(NSDictionary *)dict error:(NSError **)error {
    NSData *data = [self dataFromRange:range documentAttributes:dict error:error];
    return data != nil ? [[NSFileWrapper alloc] initRegularFileWithContents:data] : nil;
}

- (BOOL)prefersRTFDInRange:(NSRange)range {
    return [self containsAttachmentsInRange:range];
}

+ (NSArray<NSString *> *)readableTypeIdentifiersForItemProvider {
    return @[ UIKitCompatArchivedStringType, UIKitCompatUTF8TextType, UIKitCompatTextType ];
}

+ (instancetype)objectWithItemProviderData:(NSData *)data typeIdentifier:(NSString *)typeIdentifier error:(NSError **)outError {
    if ([typeIdentifier isEqual:UIKitCompatArchivedStringType]) {
        NSAttributedString *archived = [NSKeyedUnarchiver unarchivedObjectOfClass:NSAttributedString.class fromData:data error:outError];
        return archived != nil ? [[self alloc] initWithAttributedString:archived] : nil;
    }
    if ([typeIdentifier isEqual:UIKitCompatUTF8TextType] || [typeIdentifier isEqual:UIKitCompatTextType]) {
        NSStringEncoding used = 0;
        return [[self alloc] initWithString:UIKitCompatDecodePlainText(data, @(NSUTF8StringEncoding), &used)];
    }
    // QUIRK: a type that cannot be read gives nil with no error; observed on Mac Catalyst 27.0, pinned by
    // TextInputTests.
    return nil;
}

- (NSArray<NSString *> *)writableTypeIdentifiersForItemProvider {
    return @[ UIKitCompatArchivedStringType, UIKitCompatUTF8TextType ];
}

- (NSProgress *)loadDataWithTypeIdentifier:(NSString *)typeIdentifier forItemProviderCompletionHandler:(void (^)(NSData *, NSError *))completionHandler {
    NSData *data = nil;
    NSError *error = nil;
    if ([typeIdentifier isEqual:UIKitCompatArchivedStringType]) {
        data = [NSKeyedArchiver archivedDataWithRootObject:self requiringSecureCoding:YES error:&error];
    } else if ([typeIdentifier isEqual:UIKitCompatUTF8TextType] || [typeIdentifier isEqual:UIKitCompatTextType]) {
        data = [self.string dataUsingEncoding:NSUTF8StringEncoding];
    }
    completionHandler(data, error);
    return nil;
}

@end

@implementation NSMutableAttributedString (NSAttributedStringDocuments)

- (BOOL)readFromURL:(NSURL *)url options:(NSDictionary<NSAttributedStringDocumentReadingOptionKey, id> *)opts documentAttributes:(NSDictionary<NSAttributedStringDocumentAttributeKey, id> **)dict error:(NSError **)error {
    NSData *data = UIKitCompatReadURL(url, error);
    return data != nil && [self readFromData:data options:opts documentAttributes:dict error:error];
}

- (BOOL)readFromFileURL:(NSURL *)url options:(NSDictionary *)opts documentAttributes:(NSDictionary **)dict error:(NSError **)error {
    return [self readFromURL:url options:opts documentAttributes:dict error:error];
}

- (BOOL)readFromData:(NSData *)data options:(NSDictionary<NSAttributedStringDocumentReadingOptionKey, id> *)opts documentAttributes:(NSDictionary<NSAttributedStringDocumentAttributeKey, id> **)dict error:(NSError **)error {
    NSAttributedString *read = UIKitCompatReadDocument(data, opts, dict, error);
    if (read == nil) return NO;
    [self setAttributedString:read];
    return YES;
}

@end
