// Written for this project: Apple publishes no header for this class. The names are those that programs built against the
// framework send.
#import <Foundation/Foundation.h>

@class VMProcInfo;

NS_ASSUME_NONNULL_BEGIN

/// The processes of the person who runs the program.
@interface NSProcList : NSObject

/// One entry for each process running now, in the order of their numbers.
- (NSArray<VMProcInfo *> *)allProcInfos;

@end

NS_ASSUME_NONNULL_END
