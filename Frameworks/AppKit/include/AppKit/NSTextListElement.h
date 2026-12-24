#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>
#import <AppKit/NSTextElement.h>

@class NSTextList;

NS_ASSUME_NONNULL_BEGIN

// Mac Catalyst has these from UIKit's headers, as with the SDK: they are declared here for macOS only.
#if !TARGET_OS_IPHONE

/// An item of a text list: its marker, its contents and the items nested
/// under it.
API_UNAVAILABLE(macCatalyst) @interface NSTextListElement : NSTextParagraph
/// Makes an item of the list under the parent, with the contents, the attributes of its marker and the items nested in it.
- (nonnull instancetype)initWithParentElement:(nullable NSTextListElement *)parent textList:(nonnull NSTextList *)textList contents:(nullable NSAttributedString *)contents markerAttributes:(nullable NSDictionary<NSAttributedStringKey,id> *)markerAttributes childElements:(nullable NSArray<NSTextListElement *> *)children NS_DESIGNATED_INITIALIZER NS_SWIFT_NAME(init(parent:textList:contents:markerAttributes:children:)) API_UNAVAILABLE(macCatalyst);
- (nonnull instancetype)initWithAttributedString:(nullable NSAttributedString *)attributedString NS_UNAVAILABLE;
/// The list the item belongs to.
@property(readonly, strong) NSTextList * _Nonnull textList API_UNAVAILABLE(macCatalyst);
/// The item's text without its marker.
@property(readonly, strong, nullable) NSAttributedString *contents API_UNAVAILABLE(macCatalyst);
/// The attributes the marker is drawn with.
@property(readonly, strong, nullable) NSDictionary<NSAttributedStringKey,id> *markerAttributes API_UNAVAILABLE(macCatalyst);
/// The marker between tabs, then the contents.
@property(readonly, strong) NSAttributedString * _Nonnull attributedString API_UNAVAILABLE(macCatalyst);
/// The items nested in this one.
@property(readonly, copy) NSArray<NSTextListElement *> * _Nonnull childElements API_UNAVAILABLE(macCatalyst);
@end

/// Factories, written in Objective-C so that they make an instance of the
/// class they are sent to.
@interface NSTextListElement (NSTextListElementFactories)
/// Makes a top-level item with the contents.
+ (nonnull instancetype)textListElementWithContents:(nonnull NSAttributedString *)contents markerAttributes:(nullable NSDictionary<NSAttributedStringKey,id> *)markerAttributes textList:(nonnull NSTextList *)textList childElements:(nullable NSArray<NSTextListElement *> *)children NS_SWIFT_NAME(init(contents:markerAttributes:textList:children:)) API_UNAVAILABLE(macCatalyst);
/// Makes an item with no contents that holds the nested items; nil when there are none.
+ (nullable instancetype)textListElementWithChildElements:(nonnull NSArray<NSTextListElement *> *)children textList:(nonnull NSTextList *)textList nestingLevel:(NSInteger)nestingLevel NS_SWIFT_NAME(init(children:textList:nestingLevel:)) API_UNAVAILABLE(macCatalyst);
@end

/// References the system declares as not retained (weak), read in Objective-C.
@interface NSTextListElement (UnretainedReferences)
/// The item this one is nested in, not retained.
@property(readonly, weak, nullable) NSTextListElement *parentElement NS_SWIFT_NAME(parent) API_UNAVAILABLE(macCatalyst);
@end

#endif

NS_ASSUME_NONNULL_END
