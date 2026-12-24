// Written for this project: Apple publishes no header for this class. The names are those that programs built against the
// framework send.
#import <Foundation/Foundation.h>
#import <sys/types.h>

NS_ASSUME_NONNULL_BEGIN

/// What a process list knows about one process.
@interface VMProcInfo : NSObject

/// The process's number.
@property (nonatomic, readonly) pid_t pid;
/// The name of the program the process runs.
@property (nonatomic, readonly, nullable) NSString *name;
/// The name to show a person for the process.
@property (nonatomic, readonly, nullable) NSString *requestedAppName;
/// Whether the program is in the Code Fragment Manager's format. None is.
@property (nonatomic, readonly) BOOL isCFM;
/// Whether the process is an application with a bundle. None is told apart here.
@property (nonatomic, readonly) BOOL isApp;

@end

NS_ASSUME_NONNULL_END
