#pragma once
#import <Foundation/NSArray.h>
#import <Foundation/NSDictionary.h>

NS_ASSUME_NONNULL_BEGIN

@class NSBundle;
@class NSError;
@class NSManagedObjectModel;
@class NSEntityMapping;

/// Describes how to turn data of one managed object model into data of another, as a set of entity mappings.
API_AVAILABLE(macosx(10.5),ios(3.0))
@interface NSMappingModel: NSObject {
}

/// Finds a mapping model in the bundles (the main bundle when nil) that goes from the source model to the destination model, or nil.
+ (nullable NSMappingModel *)mappingModelFromBundles:(nullable NSArray<NSBundle *> *)bundles forSourceModel:(nullable NSManagedObjectModel *)sourceModel destinationModel:(nullable NSManagedObjectModel *)destinationModel;

/// Works out a mapping model from the differences between two models, or returns nil and sets the error when it cannot.
+ (nullable NSMappingModel *)inferredMappingModelForSourceModel:(NSManagedObjectModel *)sourceModel destinationModel:(NSManagedObjectModel *)destinationModel error:(NSError **)error API_AVAILABLE(macosx(10.6),ios(3.0));

/// Loads a compiled mapping model from a file.
- (nullable instancetype)initWithContentsOfURL:(nullable NSURL *)url;

/// The entity mappings, in the order they run.
@property (null_resettable, strong) NSArray<NSEntityMapping *> *entityMappings;

/// The entity mappings keyed by their names.
@property (readonly, copy) NSDictionary<NSString *, NSEntityMapping *> *entityMappingsByName;

@end

NS_ASSUME_NONNULL_END
