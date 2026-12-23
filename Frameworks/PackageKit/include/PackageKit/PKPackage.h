// Written for this project: Apple publishes no header for this class. The names and types are those the Objective-C runtime
// lists on macOS 27.0.
#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// A package for the installer: an archive with files, and what is to be known about them.
__attribute__((visibility("default")))
@interface PKPackage : NSObject <NSCopying>

/// Whether it is worth trying to read a package at a URL. It always is.
+ (BOOL)canInitWithURL:(NSURL *)url;
/// The package at a path, or nil if there is none.
+ (nullable PKPackage *)packageWithPath:(NSString *)path;
/// The package at a URL, or nil if there is none.
+ (nullable PKPackage *)packageWithURL:(NSURL *)url;

/// Where the package is.
@property (readonly) NSURL *fileURL;
/// What the package calls itself, such as `org.example.package`.
@property (readonly) NSString *packageIdentifier;
/// The version of what it installs.
@property (readonly) NSString *packageVersion;
/// The format of the package. A flat file is `PKPackageTypeLeopard`.
@property (readonly) NSString *packageType;

/// Calls a block for each bundle that the package installs. It isn't called here.
- (void)enumerateBundleComponentsUsingBlock:(void (^)(id component, BOOL *stop))block;

@end

NS_ASSUME_NONNULL_END
