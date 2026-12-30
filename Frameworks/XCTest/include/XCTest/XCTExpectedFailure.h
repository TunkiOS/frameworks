#pragma once
#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@class XCTIssue;
@class XCTExpectedFailureOptions;

/// Says that the test running is expected to fail from here on, and why.
FOUNDATION_EXPORT void XCTExpectFailure(NSString * _Nullable failureReason)
    NS_SWIFT_UNAVAILABLE("Swift has XCTExpectFailure(_:options:)");
/// The same, with options. Swift calls it through the overlay's XCTExpectFailure(_:options:).
FOUNDATION_EXPORT void XCTExpectFailureWithOptions(NSString * _Nullable failureReason,
                                                   XCTExpectedFailureOptions *options) NS_REFINED_FOR_SWIFT;
/// Runs a block that is expected to fail.
FOUNDATION_EXPORT void XCTExpectFailureInBlock(NSString * _Nullable failureReason,
                                               NS_NOESCAPE void (^failingBlock)(void))
    NS_SWIFT_UNAVAILABLE("Swift has XCTExpectFailure(_:options:failingBlock:)");
/// The same, with options. Swift calls it through the overlay's XCTExpectFailure(_:options:failingBlock:).
FOUNDATION_EXPORT void XCTExpectFailureWithOptionsInBlock(NSString * _Nullable failureReason,
                                                          XCTExpectedFailureOptions *options,
                                                          NS_NOESCAPE void (^failingBlock)(void)) NS_REFINED_FOR_SWIFT;

/// How an expected failure is matched and enforced.
@interface XCTExpectedFailureOptions : NSObject <NSCopying, NSSecureCoding>

/// Decides whether an issue is one of those expected.
@property (copy) BOOL (^issueMatcher)(XCTIssue *);
/// Whether the failure is expected at all.
@property (getter=isEnabled) BOOL enabled;
/// Whether it is a failure of its own when the expected one does not happen.
@property (getter=isStrict) BOOL strict;

/// Options that let the expected failure not happen.
+ (XCTExpectedFailureOptions *)nonStrictOptions;

@end

/// A failure that was expected, with the issue that matched it.
@interface XCTExpectedFailure : NSObject <NSSecureCoding>

- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;

/// The reason given for expecting the failure.
@property (readonly, nullable, copy) NSString *failureReason;
/// The issue that matched.
@property (readonly, copy) XCTIssue *issue;

@end

NS_ASSUME_NONNULL_END
