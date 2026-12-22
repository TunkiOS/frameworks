#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@class UIColor, UIImage;

/// The name of a pasteboard.
typedef NSString *UIPasteboardName NS_TYPED_EXTENSIBLE_ENUM NS_SWIFT_NAME(UIPasteboard.Name);

/// A key of the options a pasteboard's items are written with.
typedef NSString *UIPasteboardOption NS_TYPED_ENUM NS_SWIFT_NAME(UIPasteboard.OptionsKey) API_AVAILABLE(ios(10.0), macCatalyst(13.1));

/// A place to put data for the user to paste: items, each with values of
/// one or more types. The pasteboards are kept in the process.
NS_SWIFT_SENDABLE
API_AVAILABLE(ios(3.0), macCatalyst(13.1))
@interface UIPasteboard : NSObject

/// The pasteboard copy and paste use.
@property (class, nonatomic, readonly) UIPasteboard *generalPasteboard NS_SWIFT_NAME(general) API_AVAILABLE(ios(3.0), macCatalyst(13.1));
/// The pasteboard of a name.
+ (nullable UIPasteboard *)pasteboardWithName:(UIPasteboardName)pasteboardName create:(BOOL)create NS_SWIFT_NAME(pasteboard(name:create:)) API_AVAILABLE(ios(3.0), macCatalyst(13.1));
/// A pasteboard under a new name.
+ (UIPasteboard *)pasteboardWithUniqueName NS_SWIFT_NAME(withUniqueName()) API_AVAILABLE(ios(3.0), macCatalyst(13.1));
/// The pasteboard's name.
@property (readonly, nonatomic) UIPasteboardName name API_AVAILABLE(ios(3.0), macCatalyst(13.1));
/// Forgets a pasteboard and what is on it.
+ (void)removePasteboardWithName:(UIPasteboardName)pasteboardName NS_SWIFT_NAME(remove(withName:)) API_AVAILABLE(ios(3.0), macCatalyst(13.1));
/// Whether the pasteboard outlives the app; always so.
@property (readonly, getter=isPersistent, nonatomic) BOOL persistent API_AVAILABLE(ios(3.0), macCatalyst(13.1));
/// A number that changes whenever the pasteboard is written.
@property (readonly, nonatomic) NSInteger changeCount API_AVAILABLE(ios(3.0), macCatalyst(13.1));

/// The types of all the items, in the order first seen.
@property (nonatomic, readonly) NSArray<NSString *> *pasteboardTypes NS_SWIFT_NAME(types) API_AVAILABLE(ios(3.0), macCatalyst(13.1));
/// Whether any item has one of the types.
- (BOOL)containsPasteboardTypes:(NSArray<NSString *> *)pasteboardTypes NS_SWIFT_NAME(contains(pasteboardTypes:)) API_AVAILABLE(ios(3.0), macCatalyst(13.1));
/// The data of a type in the first item that has it.
- (nullable NSData *)dataForPasteboardType:(NSString *)pasteboardType NS_SWIFT_NAME(data(forPasteboardType:)) API_AVAILABLE(ios(3.0), macCatalyst(13.1));
/// The value of a type in the first item that has it.
- (nullable id)valueForPasteboardType:(NSString *)pasteboardType NS_SWIFT_NAME(value(forPasteboardType:)) API_AVAILABLE(ios(3.0), macCatalyst(13.1));
/// Makes the board one item with a value of a type. A value that is not a
/// property list empties the board.
- (void)setValue:(id)value forPasteboardType:(NSString *)pasteboardType API_AVAILABLE(ios(3.0), macCatalyst(13.1));
/// Makes the board one item with data of a type.
- (void)setData:(NSData *)data forPasteboardType:(NSString *)pasteboardType API_AVAILABLE(ios(3.0), macCatalyst(13.1));

/// The number of items.
@property (readonly, nonatomic) NSInteger numberOfItems API_AVAILABLE(ios(3.0), macCatalyst(13.1));
/// The types of each item of a set, or of every item.
- (nullable NSArray<NSArray<NSString *> *> *)pasteboardTypesForItemSet:(nullable NSIndexSet *)itemSet NS_SWIFT_NAME(types(forItemSet:)) API_AVAILABLE(ios(3.0), macCatalyst(13.1));
/// Whether every item of a set, or every item, has one of the types.
- (BOOL)containsPasteboardTypes:(NSArray<NSString *> *)pasteboardTypes inItemSet:(nullable NSIndexSet *)itemSet NS_SWIFT_NAME(contains(pasteboardTypes:inItemSet:)) API_AVAILABLE(ios(3.0), macCatalyst(13.1));
/// The indexes of the items with any of the types.
- (nullable NSIndexSet *)itemSetWithPasteboardTypes:(NSArray<NSString *> *)pasteboardTypes NS_SWIFT_NAME(itemSet(withPasteboardTypes:)) API_AVAILABLE(ios(3.0), macCatalyst(13.1));
/// The values of a type in the items of a set, or in every item.
- (nullable NSArray *)valuesForPasteboardType:(NSString *)pasteboardType inItemSet:(nullable NSIndexSet *)itemSet NS_SWIFT_NAME(values(forPasteboardType:inItemSet:)) API_AVAILABLE(ios(3.0), macCatalyst(13.1));
/// The data of a type in the items of a set, or in every item.
- (nullable NSArray<NSData *> *)dataForPasteboardType:(NSString *)pasteboardType inItemSet:(nullable NSIndexSet *)itemSet NS_SWIFT_NAME(data(forPasteboardType:inItemSet:)) API_AVAILABLE(ios(3.0), macCatalyst(13.1));

/// The items, each a dictionary from type to value.
@property (nonatomic, copy) NSArray<NSDictionary<NSString *, id> *> *items API_AVAILABLE(ios(3.0), macCatalyst(13.1));
/// Adds items after the ones there.
- (void)addItems:(NSArray<NSDictionary<NSString *, id> *> *)items API_AVAILABLE(ios(3.0), macCatalyst(13.1));
/// Replaces the items; the options (local only, expiry) are accepted and
/// have no effect within one process.
- (void)setItems:(NSArray<NSDictionary<NSString *, id> *> *)items options:(NSDictionary<UIPasteboardOption, id> *)options API_AVAILABLE(ios(10.0), macCatalyst(13.1));

/// The first string, or the text of the first URL.
@property (nullable, nonatomic, copy) NSString *string API_AVAILABLE(ios(3.0), macCatalyst(13.1));
/// Every string, one item each.
@property (nullable, nonatomic, copy) NSArray<NSString *> *strings API_AVAILABLE(ios(3.0), macCatalyst(13.1));
/// The first URL.
@property (nullable, nonatomic, copy) NSURL *URL NS_SWIFT_NAME(url) API_AVAILABLE(ios(3.0), macCatalyst(13.1));
/// Every URL, one item each.
@property (nullable, nonatomic, copy) NSArray<NSURL *> *URLs NS_SWIFT_NAME(urls) API_AVAILABLE(ios(3.0), macCatalyst(13.1));
/// The first image.
@property (nullable, nonatomic, copy) UIImage *image API_AVAILABLE(ios(3.0), macCatalyst(13.1));
/// Every image, one item each.
@property (nullable, nonatomic, copy) NSArray<UIImage *> *images API_AVAILABLE(ios(3.0), macCatalyst(13.1));
/// The first color.
@property (nullable, nonatomic, copy) UIColor *color API_AVAILABLE(ios(3.0), macCatalyst(13.1));
/// Every color, one item each.
@property (nullable, nonatomic, copy) NSArray<UIColor *> *colors API_AVAILABLE(ios(3.0), macCatalyst(13.1));
/// Whether there are strings.
@property (nonatomic, readonly) BOOL hasStrings API_AVAILABLE(ios(10.0), macCatalyst(13.1));
/// Whether there are URLs.
@property (nonatomic, readonly) BOOL hasURLs API_AVAILABLE(ios(10.0), macCatalyst(13.1));
/// Whether there are images.
@property (nonatomic, readonly) BOOL hasImages API_AVAILABLE(ios(10.0), macCatalyst(13.1));
/// Whether there are colors.
@property (nonatomic, readonly) BOOL hasColors API_AVAILABLE(ios(10.0), macCatalyst(13.1));

@end

NS_ASSUME_NONNULL_END
