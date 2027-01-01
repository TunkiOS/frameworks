import Testing
import GraphiteCore
import GraphiteEvents
@testable import HIToolboxPrivate

// QuitApplicationEventLoop ends a running RunApplicationEventLoop;
// windows enter and leave the application-modal state, and
// QuitAppModalLoopForWindow ends that window's loop; a user input event
// is a hardware event such as a click or a key.
@Suite struct ApplicationRunTests {

    @Test func aQuitEndsTheRunThatIsOn() {
        let run = ApplicationRun()
        #expect(!run.isRunning && !run.quitRun() && !run.shouldQuitRun)
        run.beginRun()
        #expect(run.isRunning && !run.shouldQuitRun)
        #expect(run.quitRun() && run.shouldQuitRun)
        run.endRun()
        #expect(!run.isRunning && !run.shouldQuitRun)
        // A quit from the run before doesn't end the next.
        run.beginRun()
        #expect(!run.shouldQuitRun)
        run.endRun()
    }

    @Test func theLaunchEventGoesOutOnce() {
        let queued = ApplicationRun()
        #expect(queued.takeLaunchRecord() && !queued.takeLaunchRecord())
        #expect(queued.takeLaunchSend() && !queued.takeLaunchSend())
        let sentFirst = ApplicationRun()
        #expect(sentFirst.takeLaunchSend())
        #expect(!sentFirst.takeLaunchRecord() && !sentFirst.takeLaunchSend())
    }

    @Test func modalWindowsStack() {
        let run = ApplicationRun()
        #expect(run.beginModalState(for: 1) && run.beginModalState(for: 2))
        #expect(!run.beginModalState(for: 1) && run.modalWindows == [1, 2])
        #expect(run.endModalState(for: 1) && run.modalWindows == [2])
        #expect(!run.endModalState(for: 1) && run.endModalState(for: 2) && run.modalWindows.isEmpty)
    }

    @Test func aModalLoopEndsForItsWindow() {
        let run = ApplicationRun()
        #expect(!run.quitModalLoop(for: 1))
        run.beginModalLoop(for: 1)
        run.beginModalLoop(for: 2)
        #expect(!run.shouldQuitModalLoop(for: 1) && !run.shouldQuitModalLoop(for: 2))
        #expect(run.quitModalLoop(for: 2))
        #expect(run.shouldQuitModalLoop(for: 2) && !run.shouldQuitModalLoop(for: 1))
        run.endModalLoop(for: 2)
        #expect(!run.quitModalLoop(for: 2) && run.quitModalLoop(for: 1) && run.shouldQuitModalLoop(for: 1))
        run.endModalLoop(for: 1)
        // A window with no loop has nothing to keep running.
        #expect(run.shouldQuitModalLoop(for: 1))
    }

    @Test func theUsersInput() {
        let run = ApplicationRun()
        #expect(run.coalescesMouse && run.lastUserEventTime == 0)
        run.coalescesMouse = false
        #expect(!run.coalescesMouse)
        run.noteArrival(of: EventType(eventClass: "appl", kind: 1), at: 5)
        #expect(run.lastUserEventTime == 0)
        run.noteArrival(of: EventType(eventClass: "mous", kind: 1), at: 6)
        run.noteArrival(of: EventType(eventClass: "cmds", kind: 1), at: 7)
        #expect(run.lastUserEventTime == 6)
        var told: [Double] = []
        run.observeUserInput(id: 3) { told.append($0) }
        run.noteArrival(of: EventType(eventClass: "keyb", kind: 1), at: 8)
        run.noteArrival(of: EventType(eventClass: "appl", kind: 1), at: 9)
        #expect(run.lastUserEventTime == 8 && told == [8])
        run.observeUserInput(id: 3, nil)
        run.noteArrival(of: EventType(eventClass: "mous", kind: 2), at: 10)
        #expect(run.lastUserEventTime == 10 && told == [8])
    }

    @Test func theQuitCommand() {
        var command = [UInt8](repeating: 0, count: 14)
        withUnsafeBytes(of: CommandEvent.quit) { command.replaceSubrange(4 ..< 8, with: $0) }
        let event = CommandEvent.make(command: command, time: 1)
        #expect(CommandEvent.commandID(of: event) == CommandEvent.quit)
        #expect(CommandEvent.commandID(of: CarbonEvent(type: CommandEvent.applicationQuit, time: 1)) == nil)
        #expect(CommandEvent.commandID(of: CommandEvent.make(command: [1, 2], time: 1)) == nil)
        #expect(EventDispatchTarget.userFocus !== EventDispatchTarget.application)
        // A menu item's command: from a menu, the command, the menu and the item.
        let record = CommandEvent.menuRecord(commandID: 0x6D63_6D64, menu: [1, 2, 3, 4], item: 2, size: 16)
        let attributes = record.withUnsafeBytes { $0.loadUnaligned(as: UInt32.self) }
        let item = record.withUnsafeBytes { $0.loadUnaligned(fromByteOffset: 12, as: UInt16.self) }
        #expect(record.count == 16 && attributes == 1 && Array(record[8 ..< 12]) == [1, 2, 3, 4] && item == 2)
        #expect(CommandEvent.commandID(of: CommandEvent.make(command: record, time: 1)) == 0x6D63_6D64)
        #expect(CommandEvent.menuRecord(commandID: 1, menu: [1, 2, 3, 4], item: 2, size: 12).count == 12)
    }
}
