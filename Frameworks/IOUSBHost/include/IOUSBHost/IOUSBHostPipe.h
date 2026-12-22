#pragma once
#include <os/availability.h>
#import <IOUSBHost/IOUSBHostIOSource.h>

@class IOUSBHostStream;

@interface IOUSBHostPipe : IOUSBHostIOSource
@property (readonly) const IOUSBHostIOSourceDescriptors * _Nonnull originalDescriptors;
@property (readonly) const IOUSBHostIOSourceDescriptors * _Nonnull descriptors;
- (BOOL)adjustPipeWithDescriptors:(nonnull const IOUSBHostIOSourceDescriptors *)descriptors error:(NSError * _Nullable * _Nullable)error;
@property (readonly) NSTimeInterval idleTimeout;
- (BOOL)setIdleTimeout:(NSTimeInterval)idleTimeout error:(NSError * _Nullable * _Nullable)error;
- (BOOL)clearStallWithError:(NSError * _Nullable * _Nullable)error;
- (BOOL)sendControlRequest:(IOUSBDeviceRequest)request data:(nullable NSMutableData *)data bytesTransferred:(nullable NSUInteger *)bytesTransferred completionTimeout:(NSTimeInterval)completionTimeout error:(NSError * _Nullable * _Nullable)error __attribute__((swift_private));
- (BOOL)sendControlRequest:(IOUSBDeviceRequest)request data:(nullable NSMutableData *)data bytesTransferred:(nullable NSUInteger *)bytesTransferred error:(NSError * _Nullable * _Nullable)error NS_SWIFT_UNAVAILABLE("Not available in Swift.");
- (BOOL)sendControlRequest:(IOUSBDeviceRequest)request error:(NSError * _Nullable * _Nullable)error NS_SWIFT_UNAVAILABLE("Not available in Swift.");
- (BOOL)enqueueControlRequest:(IOUSBDeviceRequest)request data:(nullable NSMutableData *)data completionTimeout:(NSTimeInterval)completionTimeout error:(NSError * _Nullable * _Nullable)error completionHandler:(nullable IOUSBHostCompletionHandler)completionHandler __attribute__((swift_private));
- (BOOL)enqueueControlRequest:(IOUSBDeviceRequest)request data:(nullable NSMutableData *)data error:(NSError * _Nullable * _Nullable)error completionHandler:(nullable IOUSBHostCompletionHandler)completionHandler NS_SWIFT_UNAVAILABLE("Not available in Swift.");
- (BOOL)enqueueControlRequest:(IOUSBDeviceRequest)request error:(NSError * _Nullable * _Nullable)error completionHandler:(nullable IOUSBHostCompletionHandler)completionHandler NS_SWIFT_UNAVAILABLE("Not available in Swift.");
- (BOOL)abortWithOption:(IOUSBHostAbortOption)option error:(NSError * _Nullable * _Nullable)error __attribute__((swift_private));
- (BOOL)abortWithError:(NSError * _Nullable * _Nullable)error NS_SWIFT_UNAVAILABLE("Not available in Swift.");
- (BOOL)sendIORequestWithData:(nullable NSMutableData *)data bytesTransferred:(nullable NSUInteger *)bytesTransferred completionTimeout:(NSTimeInterval)completionTimeout error:(NSError * _Nullable * _Nullable)error __attribute__((swift_private));
- (BOOL)enqueueIORequestWithData:(nullable NSMutableData *)data completionTimeout:(NSTimeInterval)completionTimeout error:(NSError * _Nullable * _Nullable)error completionHandler:(nullable IOUSBHostCompletionHandler)completionHandler;
- (BOOL)sendIORequestWithData:(nonnull NSMutableData *)data frameList:(nonnull IOUSBHostIsochronousFrame *)frameList frameListCount:(NSUInteger)frameListCount firstFrameNumber:(uint64_t)firstFrameNumber error:(NSError * _Nullable * _Nullable)error API_DEPRECATED("No longer supported.", macos(10.15, 100000));
- (BOOL)enqueueIORequestWithData:(nonnull NSMutableData *)data frameList:(nonnull IOUSBHostIsochronousFrame *)frameList frameListCount:(NSUInteger)frameListCount firstFrameNumber:(uint64_t)firstFrameNumber error:(NSError * _Nullable * _Nullable)error completionHandler:(nullable IOUSBHostIsochronousCompletionHandler)completionHandler API_DEPRECATED("No longer supported.", macos(10.15, 100000));
- (BOOL)sendIORequestWithData:(nonnull NSMutableData *)data transactionList:(nonnull IOUSBHostIsochronousTransaction *)transactionList transactionListCount:(NSUInteger)transactionListCount firstFrameNumber:(uint64_t)firstFrameNumber options:(IOUSBHostIsochronousTransferOptions)options error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(12.0));
- (BOOL)enqueueIORequestWithData:(nonnull NSMutableData *)data transactionList:(nonnull IOUSBHostIsochronousTransaction *)transactionList transactionListCount:(NSUInteger)transactionListCount firstFrameNumber:(uint64_t)firstFrameNumber options:(IOUSBHostIsochronousTransferOptions)options error:(NSError * _Nullable * _Nullable)error completionHandler:(nullable IOUSBHostIsochronousTransactionCompletionHandler)completionHandler API_AVAILABLE(macos(12.0));
- (BOOL)enableStreamsWithError:(NSError * _Nullable * _Nullable)error;
- (BOOL)disableStreamsWithError:(NSError * _Nullable * _Nullable)error;
- (nullable IOUSBHostStream *)copyStreamWithStreamID:(NSUInteger)streamID error:(NSError * _Nullable * _Nullable)error;
@end
