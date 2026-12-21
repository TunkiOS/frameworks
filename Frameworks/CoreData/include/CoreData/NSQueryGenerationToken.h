#pragma once
#import <Foundation/NSArray.h>

NS_ASSUME_NONNULL_BEGIN

/// An opaque marker for a version of the store's data that a context can stay pinned to while reading.
API_AVAILABLE(macosx(10.12),ios(10.0),tvos(10.0),watchos(3.0))

@interface NSQueryGenerationToken : NSObject <NSCopying, NSSecureCoding>

/// A token asking a context to pin itself to the newest generation when it next reads.
@property (class, readonly, strong) NSQueryGenerationToken *currentQueryGenerationToken;

@end

NS_ASSUME_NONNULL_END
