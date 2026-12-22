#pragma once
#include <os/availability.h>
#import <GameplayKit/GameplayKitBase.h>
#import <GameplayKit/GKRandomSource.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.12))
@interface GKDecisionNode : NSObject
- (nonnull instancetype)createBranchWithValue:(nonnull NSNumber *)value attribute:(nonnull id<NSObject>)attribute;
- (nonnull instancetype)createBranchWithPredicate:(nonnull NSPredicate *)predicate attribute:(nonnull id<NSObject>)attribute;
- (nonnull instancetype)createBranchWithWeight:(NSInteger)weight attribute:(nonnull id<NSObject>)attribute;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.12))
@interface GKDecisionTree : NSObject <NSSecureCoding>
@property (readonly, nonatomic, nullable) GKDecisionNode *rootNode;
@property (copy, nonatomic) GKRandomSource * _Nonnull randomSource;
- (nonnull instancetype)initWithAttribute:(nonnull id<NSObject>)attribute;
- (nonnull instancetype)initWithExamples:(nonnull NSArray<NSArray<id<NSObject>> *> *)examples actions:(nonnull NSArray<id<NSObject>> *)actions attributes:(nonnull NSArray<id<NSObject>> *)attributes;
- (nonnull instancetype)initWithURL:(nonnull NSURL *)url error:(NSError * _Nullable)error;
- (BOOL)exportToURL:(nonnull NSURL *)url error:(NSError * _Nullable)error;
- (nullable id<NSObject>)findActionForAnswers:(nonnull NSDictionary<id<NSObject>,id<NSObject>> *)answers;
@end

#ifdef __cplusplus
}
#endif
