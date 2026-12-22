#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <GameplayKit/GameplayKitBase.h>

@class GKRule;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11))
@interface GKRuleSystem : NSObject
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
- (void)evaluate;
@property (readonly, retain, nonatomic) NSMutableDictionary * _Nonnull state;
@property (readonly, retain, nonatomic) NSArray<GKRule *> * _Nonnull rules;
- (void)addRule:(nonnull GKRule *)rule;
- (void)addRulesFromArray:(nonnull NSArray<GKRule *> *)rules;
- (void)removeAllRules;
@property (readonly, retain, nonatomic) NSArray<GKRule *> * _Nonnull agenda;
@property (readonly, retain, nonatomic) NSArray<GKRule *> * _Nonnull executed;
@property (readonly, retain, nonatomic) NSArray * _Nonnull facts;
- (float)gradeForFact:(nonnull id<NSObject>)fact;
- (float)minimumGradeForFacts:(nonnull NSArray *)facts;
- (float)maximumGradeForFacts:(nonnull NSArray *)facts;
- (void)assertFact:(nonnull id<NSObject>)fact;
- (void)assertFact:(nonnull id<NSObject>)fact grade:(float)grade;
- (void)retractFact:(nonnull id<NSObject>)fact;
- (void)retractFact:(nonnull id<NSObject>)fact grade:(float)grade;
- (void)reset;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11))
@interface GKRule : NSObject
@property (assign, nonatomic) NSInteger salience;
- (BOOL)evaluatePredicateWithSystem:(nonnull GKRuleSystem *)system;
- (void)performActionWithSystem:(nonnull GKRuleSystem *)system;
+ (nonnull instancetype)ruleWithPredicate:(nonnull NSPredicate *)predicate assertingFact:(nonnull id<NSObject>)fact grade:(float)grade;
+ (nonnull instancetype)ruleWithPredicate:(nonnull NSPredicate *)predicate retractingFact:(nonnull id<NSObject>)fact grade:(float)grade;
+ (nonnull instancetype)ruleWithBlockPredicate:(nonnull BOOL (^)(GKRuleSystem * _Nonnull))predicate action:(nonnull void (^)(GKRuleSystem * _Nonnull))action;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11))
@interface GKNSPredicateRule : GKRule
@property (readonly, retain, nonatomic) NSPredicate * _Nonnull predicate;
- (nonnull instancetype)initWithPredicate:(nonnull NSPredicate *)predicate;
- (BOOL)evaluatePredicateWithSystem:(nonnull GKRuleSystem *)system;
@end

#ifdef __cplusplus
}
#endif
