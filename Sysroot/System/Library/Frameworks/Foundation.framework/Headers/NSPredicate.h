/* Conditions on an object, written as text or made of parts. See
 * NSPredicate and "Predicate Programming Guide" in Apple's Foundation
 * documentation. */
#ifndef _SYSROOT_NS_PREDICATE_H
#define _SYSROOT_NS_PREDICATE_H

#include <Foundation/NSArray.h>
#include <Foundation/NSObject.h>
#include <Foundation/NSOrderedSet.h>
#include <Foundation/NSSet.h>

@class NSDictionary<KeyType, ObjectType>, NSString;

NS_ASSUME_NONNULL_BEGIN

FOUNDATION_EXPORT
@interface NSPredicate : NSObject <NSSecureCoding, NSCopying>

+ (NSPredicate *)predicateWithFormat:(NSString *)format argumentArray:(nullable NSArray *)arguments;
+ (NSPredicate *)predicateWithFormat:(NSString *)format, ...;
+ (NSPredicate *)predicateWithFormat:(NSString *)format arguments:(va_list)arguments;
+ (nullable NSPredicate *)predicateFromMetadataQueryString:(NSString *)query;
+ (NSPredicate *)predicateWithValue:(BOOL)value;
+ (NSPredicate *)predicateWithBlock:(BOOL (^)(id _Nullable object, NSDictionary<NSString *, id> *_Nullable variables))block;

/* The text of it. */
@property (readonly, copy) NSString *predicateFormat;

/* Values for its $VARIABLES, and whether it holds. */
- (instancetype)predicateWithSubstitutionVariables:(NSDictionary<NSString *, id> *)variables;
- (BOOL)evaluateWithObject:(nullable id)object;
- (BOOL)evaluateWithObject:(nullable id)object
     substitutionVariables:(nullable NSDictionary<NSString *, id> *)variables;

/* One that was read from an archive cannot be evaluated until this. */
- (void)allowEvaluation;

@end

@interface NSArray<ObjectType> (NSPredicateSupport)
- (NSArray<ObjectType> *)filteredArrayUsingPredicate:(NSPredicate *)predicate NS_SWIFT_NAME(filtered(using:));
@end

@interface NSMutableArray<ObjectType> (NSPredicateSupport)
- (void)filterUsingPredicate:(NSPredicate *)predicate;
@end

@interface NSSet<ObjectType> (NSPredicateSupport)
- (NSSet<ObjectType> *)filteredSetUsingPredicate:(NSPredicate *)predicate NS_SWIFT_NAME(filtered(using:));
@end

@interface NSMutableSet<ObjectType> (NSPredicateSupport)
- (void)filterUsingPredicate:(NSPredicate *)predicate;
@end

@interface NSOrderedSet<ObjectType> (NSPredicateSupport)
- (NSOrderedSet<ObjectType> *)filteredOrderedSetUsingPredicate:(NSPredicate *)predicate NS_SWIFT_NAME(filtered(using:));
@end

@interface NSMutableOrderedSet<ObjectType> (NSPredicateSupport)
- (void)filterUsingPredicate:(NSPredicate *)predicate;
@end

NS_ASSUME_NONNULL_END

#endif
