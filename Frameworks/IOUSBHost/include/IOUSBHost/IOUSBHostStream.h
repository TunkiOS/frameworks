#pragma once
#include <os/availability.h>
#import <IOUSBHost/IOUSBHostIOSource.h>

@class IOUSBHostPipe;

@interface IOUSBHostStream : IOUSBHostIOSource
@property (readonly) IOUSBHostPipe * _Nonnull hostPipe;
@property (readonly) NSUInteger streamID;
- (BOOL)abortWithOption:(IOUSBHostAbortOption)option error:(NSError * _Nullable * _Nullable)error;
- (BOOL)abortWithError:(NSError * _Nullable * _Nullable)error;
- (BOOL)sendIORequestWithData:(nullable NSMutableData *)data bytesTransferred:(nullable NSUInteger *)bytesTransferred error:(NSError * _Nullable * _Nullable)error __attribute__((swift_private));
- (BOOL)enqueueIORequestWithData:(nullable NSMutableData *)data error:(NSError * _Nullable * _Nullable)error completionHandler:(nullable IOUSBHostCompletionHandler)completionHandler;
@end
