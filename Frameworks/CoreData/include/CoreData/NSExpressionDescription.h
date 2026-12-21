#pragma once
#import <Foundation/NSObject.h>
#import <CoreData/NSPropertyDescription.h>
#import <CoreData/NSAttributeDescription.h>

NS_ASSUME_NONNULL_BEGIN

@class NSExpression;

/// A computed column of a fetch: an expression evaluated for each result, under a name.
API_AVAILABLE(macosx(10.6),ios(3.0))
@interface NSExpressionDescription : NSPropertyDescription {
}

/// The expression to evaluate.
@property (nullable, strong) NSExpression *expression;

/// The type of the value the expression produces.
@property () NSAttributeType expressionResultType;

@end

NS_ASSUME_NONNULL_END
