#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@class UIColor, UIImage;

/// The name of a pasteboard.
typedef NSString *UIPasteboardName NS_TYPED_EXTENSIBLE_ENUM NS_SWIFT_NAME(UIPasteboard.Name);

/// A key of the options a pasteboard's items are written with.
typedef NSString *UIPasteboardOption NS_TYPED_ENUM NS_SWIFT_NAME(UIPasteboard.OptionsKey) API_AVAILABLE(ios(10.0), macCatalyst(13.1));

/// A kind of content a pasteboard can be asked about without its contents
/// being read.
typedef NSString *UIPasteboardDetectionPattern NS_TYPED_ENUM NS_SWIFT_NAME(UIPasteboard.DetectionPattern) API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(tvos, watchos);
/// Text that is likely a web address.
extern UIPasteboardDetectionPattern const UIPasteboardDetectionPatternProbableWebURL API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(tvos, watchos);
/// Text that is likely words to search for.
extern UIPasteboardDetectionPattern const UIPasteboardDetectionPatternProbableWebSearch API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(tvos, watchos);
/// Text that is a number.
extern UIPasteboardDetectionPattern const UIPasteboardDetectionPatternNumber API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(tvos, watchos);
/// A link inside the text.
extern UIPasteboardDetectionPattern const UIPasteboardDetectionPatternLink NS_REFINED_FOR_SWIFT API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(tvos, watchos);
/// A phone number inside the text.
extern UIPasteboardDetectionPattern const UIPasteboardDetectionPatternPhoneNumber NS_REFINED_FOR_SWIFT API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(tvos, watchos);
/// A mail address inside the text.
extern UIPasteboardDetectionPattern const UIPasteboardDetectionPatternEmailAddress NS_REFINED_FOR_SWIFT API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(tvos, watchos);
/// A postal address inside the text.
extern UIPasteboardDetectionPattern const UIPasteboardDetectionPatternPostalAddress NS_REFINED_FOR_SWIFT API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(tvos, watchos);
/// A date or event inside the text.
extern UIPasteboardDetectionPattern const UIPasteboardDetectionPatternCalendarEvent NS_REFINED_FOR_SWIFT API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(tvos, watchos);
/// A shipment tracking number inside the text.
extern UIPasteboardDetectionPattern const UIPasteboardDetectionPatternShipmentTrackingNumber NS_REFINED_FOR_SWIFT API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(tvos, watchos);
/// A flight number inside the text.
extern UIPasteboardDetectionPattern const UIPasteboardDetectionPatternFlightNumber NS_REFINED_FOR_SWIFT API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(tvos, watchos);
/// An amount of money inside the text.
extern UIPasteboardDetectionPattern const UIPasteboardDetectionPatternMoneyAmount NS_REFINED_FOR_SWIFT API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(tvos, watchos);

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

@interface UIPasteboard (ItemProviders)

/// Does nothing: whether a pasteboard persists is not the caller's to choose.
- (void)setPersistent:(BOOL)persistent API_DEPRECATED("Do not set persistence on pasteboards. This property is set automatically.", ios(3.0, 10.0)) API_UNAVAILABLE(visionos);

/// One item provider per item, offering each of the item's types; setting
/// it replaces the items with what the providers give.
@property (nonatomic, copy) NSArray<__kindof NSItemProvider *> *itemProviders API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos, tvos);
/// Replaces the items with what the providers give, until the date if
/// there is one.
- (void)setItemProviders:(NSArray<NSItemProvider *> *)itemProviders localOnly:(BOOL)localOnly expirationDate:(NSDate * _Nullable)expirationDate API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos, tvos);
/// The same, for content that should not be shown in a clipboard history.
- (void)setItemProviders:(NSArray<NSItemProvider *> *)itemProviders localOnly:(BOOL)localOnly expirationDate:(NSDate * _Nullable)expirationDate concealed:(BOOL)concealed API_AVAILABLE(ios(27.3)) API_UNAVAILABLE(watchos, tvos);
/// Replaces the items with the objects, one item each.
- (void)setObjects:(NSArray<id<NSItemProviderWriting>> *)objects API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos, tvos);
/// Replaces the items with the objects, until the date if there is one.
- (void)setObjects:(NSArray<id<NSItemProviderWriting>> *)objects localOnly:(BOOL)localOnly expirationDate:(NSDate * _Nullable)expirationDate API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos, tvos);
/// The same, for content that should not be shown in a clipboard history.
- (void)setObjects:(NSArray<id<NSItemProviderWriting>> *)objects localOnly:(BOOL)localOnly expirationDate:(NSDate * _Nullable)expirationDate concealed:(BOOL)concealed API_AVAILABLE(ios(27.3)) API_UNAVAILABLE(watchos, tvos);

/// Which of the patterns the first item's text matches, given later on the
/// main queue.
- (void)detectPatternsForPatterns:(NSSet<UIPasteboardDetectionPattern> *)patterns
                completionHandler:(void (^)(NSSet<UIPasteboardDetectionPattern> * _Nullable, NSError * _Nullable))completionHandler NS_REFINED_FOR_SWIFT API_AVAILABLE(ios(14.0));
/// Which of the patterns each chosen item's text matches.
- (void)detectPatternsForPatterns:(NSSet<UIPasteboardDetectionPattern> *)patterns
                        inItemSet:(NSIndexSet * _Nullable)itemSet
                completionHandler:(void (^)(NSArray<NSSet<UIPasteboardDetectionPattern> *> * _Nullable, NSError * _Nullable))completionHandler NS_REFINED_FOR_SWIFT API_AVAILABLE(ios(14.0));
/// The values the first item's text gives for the patterns it matches.
- (void)detectValuesForPatterns:(NSSet<UIPasteboardDetectionPattern> *)patterns
              completionHandler:(void (^)(NSDictionary<UIPasteboardDetectionPattern, id> * _Nullable, NSError * _Nullable))completionHandler NS_REFINED_FOR_SWIFT API_AVAILABLE(ios(14.0));
/// The values each chosen item's text gives for the patterns it matches.
- (void)detectValuesForPatterns:(NSSet<UIPasteboardDetectionPattern> *)patterns
                      inItemSet:(NSIndexSet * _Nullable)itemSet
              completionHandler:(void (^)(NSArray<NSDictionary<UIPasteboardDetectionPattern, id> *> * _Nullable, NSError * _Nullable))completionHandler NS_REFINED_FOR_SWIFT API_AVAILABLE(ios(14.0));

@end

NS_ASSUME_NONNULL_END
