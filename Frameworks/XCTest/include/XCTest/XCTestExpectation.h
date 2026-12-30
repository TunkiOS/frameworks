#pragma once
#import <Foundation/Foundation.h>

NS_HEADER_AUDIT_BEGIN(nullability, sendability)

/// Something a test waits for, which other code says has happened.
NS_SWIFT_SENDABLE
@interface XCTestExpectation : NSObject

/// Makes an expectation with a description for messages.
- (instancetype)initWithDescription:(NSString *)expectationDescription NS_DESIGNATED_INITIALIZER;

/// The description shown in messages.
@property (copy) NSString *expectationDescription;
/// Whether the expectation is that it does not happen.
@property (getter=isInverted) BOOL inverted;
/// How many times it must be fulfilled.
@property (nonatomic) NSUInteger expectedFulfillmentCount;
/// Whether fulfilling it more often than that is a failure.
@property (nonatomic) BOOL assertForOverFulfill;

/// Says that what is expected has happened.
- (void)fulfill;

@end

NS_HEADER_AUDIT_END(nullability, sendability)
