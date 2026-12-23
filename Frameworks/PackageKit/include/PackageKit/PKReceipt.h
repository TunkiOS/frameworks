// Written for this project: Apple publishes no header for this class. The names and types are those the Objective-C runtime
// lists on macOS 27.0.
#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// What the installer remembers of a package that it installed. There is no installer here, so that there are none.
__attribute__((visibility("default")))
@interface PKReceipt : NSObject

/// The receipt of a package on a volume, or nil if it isn't installed there.
+ (nullable instancetype)receiptWithIdentifier:(NSString *)identifier volume:(NSString *)volume;
/// The receipts of a volume.
+ (NSArray<PKReceipt *> *)receiptsOnVolumeAtPath:(NSString *)path;
/// The receipts of the packages with an identifier on a volume.
+ (NSArray<PKReceipt *> *)receiptsOnVolumeAtPath:(NSString *)path matchingPackageIdentifier:(NSString *)identifier;

/// The identifier of the package.
@property (readonly, nullable) NSString *packageIdentifier;
/// The version of the package.
@property (readonly, nullable) NSString *packageVersion;
/// When it was installed.
@property (readonly, nullable) NSDate *installDate;

@end

NS_ASSUME_NONNULL_END
