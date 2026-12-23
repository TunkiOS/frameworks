#pragma once
#include <os/availability.h>
#import <GameplayKit/GameplayKitBase.h>
#import <GameplayKit/GKRandomSource.h>

#ifdef __cplusplus
extern "C" {
#endif

/// A question or an action in a decision tree. Its branches are the possible answers.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.12))
@interface GKDecisionNode : NSObject
/// Adds a branch for an answer that equals a value, and returns the node it leads to.
- (nonnull instancetype)createBranchWithValue:(nonnull NSNumber *)value attribute:(nonnull id<NSObject>)attribute;
/// Adds a branch for the answers that a predicate accepts, and returns the node it leads to.
- (nonnull instancetype)createBranchWithPredicate:(nonnull NSPredicate *)predicate attribute:(nonnull id<NSObject>)attribute;
/// Adds a branch that is taken at random, more often the larger its weight, and returns the node it leads to.
- (nonnull instancetype)createBranchWithWeight:(NSInteger)weight attribute:(nonnull id<NSObject>)attribute;
@end

/// Finds an action by asking one question after another. A program builds the tree, or it is learned from examples.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.12))
@interface GKDecisionTree : NSObject <NSSecureCoding>
/// The first question.
@property (readonly, nonatomic, nullable) GKDecisionNode *rootNode;
/// Where the random numbers for weighted branches come from.
@property (copy, nonatomic) GKRandomSource * _Nonnull randomSource;
/// Makes a tree that is only its first question.
- (nonnull instancetype)initWithAttribute:(nonnull id<NSObject>)attribute;
/// Learns a tree from examples. Each example has an answer for each attribute, and its action is at the same index.
- (nonnull instancetype)initWithExamples:(nonnull NSArray<NSArray<id<NSObject>> *> *)examples actions:(nonnull NSArray<id<NSObject>> *)actions attributes:(nonnull NSArray<id<NSObject>> *)attributes;
/// Reads a tree from a file that was exported.
- (nonnull instancetype)initWithURL:(nonnull NSURL *)url error:(NSError * _Nullable)error;
/// Writes the tree to a file, and returns whether that worked.
- (BOOL)exportToURL:(nonnull NSURL *)url error:(NSError * _Nullable)error;
/// The action that answers, by attribute, lead to, or nil if one is missing or has no branch.
- (nullable id<NSObject>)findActionForAnswers:(nonnull NSDictionary<id<NSObject>,id<NSObject>> *)answers;
@end

#ifdef __cplusplus
}
#endif
