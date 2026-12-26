import Testing
@testable import CarbonCorePrivate

// The Thread Manager's turns, and what Multiprocessing Services' tasks wait for, from their references.

@Suite struct CooperativeScheduleTests {

    private var schedule = CooperativeSchedule(first: 1)

    init() {
        schedule.add(2, stopped: false)
        schedule.add(3, stopped: true)
        schedule.add(4, stopped: false)
    }

    @Test mutating func turns() {
        check(schedule.next() == 2)
        schedule.run(2)
        check(schedule.current == 2 && schedule.phase(of: 2) == .running && schedule.phase(of: 1) == .ready)
        // The stopped one is passed over.
        check(schedule.next() == 4 && schedule.next(suggested: 1) == 1 && schedule.next(suggested: 3) == 4)
        schedule.set(3, stopped: false)
        check(schedule.next() == 3)
        schedule.remove(3)
        check(schedule.phase(of: 3) == nil)
    }

    @Test mutating func criticalSections() {
        check(!schedule.endCritical())
        schedule.beginCritical()
        check(schedule.criticalDepth == 1 && schedule.endCritical() && schedule.criticalDepth == 0)
    }
}

@Suite struct TaskObjectsTests {

    @Test func queues() {
        let queue = TaskQueue()
        queue.post(TaskMessage(1, 2, 3))
        queue.post(TaskMessage(4, 5, 6))
        #expect(queue.take() == TaskMessage(1, 2, 3) && queue.take()?.first == 4 && queue.take() == nil)
    }

    @Test func semaphores() throws {
        let semaphore = try #require(TaskSemaphore(most: 2, count: 1))
        #expect(semaphore.take() && !semaphore.take())
        #expect(semaphore.signal() == 0 && semaphore.signal() == 0 && semaphore.signal() == TaskStatus.insufficient)
    }

    @Test func events() {
        let event = TaskEvent()
        #expect(event.take() == nil)
        event.set(1)
        event.set(4)
        #expect(event.take() == 5 && event.take() == nil)
    }

    @Test func regions() {
        let region = TaskRegion()
        #expect(region.enter(1) && region.enter(1) && !region.enter(2))
        #expect(region.exit(2) != 0 && region.exit(1) == 0 && !region.enter(2) && region.exit(1) == 0 && region.enter(2))
    }

    @Test func notifications() {
        let notification = TaskNotification(), queue = TaskQueue(), event = TaskEvent()
        #expect(notification.attach(queue, TaskMessage(1, 2, 3)) && notification.attach(event, TaskMessage(8, 0, 0)))
        #expect(notification.cause().count == 2)
        #expect(queue.take() == TaskMessage(1, 2, 3) && event.take() == 8)
    }
}
