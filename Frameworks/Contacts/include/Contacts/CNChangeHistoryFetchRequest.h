#pragma once
#include <os/availability.h>
#import <Contacts/CNFetchRequest.h>

@protocol CNKeyDescriptor;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0))
@interface CNChangeHistoryFetchRequest : CNFetchRequest <NSSecureCoding>
@property (copy, nonatomic, nullable) NSData *startingToken;
@property (copy, nonatomic, nullable) NSArray<id<CNKeyDescriptor>> *additionalContactKeyDescriptors;
@property (nonatomic) BOOL shouldUnifyResults;
@property (nonatomic) BOOL mutableObjects;
@property (nonatomic) BOOL includeGroupChanges;
@property (copy, nonatomic, nullable) NSArray<NSString *> *excludedTransactionAuthors;
@end

#ifdef __cplusplus
}
#endif
