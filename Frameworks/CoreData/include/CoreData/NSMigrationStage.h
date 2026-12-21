#pragma once
#import <Foundation/NSString.h>

NS_ASSUME_NONNULL_BEGIN

/// One step of a staged migration; use one of its subclasses.
API_AVAILABLE(macosx(14.0),ios(17.0),tvos(17.0),watchos(10.0))
@interface NSMigrationStage : NSObject

/// A name for the stage, used in logs and errors.
@property (nonatomic, null_resettable, copy) NSString *label;

@end

NS_ASSUME_NONNULL_END
