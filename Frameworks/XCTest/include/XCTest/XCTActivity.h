#pragma once
#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@class XCTAttachment;

/// A named step of a test, which attachments can be added to.
@protocol XCTActivity <NSObject>

/// The activity's name.
@property (readonly, copy) NSString *name;

/// Adds a file or data to the activity's record.
- (void)addAttachment:(XCTAttachment *)attachment;

@end

NS_ASSUME_NONNULL_END
