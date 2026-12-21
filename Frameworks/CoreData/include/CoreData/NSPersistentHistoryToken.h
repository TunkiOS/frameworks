#pragma once
#import <Foundation/NSArray.h>

NS_ASSUME_NONNULL_BEGIN

/// An opaque marker of a point in a store's persistent history.
API_AVAILABLE(macosx(10.13),ios(11.0),tvos(11.0),watchos(4.0)) NS_SWIFT_SENDABLE
@interface NSPersistentHistoryToken : NSObject <NSCopying, NSSecureCoding>
@end

NS_ASSUME_NONNULL_END
