#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <GameplayKit/GameplayKitBase.h>

@class GKRule;

#ifdef __cplusplus
extern "C" {
#endif

/// Rules and the facts that they are about. Rules find new facts, which let other rules apply.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11))
@interface GKRuleSystem : NSObject
/// Makes a system with no rules and no facts.
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
/// Carries out the rules of the agenda whose predicates are true.
- (void)evaluate;
/// What rules need to know that is not a fact.
@property (readonly, retain, nonatomic) NSMutableDictionary * _Nonnull state;
/// All rules.
@property (readonly, retain, nonatomic) NSArray<GKRule *> * _Nonnull rules;
/// Adds a rule, which goes on the agenda too.
- (void)addRule:(nonnull GKRule *)rule;
/// Adds rules, which go on the agenda too.
- (void)addRulesFromArray:(nonnull NSArray<GKRule *> *)rules;
/// Removes all rules.
- (void)removeAllRules;
/// The rules that have not been carried out yet, the most important ones first.
@property (readonly, retain, nonatomic) NSArray<GKRule *> * _Nonnull agenda;
/// The rules that were carried out, in that order.
@property (readonly, retain, nonatomic) NSArray<GKRule *> * _Nonnull executed;
/// What is known to be true, at least in part.
@property (readonly, retain, nonatomic) NSArray * _Nonnull facts;
/// How true a fact is, from 0 to 1.
- (float)gradeForFact:(nonnull id<NSObject>)fact;
/// The grade of the least true of some facts: how true it is that all of them hold.
- (float)minimumGradeForFacts:(nonnull NSArray *)facts;
/// The grade of the most true of some facts: how true it is that any of them holds.
- (float)maximumGradeForFacts:(nonnull NSArray *)facts;
/// Makes a fact fully true.
- (void)assertFact:(nonnull id<NSObject>)fact;
/// Makes a fact truer by a grade.
- (void)assertFact:(nonnull id<NSObject>)fact grade:(float)grade;
/// Makes a fact untrue.
- (void)retractFact:(nonnull id<NSObject>)fact;
/// Makes a fact less true by a grade.
- (void)retractFact:(nonnull id<NSObject>)fact grade:(float)grade;
/// Forgets all facts and puts all rules back on the agenda. The state stays.
- (void)reset;
@end

/// Something to do if a condition is met.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11))
@interface GKRule : NSObject
/// How important the rule is. Those with a higher number come first.
@property (assign, nonatomic) NSInteger salience;
/// Whether the rule applies to a system as it is now.
- (BOOL)evaluatePredicateWithSystem:(nonnull GKRuleSystem *)system;
/// Does what the rule is for.
- (void)performActionWithSystem:(nonnull GKRuleSystem *)system;
/// Makes a rule that asserts a fact if a predicate is true.
+ (nonnull instancetype)ruleWithPredicate:(nonnull NSPredicate *)predicate assertingFact:(nonnull id<NSObject>)fact grade:(float)grade;
/// Makes a rule that retracts a fact if a predicate is true.
+ (nonnull instancetype)ruleWithPredicate:(nonnull NSPredicate *)predicate retractingFact:(nonnull id<NSObject>)fact grade:(float)grade;
/// Makes a rule of two blocks: whether it applies, and what it does.
+ (nonnull instancetype)ruleWithBlockPredicate:(nonnull BOOL (^)(GKRuleSystem * _Nonnull))predicate action:(nonnull void (^)(GKRuleSystem * _Nonnull))action;
@end

/// A rule whose condition is a predicate. Subclasses say what it does.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11))
@interface GKNSPredicateRule : GKRule
/// The condition. Its variables are the entries of the system's state.
@property (readonly, retain, nonatomic) NSPredicate * _Nonnull predicate;
/// Makes a rule with a condition.
- (nonnull instancetype)initWithPredicate:(nonnull NSPredicate *)predicate;
/// Whether the predicate is true for a system.
- (BOOL)evaluatePredicateWithSystem:(nonnull GKRuleSystem *)system;
@end

#ifdef __cplusplus
}
#endif
