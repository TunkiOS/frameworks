#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>

NS_ASSUME_NONNULL_BEGIN

// Mac Catalyst has these from UIKit's headers, as with the SDK: they are declared here for macOS only.
#if !TARGET_OS_IPHONE

/// A piece of a document as a content manager hands it to layout: a
/// paragraph, a list item, or an element a program defines. Its range is in
/// the locations of its content manager.
API_UNAVAILABLE(macCatalyst) @interface NSTextElement : NSObject
/// Makes an element of the content manager, with no range.
- (nonnull instancetype)initWithTextContentManager:(nullable NSTextContentManager *)textContentManager NS_DESIGNATED_INITIALIZER API_UNAVAILABLE(macCatalyst);
/// The content manager the element belongs to, not retained.
@property(weak, nullable) NSTextContentManager *textContentManager API_UNAVAILABLE(macCatalyst);
/// Where the element is in the document; nil until the content manager places it.
@property(strong, nullable) NSTextRange *elementRange API_UNAVAILABLE(macCatalyst);
/// The elements nested in this one; none for a plain element.
@property(readonly, copy) NSArray<__kindof NSTextElement *> *childElements API_UNAVAILABLE(macCatalyst);
/// Whether the element is laid out and shown; yes.
@property(readonly) BOOL isRepresentedElement API_UNAVAILABLE(macCatalyst);
@end

/// A paragraph of a document: its characters, separator included.
API_UNAVAILABLE(macCatalyst) @interface NSTextParagraph : NSTextElement
/// Makes a paragraph of the attributed string, an empty one when nil.
- (nonnull instancetype)initWithAttributedString:(nullable NSAttributedString *)attributedString NS_DESIGNATED_INITIALIZER API_UNAVAILABLE(macCatalyst);
/// The characters, with the separator that ends them.
@property(readonly, strong) NSAttributedString * _Nonnull attributedString API_UNAVAILABLE(macCatalyst);
/// The part of the element's range before the separator; nil while the element has no range.
@property(readonly, strong, nullable) NSTextRange *paragraphContentRange API_UNAVAILABLE(macCatalyst);
/// The part of the element's range the separator takes; nil while the element has no range or the paragraph has no separator.
@property(readonly, strong, nullable) NSTextRange *paragraphSeparatorRange API_UNAVAILABLE(macCatalyst);
@end

/// References the system declares as not retained (weak), read in Objective-C.
@interface NSTextElement (UnretainedReferences)
/// The element this one is nested in, not retained.
@property(readonly, weak, nullable) __kindof NSTextElement *parentElement API_UNAVAILABLE(macCatalyst);
@end

#endif

NS_ASSUME_NONNULL_END
