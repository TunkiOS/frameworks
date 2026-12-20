#include <Carbon/Carbon.h>
#include <assert.h>
#include <stdio.h>

struct State {
    EventLoopRef loop;
    EventLoopTimerRef timer;
    unsigned count;
};

static void fired(EventLoopTimerRef timer, void *data) {
    struct State *state = data;
    assert(timer == state->timer);
    assert(GetCurrentEventLoop() == state->loop);
    ++state->count;
    if (state->count == 2) {
        assert(RemoveEventLoopTimer(timer) == noErr);
        state->timer = NULL;
    }
    assert(QuitEventLoop(state->loop) == noErr);
}

int main(void) {
    struct State state = {GetCurrentEventLoop(), NULL, 0};
    EventLoopTimerUPP procedure = NewEventLoopTimerUPP(fired);
    assert(InstallEventLoopTimer(state.loop, kEventDurationForever, 0,
                                 procedure, &state, &state.timer) == noErr);
    assert(state.timer);
    assert(RunCurrentEventLoop(0.025) == eventLoopTimedOutErr);
    assert(state.count == 0);
    assert(SetEventLoopTimerNextFireTime(state.timer, 0.01) == noErr);
    assert(RunCurrentEventLoop(1) == eventLoopQuitErr);
    assert(state.count == 1);
    assert(RunCurrentEventLoop(0.025) == eventLoopTimedOutErr);
    assert(state.count == 1);
    assert(SetEventLoopTimerNextFireTime(state.timer, 0.01) == noErr);
    assert(RunCurrentEventLoop(1) == eventLoopQuitErr);
    assert(state.count == 2 && !state.timer);
    DisposeEventLoopTimerUPP(procedure);
    puts("Carbon event timer ABI checks passed");
    return 0;
}
