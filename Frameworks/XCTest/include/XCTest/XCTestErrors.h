#pragma once
#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// The domain of the errors XCTest makes.
FOUNDATION_EXPORT NSErrorDomain const XCTestErrorDomain;

/// The codes of errors in XCTestErrorDomain.
typedef NS_ENUM(NSInteger, XCTestErrorCode) {
    /// A wait ended because its time ran out.
    XCTestErrorCodeTimeoutWhileWaiting,
    /// A wait ended because a failure was recorded.
    XCTestErrorCodeFailureWhileWaiting,
};

NS_ASSUME_NONNULL_END
