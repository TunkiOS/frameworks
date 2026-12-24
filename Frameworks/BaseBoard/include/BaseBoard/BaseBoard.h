// Written for this project: Apple publishes no header for this framework. The name is in the SDK's list of exports, and the type
// is the one that calls with chosen blocks agree with on macOS 27.0.
#import <dispatch/dispatch.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Runs a block on the main thread. Called there, the block has run when the function returns; called elsewhere, the block is
/// put on the main queue and the function returns before it runs.
__attribute__((visibility("default"))) extern void BSDispatchMain(dispatch_block_t _Nonnull block);

#ifdef __cplusplus
}
#endif
