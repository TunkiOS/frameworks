#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@class UIAccessibilityCustomRotor, UIAccessibilityCustomRotorItemResult, UIAccessibilityCustomRotorSearchPredicate, UITextRange;

/// The way a rotor search goes from the current item.
typedef NS_ENUM(NSInteger, UIAccessibilityCustomRotorDirection) {
    /// To the item before.
    UIAccessibilityCustomRotorDirectionPrevious API_AVAILABLE(ios(10.0)),
    /// To the item after.
    UIAccessibilityCustomRotorDirectionNext API_AVAILABLE(ios(10.0)),
} API_UNAVAILABLE(watchos) NS_SWIFT_NAME(UIAccessibilityCustomRotor.Direction);

/// The kinds of item the system's own rotors find, which a custom rotor can
/// stand in for.
typedef NS_ENUM(NSInteger, UIAccessibilityCustomSystemRotorType) {
    /// No system kind: a rotor with a name of its own.
    UIAccessibilityCustomSystemRotorTypeNone = 0,
    /// Links.
    UIAccessibilityCustomSystemRotorTypeLink,
    /// Links already visited.
    UIAccessibilityCustomSystemRotorTypeVisitedLink,
    /// Headings of any level.
    UIAccessibilityCustomSystemRotorTypeHeading,
    /// First-level headings.
    UIAccessibilityCustomSystemRotorTypeHeadingLevel1,
    /// Second-level headings.
    UIAccessibilityCustomSystemRotorTypeHeadingLevel2,
    /// Third-level headings.
    UIAccessibilityCustomSystemRotorTypeHeadingLevel3,
    /// Fourth-level headings.
    UIAccessibilityCustomSystemRotorTypeHeadingLevel4,
    /// Fifth-level headings.
    UIAccessibilityCustomSystemRotorTypeHeadingLevel5,
    /// Sixth-level headings.
    UIAccessibilityCustomSystemRotorTypeHeadingLevel6,
    /// Bold text.
    UIAccessibilityCustomSystemRotorTypeBoldText,
    /// Italic text.
    UIAccessibilityCustomSystemRotorTypeItalicText,
    /// Underlined text.
    UIAccessibilityCustomSystemRotorTypeUnderlineText,
    /// Misspelled words.
    UIAccessibilityCustomSystemRotorTypeMisspelledWord,
    /// Images.
    UIAccessibilityCustomSystemRotorTypeImage,
    /// Text fields.
    UIAccessibilityCustomSystemRotorTypeTextField,
    /// Tables.
    UIAccessibilityCustomSystemRotorTypeTable,
    /// Lists.
    UIAccessibilityCustomSystemRotorTypeList,
    /// Landmarks.
    UIAccessibilityCustomSystemRotorTypeLandmark,
} API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos) NS_SWIFT_NAME(UIAccessibilityCustomRotor.SystemRotorType);

/// The block a rotor runs to find the next or previous item; nil when
/// there is none.
typedef UIAccessibilityCustomRotorItemResult *_Nullable (^UIAccessibilityCustomRotorSearch)(UIAccessibilityCustomRotorSearchPredicate *predicate) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR NS_SWIFT_NAME(UIAccessibilityCustomRotor.Search);

/// What a rotor search starts from, and which way it goes.
API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UIAccessibilityCustomRotorSearchPredicate : NSObject
/// The way the search goes: previous at first.
@property (nonatomic) UIAccessibilityCustomRotorDirection searchDirection;
@end

/// The item a search starts from. It is declared apart from the class so that
/// its implementation can answer nil, as a new predicate's does.
API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(watchos)
@interface UIAccessibilityCustomRotorSearchPredicate (UIAccessibilityCustomRotorSearchPredicateItem)
/// The item the search starts from; nil before the first search.
@property (nonatomic, retain) UIAccessibilityCustomRotorItemResult *currentItem;
@end

/// A list of like items, such as headings or links, that a user of an
/// assistive technology can move through one by one.
API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UIAccessibilityCustomRotor : NSObject

/// Makes a rotor with a name that finds its items with a block.
- (instancetype)initWithName:(NSString *)name itemSearchBlock:(UIAccessibilityCustomRotorSearch)itemSearchBlock;
/// Makes a rotor with an attributed name that finds its items with a block.
- (instancetype)initWithAttributedName:(NSAttributedString *)attributedName itemSearchBlock:(UIAccessibilityCustomRotorSearch)itemSearchBlock API_AVAILABLE(ios(11.0), tvos(11.0)) API_UNAVAILABLE(watchos);
/// Makes a rotor of a system kind, which has an empty name.
- (instancetype)initWithSystemType:(UIAccessibilityCustomSystemRotorType)type itemSearchBlock:(UIAccessibilityCustomRotorSearch)itemSearchBlock API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos);

/// The rotor's name; setting it gives the attributed name the same text.
@property (nonatomic, copy) NSString *name;
/// The rotor's name with attributes; setting it sets the plain name.
@property (nonatomic, copy) NSAttributedString *attributedName API_AVAILABLE(ios(11.0), tvos(11.0)) API_UNAVAILABLE(watchos);
/// The block that finds items.
@property (nonatomic, copy) UIAccessibilityCustomRotorSearch itemSearchBlock;
/// The rotor's system kind, or none.
@property (nonatomic, readonly) UIAccessibilityCustomSystemRotorType systemRotorType API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos);

@end

/// An item a rotor search found: an element, and a range of text in it.
API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UIAccessibilityCustomRotorItemResult : NSObject
/// Makes a result for an element and an optional range of its text.
- (instancetype)initWithTargetElement:(id<NSObject>)targetElement targetRange:(nullable UITextRange *)targetRange;
/// The element found; not retained.
@property (nonatomic, weak) id<NSObject> targetElement;
/// The range of the element's text that was found, if any.
@property (nullable, nonatomic, retain) UITextRange *targetRange;
@end

/// A block that gives an element's custom rotors when they are asked for.
typedef NSArray<UIAccessibilityCustomRotor *> * _Nullable (^AXCustomRotorsReturnBlock)(void) API_AVAILABLE(ios(17.0));

NS_ASSUME_NONNULL_END
