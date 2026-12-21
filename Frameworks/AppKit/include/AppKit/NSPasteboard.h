#import <Foundation/Foundation.h>

@class NSPasteboard;
@class NSPasteboardItem;

NS_ASSUME_NONNULL_BEGIN

/// The name of a kind of data on a pasteboard, a uniform type identifier or an older name.
typedef NSString *NSPasteboardType __attribute__((swift_wrapper(struct))) __attribute__((swift_name("NSPasteboard.PasteboardType")));
/// The name of a pasteboard.
typedef NSString *NSPasteboardName __attribute__((swift_wrapper(struct))) __attribute__((swift_name("NSPasteboard.Name")));
/// The name of an option for reading objects from a pasteboard.
typedef NSString *NSPasteboardReadingOptionKey __attribute__((swift_wrapper(enum))) __attribute__((swift_name("NSPasteboard.ReadingOptionKey")));

/// The type of HTML text.
extern const NSPasteboardType NSPasteboardTypeHTML NS_SWIFT_NAME(html);
/// The type of PDF data.
extern const NSPasteboardType NSPasteboardTypePDF NS_SWIFT_NAME(pdf);
/// The type of PNG image data.
extern const NSPasteboardType NSPasteboardTypePNG NS_SWIFT_NAME(png);
/// The type of rich text.
extern const NSPasteboardType NSPasteboardTypeRTF NS_SWIFT_NAME(rtf);
/// The type of rich text with attachments.
extern const NSPasteboardType NSPasteboardTypeRTFD NS_SWIFT_NAME(rtfd);
/// The type of TIFF image data.
extern const NSPasteboardType NSPasteboardTypeTIFF NS_SWIFT_NAME(tiff);

/// How a program is allowed to read the general pasteboard.
typedef NS_ENUM(NSInteger, NSPasteboardAccessBehavior) {
    /// The system decides.
    NSPasteboardAccessBehaviorDefault = 0,
    /// The user is asked.
    NSPasteboardAccessBehaviorAsk = 1,
    /// Reading is always allowed.
    NSPasteboardAccessBehaviorAlwaysAllow = 2,
    /// Reading is never allowed.
    NSPasteboardAccessBehaviorAlwaysDeny = 3,
} NS_SWIFT_NAME(NSPasteboard.AccessBehavior);

/// Options for preparing a pasteboard for new contents.
typedef NS_OPTIONS(NSUInteger, NSPasteboardContentsOptions) {
    /// The contents stay on this computer.
    NSPasteboardContentsCurrentHostOnly = 1 << 0,
} NS_SWIFT_NAME(NSPasteboard.ContentsOptions);

/// Options for writing an object to a pasteboard.
typedef NS_OPTIONS(NSUInteger, NSPasteboardWritingOptions) {
    /// The data is supplied when it is asked for.
    NSPasteboardWritingPromised = 1 << 9,
} NS_SWIFT_NAME(NSPasteboard.WritingOptions);

/// How an object wants the data of a type read.
typedef NS_OPTIONS(NSUInteger, NSPasteboardReadingOptions) {
    /// The data as it is.
    NSPasteboardReadingAsData = 0,
    /// The data as a string.
    NSPasteboardReadingAsString = 1 << 0,
    /// The data as a property list.
    NSPasteboardReadingAsPropertyList = 1 << 1,
    /// The data as a keyed archive.
    NSPasteboardReadingAsKeyedArchive = 1 << 2,
} NS_SWIFT_NAME(NSPasteboard.ReadingOptions);

/// An object that can be put on a pasteboard.
@protocol NSPasteboardWriting <NSObject>
@required
/// The types the object can be written as, best first.
- (NSArray<NSPasteboardType> *)writableTypesForPasteboard:(NSPasteboard *)pasteboard;
@optional
/// How the data of a type is written.
- (NSPasteboardWritingOptions)writingOptionsForType:(NSPasteboardType)type pasteboard:(NSPasteboard *)pasteboard;
@required
/// The property list that stands for the object as the type.
- (nullable id)pasteboardPropertyListForType:(NSPasteboardType)type;
@end

/// An object that can be made from what is on a pasteboard.
@protocol NSPasteboardReading <NSObject>
@required
/// The types the class can be read from, best first.
+ (NSArray<NSPasteboardType> *)readableTypesForPasteboard:(NSPasteboard *)pasteboard;
@optional
/// How the data of a type is passed to the initializer.
+ (NSPasteboardReadingOptions)readingOptionsForType:(NSPasteboardType)type pasteboard:(NSPasteboard *)pasteboard;
/// Makes the object from a property list read as the type.
- (nullable id)initWithPasteboardPropertyList:(id)propertyList ofType:(NSPasteboardType)type;
@end

/// An object that supplies the data of an item when it is asked for.
@protocol NSPasteboardItemDataProvider <NSObject>
@required
/// Puts the data of the type in the item.
- (void)pasteboard:(nullable NSPasteboard *)pasteboard item:(NSPasteboardItem *)item provideDataForType:(NSPasteboardType)type;
@optional
/// Tells the provider nothing will be asked of it again.
- (void)pasteboardFinishedWithDataProvider:(NSPasteboard *)pasteboard;
@end

/// An object that supplies the data of declared types when it is asked for.
@protocol NSPasteboardTypeOwner <NSObject>
@required
/// Puts the data of the type on the pasteboard.
- (void)pasteboard:(NSPasteboard *)sender provideDataForType:(NSPasteboardType)type;
@optional
/// Tells the owner another has taken the pasteboard.
- (void)pasteboardChangedOwner:(NSPasteboard *)sender;
@end

/// One thing on a pasteboard, in one or more types.
@interface NSPasteboardItem : NSObject <NSPasteboardWriting, NSPasteboardReading>

/// The types of the item, in the order they were set.
@property (readonly, copy) NSArray<NSPasteboardType> *types;
/// The first of the types that the item has, or nil.
- (nullable NSPasteboardType)availableTypeFromArray:(NSArray<NSPasteboardType> *)types;
/// Has the provider supply the data of the types when asked.
- (BOOL)setDataProvider:(id<NSPasteboardItemDataProvider>)dataProvider forTypes:(NSArray<NSPasteboardType> *)types;
/// Sets the data of a type.
- (BOOL)setData:(NSData *)data forType:(NSPasteboardType)type;
/// Sets a string, as UTF-8, as the data of a type.
- (BOOL)setString:(NSString *)string forType:(NSPasteboardType)type;
/// Sets a property list, in binary form, as the data of a type.
- (BOOL)setPropertyList:(id)propertyList forType:(NSPasteboardType)type;
/// The data of a type, or nil.
- (nullable NSData *)dataForType:(NSPasteboardType)type;
/// The data of a type as a string, or nil.
- (nullable NSString *)stringForType:(NSPasteboardType)type;
/// The data of a type as a property list, or nil.
- (nullable id)propertyListForType:(NSPasteboardType)type;

@end

/// A place to put data for another part of a program, or another program, to take: the general pasteboard of copy and paste, and others by name. Each pasteboard counts its changes. Data stays in this process.
@interface NSPasteboard : NSObject

/// The pasteboard of copy and paste.
@property (class, readonly, strong) NSPasteboard *generalPasteboard NS_SWIFT_NAME(general);
/// The pasteboard of the name, made if there is none; the same object each time. (The system has Swift call this as an initializer, NSPasteboard(name:).)
+ (NSPasteboard *)pasteboardWithName:(NSPasteboardName)name NS_SWIFT_NAME(pasteboard(withName:));
/// A new pasteboard under a name no other has.
+ (NSPasteboard *)pasteboardWithUniqueName NS_SWIFT_NAME(withUniqueName());

/// The name of the pasteboard.
@property (readonly, copy) NSPasteboardName name;
/// How many times the contents have been replaced.
@property (readonly) NSInteger changeCount;
/// Forgets the pasteboard and its contents.
- (oneway void)releaseGlobally;

/// Clears the contents, as clearContents does, with options.
- (NSInteger)prepareForNewContentsWithOptions:(NSPasteboardContentsOptions)options NS_SWIFT_NAME(prepareForNewContents(with:));
/// Throws away the items and counts a change; the new count.
- (NSInteger)clearContents;
/// Adds an item for each object (a string, a URL, a pasteboard item or an object that writes itself); YES if all were written.
- (BOOL)writeObjects:(NSArray<id<NSPasteboardWriting>> *)objects;
/// Makes objects of the given classes from the items; nil if nothing could be made.
- (nullable NSArray *)readObjectsForClasses:(NSArray<Class> *)classArray options:(nullable NSDictionary<NSPasteboardReadingOptionKey, id> *)options;
/// The items, or nil if there is no contents.
@property (readonly, copy, nullable) NSArray<NSPasteboardItem *> *pasteboardItems;
/// The index of the item in the items, or NSNotFound.
- (NSUInteger)indexOfPasteboardItem:(NSPasteboardItem *)pasteboardItem NS_SWIFT_NAME(index(of:));
/// Whether an item has data of a type that conforms to one of the types.
- (BOOL)canReadItemWithDataConformingToTypes:(NSArray<NSString *> *)types NS_SWIFT_NAME(canReadItem(withDataConformingToTypes:));
/// Whether objects of the classes could be read.
- (BOOL)canReadObjectForClasses:(NSArray<Class> *)classArray options:(nullable NSDictionary<NSPasteboardReadingOptionKey, id> *)options;

/// Clears the contents and declares types, to be supplied by the owner when asked for; the new count.
- (NSInteger)declareTypes:(NSArray<NSPasteboardType> *)newTypes owner:(nullable id)newOwner;
/// Adds types to the first item; the count.
- (NSInteger)addTypes:(NSArray<NSPasteboardType> *)newTypes owner:(nullable id)newOwner;
/// The types of the items, each followed by its older names.
@property (readonly, copy, nullable) NSArray<NSPasteboardType> *types;
/// The first of the given types that the pasteboard has.
- (nullable NSPasteboardType)availableTypeFromArray:(NSArray<NSPasteboardType> *)types NS_SWIFT_NAME(availableType(from:));
/// Sets the data of a type in the first item, making one if there is none.
- (BOOL)setData:(nullable NSData *)data forType:(NSPasteboardType)dataType;
/// Sets a property list, in binary form.
- (BOOL)setPropertyList:(id)plist forType:(NSPasteboardType)dataType;
/// Sets a string, as UTF-8.
- (BOOL)setString:(NSString *)string forType:(NSPasteboardType)dataType;
/// The data of a type, asking the owner for promised data.
- (nullable NSData *)dataForType:(NSPasteboardType)dataType NS_SWIFT_NAME(data(forType:));
/// The data of a type as a property list.
- (nullable id)propertyListForType:(NSPasteboardType)dataType NS_SWIFT_NAME(propertyList(forType:));
/// The data of a type as a string.
- (nullable NSString *)stringForType:(NSPasteboardType)dataType NS_SWIFT_NAME(string(forType:));

@end

/// The older pasteboard type for the contents of files of a type, or nil for an empty type.
extern NSPasteboardType _Nullable NSCreateFileContentsPboardType(NSString *fileType);

NS_ASSUME_NONNULL_END
