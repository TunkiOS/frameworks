#pragma once
#import <Foundation/NSArray.h>
#import <Foundation/NSDictionary.h>
#import <Foundation/NSDate.h>

@class NSURL;

NS_ASSUME_NONNULL_BEGIN

/// Everything needed to open a store: its type, location, configuration and options.
API_AVAILABLE(macosx(10.12),ios(10.0),tvos(10.0),watchos(3.0))
@interface NSPersistentStoreDescription : NSObject <NSCopying> {
}

/// Makes a description of a store at a location.
+ (instancetype)persistentStoreDescriptionWithURL:(NSURL *)URL;

/// The store type's name; SQLite by default.
@property (copy) NSString *type;
/// The name of the model configuration the store holds.
@property (copy, nullable) NSString *configuration;
/// Where the store lives.
@property (copy, nullable) NSURL *URL;
/// The options the store is opened with.
@property (nonatomic, copy, readonly) NSDictionary<NSString *, NSObject *> *options;

/// Sets an option, or removes it when the value is nil.
- (void)setOption:(nullable NSObject *)option forKey:(NSString *)key;

/// Whether the store is opened for reading only.
@property (getter = isReadOnly) BOOL readOnly;
/// How long, in seconds, to wait for the store's lock.
@property NSTimeInterval timeout;
/// The SQLite pragmas set when the store opens.
@property (nonatomic, copy, readonly) NSDictionary<NSString *, NSObject *> *sqlitePragmas;

/// Sets an SQLite pragma, or removes it when the value is nil.
- (void)setValue:(nullable NSObject *)value forPragmaNamed:(NSString *)name;

/// Whether the store is added in the background.
@property BOOL shouldAddStoreAsynchronously;
/// Whether an older store is migrated when it is added.
@property BOOL shouldMigrateStoreAutomatically;
/// Whether a mapping model is derived when none is found for a migration.
@property BOOL shouldInferMappingModelAutomatically;

/// Creates a description of a store at a location.
- (instancetype)initWithURL:(NSURL *)url NS_DESIGNATED_INITIALIZER;

@end

@class NSPersistentCloudKitContainerOptions;
/// The CloudKit settings of a store description.
@interface NSPersistentStoreDescription (NSPersistentCloudKitContainerAdditions)

/// How the store is mirrored to CloudKit, or nil when it is not.
@property(strong, nullable) NSPersistentCloudKitContainerOptions *cloudKitContainerOptions API_AVAILABLE(macosx(10.15),ios(13.0),tvos(13.0),watchos(6.0));
@end

NS_ASSUME_NONNULL_END
