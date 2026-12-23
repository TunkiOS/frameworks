#import <Foundation/Foundation.h>

/// The contents of a file at the top of a xar archive, or nil if there is no such file or it can't be read.
__attribute__((visibility("hidden"))) NSData *PKArchiveContents(NSURL *url, NSString *name);
