/* The values predicates compare: constants, key paths, functions and what
 * is made of them. See NSExpression in Apple's Foundation documentation. */
#ifndef _SYSROOT_NS_EXPRESSION_H
#define _SYSROOT_NS_EXPRESSION_H

#include <Foundation/NSObject.h>

@class NSArray<ObjectType>, NSMutableDictionary<KeyType, ObjectType>, NSPredicate, NSString;

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(NSUInteger, NSExpressionType) {
    NSConstantValueExpressionType NS_SWIFT_NAME(constantValue) = 0,
    NSEvaluatedObjectExpressionType NS_SWIFT_NAME(evaluatedObject),
    NSVariableExpressionType NS_SWIFT_NAME(variable),
    NSKeyPathExpressionType NS_SWIFT_NAME(keyPath),
    NSFunctionExpressionType NS_SWIFT_NAME(function),
    NSUnionSetExpressionType NS_SWIFT_NAME(unionSet),
    NSIntersectSetExpressionType NS_SWIFT_NAME(intersectSet),
    NSMinusSetExpressionType NS_SWIFT_NAME(minusSet),
    NSSubqueryExpressionType NS_SWIFT_NAME(subquery) = 13,
    NSAggregateExpressionType NS_SWIFT_NAME(aggregate) = 14,
    NSAnyKeyExpressionType NS_SWIFT_NAME(anyKey) = 15,
    NSBlockExpressionType NS_SWIFT_NAME(block) = 19,
    NSConditionalExpressionType NS_SWIFT_NAME(conditional) = 20
} NS_SWIFT_NAME(NSExpression.ExpressionType);

FOUNDATION_EXPORT
@interface NSExpression : NSObject <NSSecureCoding, NSCopying>

/* From text, in the language of predicates. */
+ (NSExpression *)expressionWithFormat:(NSString *)format argumentArray:(NSArray *)arguments;
+ (NSExpression *)expressionWithFormat:(NSString *)format, ...;
+ (NSExpression *)expressionWithFormat:(NSString *)format arguments:(va_list)arguments;

/* From parts. */
+ (NSExpression *)expressionForConstantValue:(nullable id)value;
+ (NSExpression *)expressionForEvaluatedObject NS_SWIFT_NAME(expressionForEvaluatedObject());
+ (NSExpression *)expressionForVariable:(NSString *)name;
+ (NSExpression *)expressionForKeyPath:(NSString *)keyPath;
+ (NSExpression *)expressionForFunction:(NSString *)name arguments:(NSArray *)arguments;
+ (NSExpression *)expressionForFunction:(NSExpression *)target
                           selectorName:(NSString *)name
                              arguments:(nullable NSArray *)arguments;
+ (NSExpression *)expressionForAggregate:(NSArray<NSExpression *> *)parts;
+ (NSExpression *)expressionForUnionSet:(NSExpression *)left with:(NSExpression *)right;
+ (NSExpression *)expressionForIntersectSet:(NSExpression *)left with:(NSExpression *)right;
+ (NSExpression *)expressionForMinusSet:(NSExpression *)left with:(NSExpression *)right;
+ (NSExpression *)expressionForSubquery:(NSExpression *)expression
                  usingIteratorVariable:(NSString *)variable
                              predicate:(NSPredicate *)predicate;
+ (NSExpression *)expressionForAnyKey NS_SWIFT_NAME(expressionForAnyKey());
+ (NSExpression *)expressionForBlock:(id (^)(id _Nullable object, NSArray<NSExpression *> *expressions,
                                             NSMutableDictionary *_Nullable context))block
                           arguments:(nullable NSArray<NSExpression *> *)arguments NS_SWIFT_NAME(init(block:arguments:));
+ (NSExpression *)expressionForConditional:(NSPredicate *)predicate
                            trueExpression:(NSExpression *)yes
                           falseExpression:(NSExpression *)no;

- (instancetype)initWithExpressionType:(NSExpressionType)type NS_DESIGNATED_INITIALIZER;
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;

/* The parts. Asking for one its type does not have raises. */
@property (readonly) NSExpressionType expressionType;
@property (nullable, readonly, retain) id constantValue;
@property (readonly, copy) NSString *keyPath;
@property (readonly, copy) NSString *function;
@property (readonly, copy) NSString *variable;
@property (readonly, copy) NSExpression *operand;
@property (nullable, readonly, copy) NSArray<NSExpression *> *arguments;
@property (readonly, retain) id collection;
@property (readonly, copy) NSPredicate *predicate;
@property (readonly, copy) NSExpression *leftExpression;
@property (readonly, copy) NSExpression *rightExpression;
@property (readonly, copy) NSExpression *trueExpression;
@property (readonly, copy) NSExpression *falseExpression;
@property (readonly, copy) id (^expressionBlock)(id _Nullable, NSArray<NSExpression *> *, NSMutableDictionary *_Nullable);

- (nullable id)expressionValueWithObject:(nullable id)object context:(nullable NSMutableDictionary *)context;
/* One that was read from an archive cannot be evaluated until this. */
- (void)allowEvaluation;

@end

NS_ASSUME_NONNULL_END

#endif
