/* Conditions joined with "and", "or" and "not". See NSCompoundPredicate in
 * Apple's Foundation documentation. */
#ifndef _SYSROOT_NS_COMPOUNDPREDICATE_H
#define _SYSROOT_NS_COMPOUNDPREDICATE_H

#include <Foundation/NSPredicate.h>

@class NSArray<ObjectType>;

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(NSUInteger, NSCompoundPredicateType) {
    NSNotPredicateType NS_SWIFT_NAME(not) = 0,
    NSAndPredicateType NS_SWIFT_NAME(and),
    NSOrPredicateType NS_SWIFT_NAME(or)
} NS_SWIFT_NAME(NSCompoundPredicate.LogicalType);

FOUNDATION_EXPORT
@interface NSCompoundPredicate : NSPredicate

- (instancetype)initWithType:(NSCompoundPredicateType)type
               subpredicates:(NSArray<NSPredicate *> *)subpredicates NS_DESIGNATED_INITIALIZER;
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
+ (NSCompoundPredicate *)andPredicateWithSubpredicates:(NSArray<NSPredicate *> *)subpredicates NS_SWIFT_NAME(init(andPredicateWithSubpredicates:));
+ (NSCompoundPredicate *)orPredicateWithSubpredicates:(NSArray<NSPredicate *> *)subpredicates NS_SWIFT_NAME(init(orPredicateWithSubpredicates:));
+ (NSCompoundPredicate *)notPredicateWithSubpredicate:(NSPredicate *)subpredicate NS_SWIFT_NAME(init(notPredicateWithSubpredicate:));

@property (readonly) NSCompoundPredicateType compoundPredicateType;
@property (readonly, copy) NSArray *subpredicates;

@end

NS_ASSUME_NONNULL_END

#endif
