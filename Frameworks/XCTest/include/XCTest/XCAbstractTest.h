#pragma once
#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// What a test case and a suite of tests have in common: a name, a count of cases, and
/// the work done before and after a run.
@interface XCTest : NSObject

/// How many test cases this test runs.
@property (readonly) NSUInteger testCaseCount;
/// The test's name.
@property (readonly, copy) NSString *name;
/// The class of the object that records this test's run.
@property (readonly, nullable) Class testRunClass;

/// Runs the test and records the result in a new run object.
- (void)runTest;

/// Prepares for a test and calls `completion` when ready, with an error if it could not.
- (void)setUpWithCompletionHandler:(void (^)(NSError * _Nullable error))completion;
/// Prepares for a test; returns NO and sets `error` if it could not.
- (BOOL)setUpWithError:(NSError **)error;
/// Prepares for a test.
- (void)setUp;
/// Cleans up after a test.
- (void)tearDown;
/// Cleans up after a test; returns NO and sets `error` if it could not.
- (BOOL)tearDownWithError:(NSError **)error;
/// Cleans up after a test and calls `completion` when done, with an error if it could not.
- (void)tearDownWithCompletionHandler:(void (^)(NSError * _Nullable error))completion;

@end

NS_ASSUME_NONNULL_END
