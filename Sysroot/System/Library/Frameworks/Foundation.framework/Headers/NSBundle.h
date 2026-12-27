/* An app, a framework or a plug-in as a directory: its code, its Info.plist
 * and its resources, in the languages it has. See NSBundle in Apple's
 * Foundation documentation. */
#ifndef _SYSROOT_NS_BUNDLE_H
#define _SYSROOT_NS_BUNDLE_H

#include <Foundation/NSNotification.h>
#include <Foundation/NSObject.h>

@class NSArray<ObjectType>, NSDictionary<KeyType, ObjectType>, NSError, NSString, NSURL;

NS_ASSUME_NONNULL_BEGIN

/* The processors a bundle's program is built for. */
enum {
    NSBundleExecutableArchitectureI386 = 0x00000007,
    NSBundleExecutableArchitecturePPC = 0x00000012,
    NSBundleExecutableArchitectureX86_64 = 0x01000007,
    NSBundleExecutableArchitecturePPC64 = 0x01000012,
    NSBundleExecutableArchitectureARM64 API_AVAILABLE(macos(11.0), ios(14.0)) = 0x0100000c
};

FOUNDATION_EXPORT NS_SWIFT_SENDABLE NS_SWIFT_NAME(Bundle)
@interface NSBundle : NSObject

/* The program's, the one a class is in, and all that are loaded. */
@property (class, readonly, strong) NSBundle *mainBundle __attribute__((__swift_name__("main")));
+ (NSBundle *)bundleForClass:(Class)type;
+ (nullable NSBundle *)bundleWithIdentifier:(NSString *)identifier;
@property (class, readonly, copy) NSArray<NSBundle *> *allBundles;
@property (class, readonly, copy) NSArray<NSBundle *> *allFrameworks;

/* The one in a directory. */
- (nullable instancetype)initWithPath:(NSString *)path NS_DESIGNATED_INITIALIZER;
- (nullable instancetype)initWithURL:(NSURL *)url;
+ (nullable instancetype)bundleWithPath:(NSString *)path;
+ (nullable instancetype)bundleWithURL:(NSURL *)url;

/* Its code. */
- (BOOL)load;
- (BOOL)unload;
- (BOOL)loadAndReturnError:(NSError **)error;
@property (readonly, getter=isLoaded) BOOL loaded;
@property (nullable, readonly) Class principalClass;
- (nullable Class)classNamed:(NSString *)name;

/* Its parts. */
@property (readonly, copy) NSString *bundlePath;
@property (readonly, copy) NSURL *bundleURL;
@property (nullable, readonly, copy) NSString *executablePath;
@property (nullable, readonly, copy) NSURL *executableURL;
@property (nullable, readonly, copy) NSString *resourcePath;
@property (nullable, readonly, copy) NSURL *resourceURL;

/* Resources by name, type and directory. */
- (nullable NSString *)pathForResource:(nullable NSString *)name ofType:(nullable NSString *)extension;
- (nullable NSString *)pathForResource:(nullable NSString *)name
                                ofType:(nullable NSString *)extension
                           inDirectory:(nullable NSString *)directory;
- (nullable NSURL *)URLForResource:(nullable NSString *)name withExtension:(nullable NSString *)extension;
- (nullable NSURL *)URLForResource:(nullable NSString *)name
                     withExtension:(nullable NSString *)extension
                      subdirectory:(nullable NSString *)directory;

/* Info.plist. */
@property (nullable, readonly, copy) NSString *bundleIdentifier;
@property (nullable, readonly, copy) NSDictionary<NSString *, id> *infoDictionary;
@property (nullable, readonly, copy) NSDictionary<NSString *, id> *localizedInfoDictionary;
/* In the person's language if the bundle has it. */
- (nullable id)objectForInfoDictionaryKey:(NSString *)key;

/* Languages: those it has, and those of them that suit the person. */
@property (readonly, copy) NSArray<NSString *> *localizations;
@property (readonly, copy) NSArray<NSString *> *preferredLocalizations;
@property (nullable, readonly, copy) NSString *developmentLocalization;
+ (NSArray<NSString *> *)preferredLocalizationsFromArray:(NSArray<NSString *> *)localizations;
+ (NSArray<NSString *> *)preferredLocalizationsFromArray:(NSArray<NSString *> *)localizations
                                          forPreferences:(nullable NSArray<NSString *> *)preferences;

/* The string for a key in a table, Localizable unless named; the value, or
 * the key, if there is none. */
- (NSString *)localizedStringForKey:(NSString *)key
                              value:(nullable NSString *)value
                              table:(nullable NSString *)table NS_FORMAT_ARGUMENT(1);

/* Its parts, and resources in a directory of it. */
@property (nullable, readonly, copy) NSArray<NSNumber *> *executableArchitectures;
@property (nullable, readonly, copy) NSURL *privateFrameworksURL;
@property (nullable, readonly, copy) NSURL *sharedFrameworksURL;
@property (nullable, readonly, copy) NSURL *sharedSupportURL;
@property (nullable, readonly, copy) NSURL *builtInPlugInsURL;
@property (nullable, readonly, copy) NSString *privateFrameworksPath;
@property (nullable, readonly, copy) NSString *sharedFrameworksPath;
@property (nullable, readonly, copy) NSString *sharedSupportPath;
@property (nullable, readonly, copy) NSString *builtInPlugInsPath;
- (nullable NSURL *)URLForAuxiliaryExecutable:(NSString *)name;
- (nullable NSString *)pathForAuxiliaryExecutable:(NSString *)name;
- (nullable NSArray<NSURL *> *)URLsForResourcesWithExtension:(nullable NSString *)extension
                                                subdirectory:(nullable NSString *)directory;
- (NSArray<NSString *> *)pathsForResourcesOfType:(nullable NSString *)extension
                                     inDirectory:(nullable NSString *)directory;
@end

/* The same from the program's bundle or another. The comment is for the
 * tools that gather the strings. Each sends the message itself: an argument
 * with commas in it would not survive another macro. */
#define NSLocalizedString(key, comment) \
    [[NSBundle mainBundle] localizedStringForKey:(key) value:@"" table:nil]
#define NSLocalizedStringFromTable(key, name, comment) \
    [[NSBundle mainBundle] localizedStringForKey:(key) value:@"" table:(name)]
#define NSLocalizedStringFromTableInBundle(key, name, bundle, comment) \
    [(bundle) localizedStringForKey:(key) value:@"" table:(name)]
#define NSLocalizedStringWithDefaultValue(key, name, bundle, text, comment) \
    [(bundle) localizedStringForKey:(key) value:(text) table:(name)]

/* Posted when a bundle's code is loaded, with the names of its classes. */
FOUNDATION_EXPORT const NSNotificationName NSBundleDidLoadNotification __attribute__((__swift_name__("Bundle.didLoadNotification")));
FOUNDATION_EXPORT NSString *const NSLoadedClasses;

NS_ASSUME_NONNULL_END

#endif
