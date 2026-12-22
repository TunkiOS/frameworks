#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Social/SocialDefines.h>
#import <Social/SLServiceTypes.h>

@class ACAccount;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) SLRequestMethod : NSInteger;
typedef enum SLRequestMethod SLRequestMethod;

enum SLRequestMethod : NSInteger {
    SLRequestMethodGET,
    SLRequestMethodPOST,
    SLRequestMethodDELETE,
    SLRequestMethodPUT
};
typedef void (^SLRequestHandler)(NSData *__strong, NSHTTPURLResponse *__strong, NSError *);

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.8))
@interface SLRequest : NSObject
+ (SLRequest *)requestForServiceType:(NSString *)serviceType requestMethod:(SLRequestMethod)requestMethod URL:(NSURL *)url parameters:(NSDictionary *)parameters;
@property (retain, nonatomic) ACAccount *account;
@property (readonly, nonatomic) SLRequestMethod requestMethod;
@property (readonly, nonatomic) NSURL *URL;
@property (readonly, nonatomic) NSDictionary *parameters;
- (void)addMultipartData:(NSData *)data withName:(NSString *)name type:(NSString *)type filename:(NSString *)filename;
- (void)addMultipartData:(NSData *)data withName:(NSString *)name type:(NSString *)type __attribute__((deprecated("No longer supported.")));
- (NSURLRequest *)preparedURLRequest;
- (void)performRequestWithHandler:(SLRequestHandler)handler;
@end

#ifdef __cplusplus
}
#endif
