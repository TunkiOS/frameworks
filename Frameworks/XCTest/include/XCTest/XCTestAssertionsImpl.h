#pragma once
#import <Foundation/Foundation.h>

@class XCTestCase;

NS_ASSUME_NONNULL_BEGIN

/// Records the failure of an assertion at a line of a file on `test`, from a description
/// already put together. `expected` is NO for a failure that an assertion did not look
/// for, such as an error thrown while it was evaluated.
FOUNDATION_EXPORT void _XCTPreformattedFailureHandler(XCTestCase * _Nullable test, BOOL expected, NSString *filePath,
                                                      NSUInteger lineNumber, NSString *condition, NSString *message);

NS_ASSUME_NONNULL_END
