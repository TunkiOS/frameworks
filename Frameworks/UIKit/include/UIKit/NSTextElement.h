#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>

NS_ASSUME_NONNULL_BEGIN

@class NSTextElement, NSTextParagraph;
@class NSTextContentManager, NSTextRange;

/// A piece of a document in TextKit 2, placed by its range.
API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface NSTextElement : NSObject
/// Makes an element belonging to the content manager.
- (instancetype)initWithTextContentManager:(nullable NSTextContentManager *)textContentManager NS_DESIGNATED_INITIALIZER;
/// The content manager the element belongs to, not retained.
@property (nullable, weak) NSTextContentManager *textContentManager;
/// Where the element lies in its document.
@property (nullable, strong) NSTextRange *elementRange;
/// The elements nested in this one.
@property (readonly, copy) NSArray<__kindof NSTextElement *> *childElements API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Whether the element stands for content of the document.
@property (readonly) BOOL isRepresentedElement API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@end

/// A paragraph of attributed text in TextKit 2.
API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface NSTextParagraph : NSTextElement
/// Makes a paragraph holding the text; nil gives an empty paragraph.
- (instancetype)initWithAttributedString:(nullable NSAttributedString *)attributedString NS_DESIGNATED_INITIALIZER;
/// The paragraph's text, its line break included.
@property (strong, readonly) NSAttributedString *attributedString;
/// The range of the paragraph without its line break.
@property (nullable, strong, readonly) NSTextRange *paragraphContentRange;
/// The range of the paragraph's line break, empty when it has none.
@property (nullable, strong, readonly) NSTextRange *paragraphSeparatorRange;
@end

@interface NSTextElement (UnretainedReferences)
/// The element this one is nested in, not retained.
@property (nullable, readonly, weak) __kindof NSTextElement *parentElement API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@end

NS_ASSUME_NONNULL_END
