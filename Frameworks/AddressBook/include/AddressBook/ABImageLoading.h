#pragma once
#include <os/availability.h>
#include <AddressBook/AddressBook.h>
#ifdef __OBJC__

@protocol ABImageClient <NSObject>
- (void)consumeImageData:(NSData *)data forTag:(NSInteger)tag;
@end

@interface ABPerson(ABPersonImageAdditions)
- (BOOL)setImageData:(NSData *)data;
- (NSData *)imageData;
- (NSInteger)beginLoadingImageDataForClient:(id<ABImageClient>)client;
+ (void)cancelLoadingImageDataForTag:(NSInteger)tag;
@end

#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifndef __OBJC__
int (NSData);
int (NSInteger);
#endif

#ifdef __cplusplus
}
#endif
