#pragma once
#import <Foundation/NSArray.h>
#import <Foundation/NSDictionary.h>

NS_ASSUME_NONNULL_BEGIN

@class NSExpression;

/// Describes how one property of a destination object gets its value during a migration.
API_AVAILABLE(macosx(10.5),ios(3.0))
@interface NSPropertyMapping : NSObject {
}

/// The name of the destination property.
@property (nullable, copy) NSString *name;

/// The expression that computes the destination property's value.
@property (nullable, strong) NSExpression *valueExpression;

/// Extra values kept with the mapping.
@property (nullable, strong) NSDictionary *userInfo;

@end

NS_ASSUME_NONNULL_END
