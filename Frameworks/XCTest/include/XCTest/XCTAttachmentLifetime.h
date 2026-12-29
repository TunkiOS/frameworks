#pragma once
#import <Foundation/Foundation.h>

/// Whether an attachment is kept once its test has ended.
typedef NS_ENUM(NSInteger, XCTAttachmentLifetime) {
    /// Kept whatever the test's result.
    XCTAttachmentLifetimeKeepAlways = 0,
    /// Kept only if the test fails.
    XCTAttachmentLifetimeDeleteOnSuccess = 1
};
