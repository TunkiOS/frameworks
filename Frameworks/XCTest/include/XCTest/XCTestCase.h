#pragma once
#import <Foundation/Foundation.h>
#import <XCTest/XCAbstractTest.h>
#import <XCTest/XCTActivity.h>

NS_ASSUME_NONNULL_BEGIN

@class XCTIssue;

/// One test: a method of a subclass, run with the set-up and tear-down around it.
@interface XCTestCase : XCTest

/// A test case that runs the invocation.
+ (instancetype)testCaseWithInvocation:(nullable NSInvocation *)invocation;
/// Makes a test case that runs the invocation.
- (instancetype)initWithInvocation:(nullable NSInvocation *)invocation;
/// A test case that runs the method `selector` names.
+ (nullable instancetype)testCaseWithSelector:(SEL)selector;
/// Makes a test case that runs the method `selector` names.
- (instancetype)initWithSelector:(SEL)selector;

/// What the test case runs.
@property (strong, nullable) NSInvocation *invocation;
/// Runs the test method, with set-up before and tear-down after.
- (void)invokeTest;
/// Whether the test goes on after a failure is recorded.
@property BOOL continueAfterFailure;
/// Records a problem found in this test.
- (void)recordIssue:(XCTIssue *)issue;
/// An invocation for each test method of the class.
@property (class, readonly, copy) NSArray<NSInvocation *> *testInvocations;
/// Has `block` run when the test ends. Swift calls it through the overlay's addTeardownBlock(_:).
- (void)addTeardownBlock:(void (^)(void))block;
/// Has `block` run when the test ends, which lasts until the block calls `completion`.
- (void)addAsyncTeardownBlock:(void (^)(void (^completion)(NSError * _Nullable error)))block;
/// How long the test may run.
@property NSTimeInterval executionTimeAllowance;

@end

@interface XCTestCase (XCTestSuiteExtensions)

/// Prepares once for all tests of the class.
+ (void)setUp;
/// Cleans up once after all tests of the class.
+ (void)tearDown;

@end

/// A test case is itself the outermost step of its test.
@interface XCTestCase (XCTActivity) <XCTActivity>
@end

NS_ASSUME_NONNULL_END
