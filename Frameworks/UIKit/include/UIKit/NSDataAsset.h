#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// The name of a data asset.
typedef NSString *NSDataAssetName NS_SWIFT_BRIDGED_TYPEDEF API_AVAILABLE(ios(9.0), macCatalyst(13.1));

/// Data stored in an asset catalog under a name. Compiled asset catalogs are
/// not read here, so only the data a program registers is found.
API_AVAILABLE(ios(9.0)) API_UNAVAILABLE(watchos)
@interface NSDataAsset : NSObject <NSCopying>
- (instancetype)init NS_UNAVAILABLE;
/// The asset of the name in the main bundle, or nil.
- (nullable instancetype)initWithName:(NSDataAssetName)name;
/// The asset of the name in a bundle, or nil.
- (nullable instancetype)initWithName:(NSDataAssetName)name bundle:(NSBundle *)bundle NS_DESIGNATED_INITIALIZER;
/// The asset's name.
@property (nonatomic, readonly, copy) NSDataAssetName name;
/// The asset's bytes.
@property (nonatomic, readonly, copy) NSData *data;
/// The uniform type of the bytes.
@property (nonatomic, readonly, copy) NSString *typeIdentifier;
/// Registers data under a name for a bundle, as an asset catalog would hold
/// it; nil data forgets the name.
+ (void)_compatRegisterData:(nullable NSData *)data typeIdentifier:(NSString *)typeIdentifier named:(NSDataAssetName)name bundle:(NSBundle *)bundle;
@end

NS_ASSUME_NONNULL_END
