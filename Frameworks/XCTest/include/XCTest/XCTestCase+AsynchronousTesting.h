#pragma once
#import <Foundation/Foundation.h>
#import <XCTest/XCTestCase.h>
#import <XCTest/XCTWaiter.h>

@class XCTestExpectation;

NS_ASSUME_NONNULL_BEGIN

/// Called when a wait of a test case ends, with an error if it did not end well.
typedef void (^XCWaitCompletionHandler)(NSError * _Nullable error);

/// A test case makes expectations and waits for them, as the delegate of its own waiters.
@interface XCTestCase (AsynchronousTesting) <XCTWaiterDelegate>

/// Makes an expectation of this test, which waitForExpectationsWithTimeout:handler: waits for.
- (XCTestExpectation *)expectationWithDescription:(NSString *)description NS_WARN_UNUSED_RESULT;

/// Waits for every expectation the test case made, then calls `handler`.
- (void)waitForExpectationsWithTimeout:(NSTimeInterval)timeout handler:(nullable NS_SWIFT_SENDABLE XCWaitCompletionHandler)handler
    __attribute__((swift_attr("@MainActor"))) XCT_WAIT_IN_ASYNC_CODE;

/// Waits, without a time limit, until every expectation given is fulfilled.
- (void)waitForExpectations:(NSArray<XCTestExpectation *> *)expectations XCT_WAIT_IN_ASYNC_CODE;
/// Waits at most `seconds`.
- (void)waitForExpectations:(NSArray<XCTestExpectation *> *)expectations timeout:(NSTimeInterval)seconds XCT_WAIT_IN_ASYNC_CODE;
/// Waits without a time limit, requiring the order of the array if asked.
- (void)waitForExpectations:(NSArray<XCTestExpectation *> *)expectations enforceOrder:(BOOL)enforceOrderOfFulfillment XCT_WAIT_IN_ASYNC_CODE;
/// Waits at most `seconds`, requiring the order of the array if asked.
- (void)waitForExpectations:(NSArray<XCTestExpectation *> *)expectations timeout:(NSTimeInterval)seconds enforceOrder:(BOOL)enforceOrderOfFulfillment XCT_WAIT_IN_ASYNC_CODE;

@end

NS_ASSUME_NONNULL_END
