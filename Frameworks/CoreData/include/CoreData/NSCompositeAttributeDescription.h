#pragma once
#import <CoreData/NSAttributeDescription.h>

NS_ASSUME_NONNULL_BEGIN

/// An attribute made of several named sub-attributes, stored together as one value.
API_AVAILABLE(macosx(14.0), ios(17.0), tvos(17.0), watchos(10.0))
@interface NSCompositeAttributeDescription : NSAttributeDescription {
}

/// The sub-attributes that make up the composite value.
@property (copy) NSArray<__kindof NSAttributeDescription *> *elements;

@end

NS_ASSUME_NONNULL_END
