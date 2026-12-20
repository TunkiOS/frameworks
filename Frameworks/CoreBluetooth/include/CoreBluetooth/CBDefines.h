#import <Foundation/Foundation.h>

/** Marks a class as part of the framework's exported surface. */
#define CB_EXTERN_CLASS __attribute__((visibility("default")))
