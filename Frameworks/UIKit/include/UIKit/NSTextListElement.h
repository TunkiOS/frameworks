#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <UIKit/NSTextElement.h>

NS_ASSUME_NONNULL_BEGIN

@class NSTextListElement;
@class NSTextList, NSTextParagraph;

/// An item of a text list in TextKit 2, with its marker, contents and nested items.
API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface NSTextListElement : NSTextParagraph
/// Makes an item of the list with its contents, marker attributes and nested items.
- (instancetype)initWithParentElement:(nullable NSTextListElement *)parent textList:(NSTextList *)textList contents:(nullable NSAttributedString *)contents markerAttributes:(nullable NSDictionary<NSAttributedStringKey, id> *)markerAttributes childElements:(nullable NSArray<NSTextListElement *> *)children NS_DESIGNATED_INITIALIZER NS_SWIFT_NAME(init(parent:textList:contents:markerAttributes:children:));
/// The list the item belongs to.
@property (readonly, strong) NSTextList *textList;
/// The item's own text, without the marker.
@property (nullable, readonly, strong) NSAttributedString *contents;
/// Attributes for the marker only.
@property (nullable, readonly, strong) NSDictionary<NSAttributedStringKey, id> *markerAttributes;
/// The text shown for the item: the marker between tabs, the contents and a line break.
@property (strong, readonly) NSAttributedString *attributedString;
/// The items nested in this one.
@property (readonly, copy) NSArray<NSTextListElement *> *childElements;
@end

@interface NSTextListElement (UnretainedReferences)
/// The item this one is nested in, not retained.
@property (nullable, readonly, weak) NSTextListElement *parentElement API_AVAILABLE(ios(16.0), macCatalyst(16.0));
@end

@interface NSTextListElement (NSTextListElementFactories)
/// Makes a top-level item with the contents.
+ (instancetype)textListElementWithContents:(NSAttributedString *)contents markerAttributes:(nullable NSDictionary<NSAttributedStringKey, id> *)markerAttributes textList:(NSTextList *)textList childElements:(nullable NSArray<NSTextListElement *> *)children NS_SWIFT_NAME(init(contents:markerAttributes:textList:children:)) API_AVAILABLE(ios(16.0), macCatalyst(16.0));
/// Makes an item with no contents that holds the nested items; nil when there are none.
+ (nullable instancetype)textListElementWithChildElements:(NSArray<NSTextListElement *> *)children textList:(NSTextList *)textList nestingLevel:(NSInteger)nestingLevel NS_SWIFT_NAME(init(children:textList:nestingLevel:)) API_AVAILABLE(ios(16.0), macCatalyst(16.0));
@end

NS_ASSUME_NONNULL_END
