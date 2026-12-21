#pragma once
#import <CoreData/NSManagedObjectModel.h>
#import <Foundation/NSBundle.h>
#import <Foundation/NSData.h>
#import <Foundation/NSString.h>
#import <Foundation/NSURL.h>

NS_ASSUME_NONNULL_BEGIN

/// Names one model version for a staged migration, by a model, a file or a bundle, and its checksum.
API_AVAILABLE(macosx(14.0),ios(17.0),tvos(17.0),watchos(10.0))
@interface NSManagedObjectModelReference : NSObject

/// The model the reference resolves to.
@property (readonly, strong) NSManagedObjectModel *resolvedModel;
/// The checksum the referenced model must have.
@property (readonly, strong) NSString *versionChecksum;

/// Not available; a reference needs a model source and a checksum.
- (instancetype)init NS_UNAVAILABLE;
/// Refers to a model already in memory.
- (instancetype)initWithModel:(NSManagedObjectModel *)model
              versionChecksum:(NSString *)versionChecksum;
/// Refers to a compiled model file.
- (instancetype)initWithFileURL:(NSURL *)fileURL
                versionChecksum:(NSString *)versionChecksum;
/// Refers to the model in a bundle whose entity version hashes match.
- (instancetype)initWithEntityVersionHashes:(NSDictionary *)versionHash
                                   inBundle:(nullable NSBundle *)bundle
                            versionChecksum:(NSString *)versionChecksum;
/// Refers to the model with the given name in a bundle (the main bundle when nil).
- (instancetype)initWithName:(NSString *)modelName
                    inBundle:(nullable NSBundle *)bundle
             versionChecksum:(NSString *)versionChecksum;

@end

NS_ASSUME_NONNULL_END
