#import <Foundation/Foundation.h>
#import <QuartzCore/CALayer.h>

NS_ASSUME_NONNULL_BEGIN

/// The kinds of package that can be loaded.
typedef NSString *CAPackageType NS_TYPED_ENUM;
/// A Core Animation archive.
extern const CAPackageType kCAPackageTypeArchive;
/// A CAML file.
extern const CAPackageType kCAPackageTypeCAMLFile;
/// A bundle of CAML files.
extern const CAPackageType kCAPackageTypeCAMLBundle;

/// Layers and animations loaded from a Core Animation archive. The formats
/// are not read here: a package loads with an empty root layer, so a program
/// that holds one goes on, showing nothing for it.
@interface CAPackage : NSObject

- (instancetype)init NS_UNAVAILABLE;
/// Loads the package at a URL.
+ (nullable CAPackage *)packageWithContentsOfURL:(NSURL *)url type:(CAPackageType)type options:(nullable NSDictionary *)options error:(NSError **)error NS_SWIFT_NAME(package(contentsOf:type:options:));
/// Loads a package from data.
+ (nullable CAPackage *)packageWithData:(NSData *)data type:(CAPackageType)type options:(nullable NSDictionary *)options error:(NSError **)error NS_SWIFT_NAME(package(data:type:options:));

/// The root layer, which has no sublayers.
@property (nullable, readonly) CALayer *rootLayer;
/// Whether the geometry is flipped; no.
@property (readonly, getter=isGeometryFlipped) BOOL geometryFlipped;
/// An object the package published by name; none is.
- (nullable id)publishedObjectWithName:(NSString *)name;

@end

NS_ASSUME_NONNULL_END
