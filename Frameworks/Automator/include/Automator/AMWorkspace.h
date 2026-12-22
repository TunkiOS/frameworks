#pragma once
#include <os/availability.h>
#import <Cocoa/Cocoa.h>

#ifdef __cplusplus
extern "C" {
#endif

API_UNAVAILABLE(ios)
@interface AMWorkspace : NSObject {
@private
    id _reserved;
    id _reserved2;
    id _reserved3;
    NSError *_error;
    BOOL _didStart;
    BOOL _finishedRunning;
}
@property (readonly, nonatomic, class) AMWorkspace *sharedWorkspace;
- (id)runWorkflowAtPath:(NSString *)path withInput:(id)input error:(NSError * *)error API_UNAVAILABLE(ios);
@end

#ifdef __cplusplus
}
#endif
