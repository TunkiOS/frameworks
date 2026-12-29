#pragma once
#import <Foundation/Foundation.h>

@class XCTestExpectation;
@protocol XCTWaiterDelegate;

NS_ASSUME_NONNULL_BEGIN

/// How a wait ended.
typedef NS_ENUM(NSInteger, XCTWaiterResult) {
    /// Everything expected happened.
    XCTWaiterResultCompleted = 1,
    /// The time ran out first.
    XCTWaiterResultTimedOut,
    /// Expectations were fulfilled out of the order asked for.
    XCTWaiterResultIncorrectOrder,
    /// An inverted expectation was fulfilled.
    XCTWaiterResultInvertedFulfillment,
    /// A waiter around this one timed out.
    XCTWaiterResultInterrupted
};

#define XCT_WAIT_IN_ASYNC_CODE NS_SWIFT_UNAVAILABLE_FROM_ASYNC("In async code, await fulfillment(of:timeout:enforceOrder:)")

/// Waits for expectations, and tells its delegate how the wait went.
NS_SWIFT_SENDABLE
@interface XCTWaiter : NSObject

/// Makes a waiter that reports to `delegate`.
- (instancetype)initWithDelegate:(nullable id<XCTWaiterDelegate>)delegate NS_DESIGNATED_INITIALIZER;

/// The object told how waits end.
@property (nullable, weak) id<XCTWaiterDelegate> delegate;
/// The expectations fulfilled so far, in the order they were.
@property (readonly) NSArray<XCTestExpectation *> *fulfilledExpectations;

/// Waits, without a time limit, until every expectation is fulfilled.
- (XCTWaiterResult)waitForExpectations:(NSArray<XCTestExpectation *> *)expectations XCT_WAIT_IN_ASYNC_CODE;
/// Waits at most `seconds`.
- (XCTWaiterResult)waitForExpectations:(NSArray<XCTestExpectation *> *)expectations timeout:(NSTimeInterval)seconds XCT_WAIT_IN_ASYNC_CODE;
/// Waits without a time limit, requiring the order of the array if asked.
- (XCTWaiterResult)waitForExpectations:(NSArray<XCTestExpectation *> *)expectations enforceOrder:(BOOL)enforceOrderOfFulfillment XCT_WAIT_IN_ASYNC_CODE;
/// Waits at most `seconds`, requiring the order of the array if asked.
- (XCTWaiterResult)waitForExpectations:(NSArray<XCTestExpectation *> *)expectations timeout:(NSTimeInterval)seconds enforceOrder:(BOOL)enforceOrderOfFulfillment XCT_WAIT_IN_ASYNC_CODE;

/// The same waits, with a waiter made for the purpose.
+ (XCTWaiterResult)waitForExpectations:(NSArray<XCTestExpectation *> *)expectations NS_WARN_UNUSED_RESULT XCT_WAIT_IN_ASYNC_CODE;
+ (XCTWaiterResult)waitForExpectations:(NSArray<XCTestExpectation *> *)expectations timeout:(NSTimeInterval)seconds NS_WARN_UNUSED_RESULT XCT_WAIT_IN_ASYNC_CODE;
+ (XCTWaiterResult)waitForExpectations:(NSArray<XCTestExpectation *> *)expectations enforceOrder:(BOOL)enforceOrderOfFulfillment NS_WARN_UNUSED_RESULT XCT_WAIT_IN_ASYNC_CODE;
+ (XCTWaiterResult)waitForExpectations:(NSArray<XCTestExpectation *> *)expectations timeout:(NSTimeInterval)seconds enforceOrder:(BOOL)enforceOrderOfFulfillment NS_WARN_UNUSED_RESULT XCT_WAIT_IN_ASYNC_CODE;

@end

/// What a waiter tells its delegate.
@protocol XCTWaiterDelegate <NSObject>
@optional

/// The time ran out with these expectations not fulfilled.
- (void)waiter:(XCTWaiter *)waiter didTimeoutWithUnfulfilledExpectations:(NSArray<XCTestExpectation *> *)unfulfilledExpectations;
/// `expectation` was fulfilled before `requiredExpectation`, which the order put first.
- (void)waiter:(XCTWaiter *)waiter fulfillmentDidViolateOrderingConstraintsForExpectation:(XCTestExpectation *)expectation requiredExpectation:(XCTestExpectation *)requiredExpectation;
/// An inverted expectation was fulfilled.
- (void)waiter:(XCTWaiter *)waiter didFulfillInvertedExpectation:(XCTestExpectation *)expectation;
/// `waiter` was waiting inside `outerWaiter`, whose time ran out.
- (void)nestedWaiter:(XCTWaiter *)waiter wasInterruptedByTimedOutWaiter:(XCTWaiter *)outerWaiter;

@end

NS_ASSUME_NONNULL_END
