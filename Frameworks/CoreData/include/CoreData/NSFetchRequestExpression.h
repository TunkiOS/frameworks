#pragma once
#import <Foundation/NSArray.h>
#import <Foundation/NSDictionary.h>
#import <Foundation/NSExpression.h>

NS_ASSUME_NONNULL_BEGIN

/// The expression type that marks an expression which runs a fetch request when evaluated.
static const NSExpressionType NSFetchRequestExpressionType = (NSExpressionType)50;

/// An expression that, when evaluated, runs a fetch request in a managed object context.
API_AVAILABLE(macosx(10.5),ios(3.0))
@interface NSFetchRequestExpression : NSExpression {
}

/// Makes an expression that runs the fetch request produced by `fetch` in the context produced by `context`; with `countFlag` set it yields only the count of matches.
+ (NSExpression*)expressionForFetch:(NSExpression*)fetch context:(NSExpression*)context countOnly:(BOOL)countFlag;

/// The expression that produces the fetch request to run.
@property (readonly, strong) NSExpression *requestExpression;

/// The expression that produces the managed object context to fetch in.
@property (readonly, strong) NSExpression *contextExpression;

/// Whether evaluating the expression yields only the number of matching objects.
@property (getter=isCountOnlyRequest, readonly) BOOL countOnlyRequest;

@end

NS_ASSUME_NONNULL_END
