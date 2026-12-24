#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>

NS_ASSUME_NONNULL_BEGIN

// Mac Catalyst has these from UIKit's headers, as with the SDK: they are declared here for macOS only.
#if !TARGET_OS_IPHONE

/// A data set kept in a bundle's asset catalog.
@interface NSDataAsset : NSObject <NSCopying>
- (instancetype)init NS_UNAVAILABLE;
/// The data set of the name in the main bundle's catalog, or nil.
- (nullable instancetype)initWithName:(NSDataAssetName)name;
/// The data set of the name in the bundle's catalog, or nil.
- (nullable instancetype)initWithName:(NSDataAssetName)name bundle:(NSBundle *)bundle NS_DESIGNATED_INITIALIZER;
/// The name the data set was found by.
@property (readonly, copy) NSDataAssetName name;
/// The data set's bytes.
@property (readonly, copy) NSData *data;
/// The type of the bytes; public.data when the catalog gives none.
@property (readonly, copy) NSString *typeIdentifier;
@end

#endif

NS_ASSUME_NONNULL_END
