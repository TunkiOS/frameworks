#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// The name of a nib file in a bundle, without its extension.
typedef NSString * NSNibName NS_SWIFT_BRIDGED_TYPEDEF NS_SWIFT_NAME(NSNib.Name);

/// A compiled Interface Builder file held in memory. Each instantiation makes
/// a fresh copy of the objects it describes, connects their outlets and
/// actions, and sends them -awakeFromNib. Nibs compiled by current and older
/// versions of Interface Builder are read alike.
NS_SWIFT_UI_ACTOR
@interface NSNib : NSObject <NSCoding>

/// Reads the nib of that name from the bundle's resources (the main bundle's if
/// nil), looking in the Base and English localizations too; nil if there is none.
- (nullable instancetype)initWithNibNamed:(NSNibName)nibName bundle:(nullable NSBundle *)bundle;
/// Holds the nib's bytes; resources it names are looked for in the bundle.
- (instancetype)initWithNibData:(NSData *)nibData bundle:(nullable NSBundle *)bundle;
/// Makes the nib's objects with the owner standing for File's Owner. The
/// top-level objects come back through the pointer; returns no if the nib
/// could not be read.
- (BOOL)instantiateWithOwner:(nullable id)owner topLevelObjects:(NSArray * _Nullable * _Nullable)topLevelObjects NS_SWIFT_NAME(instantiate(withOwner:topLevelObjects:));

/// Reads a nib held in an archive, as a table keeps the nibs of its cells.
- (nullable instancetype)initWithCoder:(NSCoder *)coder;
/// Writes the nib's bytes into an archive.
- (void)encodeWithCoder:(NSCoder *)coder;

@end

/// Loading nibs through a bundle.
@interface NSBundle (NSNibLoading)

/// Makes the objects of the bundle's nib of that name with the owner as
/// File's Owner; returns no if there is no such nib.
- (BOOL)loadNibNamed:(NSNibName)nibName owner:(nullable id)owner topLevelObjects:(NSArray * _Nullable * _Nullable)topLevelObjects NS_SWIFT_NAME(loadNibNamed(_:owner:topLevelObjects:)) NS_SWIFT_UI_ACTOR;

@end

// Mac Catalyst has this from UIKit's headers, as with the SDK: it is declared here for macOS only.
#if !TARGET_OS_IPHONE
/// What every object a nib makes is told once the nib's objects are connected.
@interface NSObject (NSNibAwaking)

/// Told after every object of the nib has been made and connected; does nothing here.
- (void)awakeFromNib NS_REQUIRES_SUPER NS_SWIFT_UI_ACTOR;
/// Told when Interface Builder draws the object; does nothing here.
- (void)prepareForInterfaceBuilder NS_SWIFT_UI_ACTOR;

@end
#endif

/// The older way to make a nib's objects.
@interface NSNib (NSDeprecated)
/// Makes the nib's objects with the owner as File's Owner, the top-level objects coming back through the pointer.
- (BOOL)instantiateNibWithOwner:(null_unspecified id)owner topLevelObjects:(NSArray * _Null_unspecified * _Null_unspecified)topLevelObjects;
@end

/// The oldest ways to load a nib: from a URL, which is no longer supported, and with a table of outside objects.
@interface NSNib (NSDeprecatedURLLoading)
/// Raises NSInternalInconsistencyException: make the nib from its data, or by name, instead.
- (null_unspecified id)initWithContentsOfURL:(null_unspecified NSURL *)nibFileURL API_DEPRECATED("", macos(10.0, 10.8)) API_UNAVAILABLE(macCatalyst);
/// Makes the nib's objects with the table's NSNibOwner as File's Owner, adding the top-level objects to its NSNibTopLevelObjects array when it has one.
- (BOOL)instantiateNibWithExternalNameTable:(null_unspecified NSDictionary *)externalNameTable API_DEPRECATED("", macos(10.0, 10.8)) API_UNAVAILABLE(macCatalyst);
@end

/// The older ways to load a nib through a bundle.
@interface NSBundle (NSNibLoadingDeprecated)
/// Makes the objects of the nib at the path, the owner and other outside objects coming from the table.
+ (BOOL)loadNibFile:(null_unspecified NSString *)fileName externalNameTable:(null_unspecified NSDictionary *)context withZone:(null_unspecified NSZone *)zone;
/// Makes the objects of the nib of that name, looked for in the owner's bundle and then the main one.
+ (BOOL)loadNibNamed:(null_unspecified NSString *)nibName owner:(null_unspecified id)owner;
/// Makes the objects of the bundle's nib of that name, or of the nib at that path.
- (BOOL)loadNibFile:(null_unspecified NSString *)fileName externalNameTable:(null_unspecified NSDictionary *)context withZone:(null_unspecified NSZone *)zone;
@end

NS_ASSUME_NONNULL_END
