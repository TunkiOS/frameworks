#import <Foundation/Foundation.h>
#import <AppKit/NSColor.h>

NS_ASSUME_NONNULL_BEGIN

/// The name of a color list.
typedef NSString * NSColorListName NS_SWIFT_BRIDGED_TYPEDEF NS_SWIFT_NAME(NSColorList.Name);

/// An ordered list of colors with names, such as the palettes a color panel offers.
@interface NSColorList : NSObject <NSSecureCoding>

/// The lists kept in files of the Colors directories (the user's, the local and the system's).
@property (class, readonly, copy) NSArray<NSColorList *> *availableColorLists;
/// The list of the name, or nil.
+ (nullable NSColorList *)colorListNamed:(NSColorListName)name NS_SWIFT_NAME(colorListNamed(_:));
/// Makes an empty list with the name and makes it available by that name.
- (instancetype)initWithName:(NSColorListName)name;
/// Makes the list of the name from the file at the path, or an empty list if the path is nil; nil if the file cannot be read as a color list.
- (nullable instancetype)initWithName:(NSColorListName)name fromFile:(nullable NSString *)path NS_DESIGNATED_INITIALIZER;
/// Reads a list from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;

/// The list's name, or nil for a list that has none.
@property (nullable, readonly, copy) NSColorListName name;
/// Sets the color of the key, replacing it in place or adding it at the end.
- (void)setColor:(NSColor *)color forKey:(NSColorName)key API_UNAVAILABLE(macCatalyst);
/// Inserts the color under the key at the index; a key already in the list moves.
- (void)insertColor:(NSColor *)color key:(NSColorName)key atIndex:(NSUInteger)loc NS_SWIFT_NAME(insertColor(_:key:at:)) API_UNAVAILABLE(macCatalyst);
/// Takes the key out of the list.
- (void)removeColorWithKey:(NSColorName)key;
/// The color of the key, or nil.
- (nullable NSColor *)colorWithKey:(NSColorName)key API_UNAVAILABLE(macCatalyst);
/// The keys in order.
@property (readonly, copy) NSArray<NSColorName> *allKeys;
/// Whether the list can be changed.
@property (readonly, getter=isEditable) BOOL editable;

/// Writes the list to a file; the error is set when it cannot be written.
- (BOOL)writeToURL:(nullable NSURL *)url error:(NSError **)errPtr;
/// Writes the list to a file at the path, or to the user's color directory if the path is nil.
- (BOOL)writeToFile:(nullable NSString *)path;
/// Takes the list out of the available lists and deletes its file.
- (void)removeFile;

@end

NS_ASSUME_NONNULL_END
