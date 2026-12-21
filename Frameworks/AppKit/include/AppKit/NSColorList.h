#import <Foundation/Foundation.h>
#import <AppKit/NSColor.h>
#import <AppKit/AppKitPlaceholderTypes.h>

NS_ASSUME_NONNULL_BEGIN

/// A named list of colors, each under a key, in order. A list made by a
/// program can be changed.
@interface NSColorList : NSObject

/// The lists the system offers; none here.
@property (class, readonly, copy) NSArray<NSColorList *> *availableColorLists;
/// The list made with the name, or nil.
+ (nullable NSColorList *)colorListNamed:(NSColorListName)name NS_SWIFT_NAME(colorListNamed(_:));
/// Makes an empty list with the name.
- (instancetype)initWithName:(NSColorListName)name;
/// Makes an empty list with the name; the file is not read.
- (nullable instancetype)initWithName:(NSColorListName)name fromFile:(nullable NSString *)path;
/// The name, or nil.
@property (readonly, copy, nullable) NSColorListName name;
/// Sets the color of the key; a new key goes at the end.
- (void)setColor:(NSColor *)color forKey:(NSColorName)key;
/// Inserts the key with the color at the index; a key the list has is moved there.
- (void)insertColor:(NSColor *)color key:(NSColorName)key atIndex:(NSUInteger)loc NS_SWIFT_NAME(insertColor(_:key:at:));
/// Removes the key and its color.
- (void)removeColorWithKey:(NSColorName)key;
/// The color of the key, or nil.
- (nullable NSColor *)colorWithKey:(NSColorName)key;
/// The keys in order.
@property (readonly, copy) NSArray<NSColorName> *allKeys;
/// Whether the list can be changed.
@property (readonly, getter=isEditable) BOOL editable;
/// Answers no with an error: color list files are not written here.
- (BOOL)writeToURL:(nullable NSURL *)url error:(NSError **)errPtr;
/// Answers no: color list files are not written here.
- (BOOL)writeToFile:(nullable NSString *)path;
/// Nothing: no file was written.
- (void)removeFile;

@end

NS_ASSUME_NONNULL_END
