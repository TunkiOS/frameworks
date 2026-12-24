#import <BaseBoard/BaseBoard.h>
#import <pthread.h>

void BSDispatchMain(dispatch_block_t block) {
    if (pthread_main_np()) block();
    else dispatch_async(dispatch_get_main_queue(), block);
}
