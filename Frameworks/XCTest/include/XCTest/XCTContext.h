#pragma once
#import <Foundation/Foundation.h>

@protocol XCTActivity;

NS_ASSUME_NONNULL_BEGIN

/// Runs the named steps a test is divided into.
@interface XCTContext : NSObject

- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;

/// Runs `block` as a step called `name` of the test running. Swift calls it through
/// the overlay's runActivity(named:block:).
+ (void)runActivityNamed:(NSString *)name block:(NS_NOESCAPE void (^)(id<XCTActivity> activity))block NS_REFINED_FOR_SWIFT;

@end

NS_ASSUME_NONNULL_END
