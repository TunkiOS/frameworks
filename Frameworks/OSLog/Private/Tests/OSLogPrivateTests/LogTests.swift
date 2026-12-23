import Testing
@testable import OSLogPrivate

private struct Messages: LogSource {
    var records: [LogRecord]
    var kept: Range<Int>
    func record(_ number: Int) -> LogRecord? { records.indices.contains(number) ? records[number] : nil }
}

private func messages(_ times: [Double]) -> Messages {
    Messages(records: times.map { LogRecord(time: $0, level: .notice, text: "\($0)") }, kept: 0..<times.count)
}

private func read(_ cursor: LogCursor) -> [Double] {
    var cursor = cursor
    var times: [Double] = []
    while let record = cursor.next() { times.append(record.time) }
    return times
}

@Suite struct CursorTests {
    @Test func messagesComeInOrder() {
        #expect(read(LogCursor(source: messages([1, 2, 3]))) == [1, 2, 3])
        #expect(read(LogCursor(source: messages([1, 2, 3]), reversed: true)) == [3, 2, 1])
        #expect(read(LogCursor(source: messages([]))).isEmpty)
    }

    @Test func aPositionIsWhereReadingStarts() {
        #expect(read(LogCursor(source: messages([1, 2, 3]), from: 2)) == [2, 3])
        #expect(read(LogCursor(source: messages([1, 2, 3]), from: 2, reversed: true)) == [2, 1])
        #expect(read(LogCursor(source: messages([1, 2, 3]), from: 9)).isEmpty)
    }

    @Test func droppedAndUnmatchedMessagesAreSkipped() {
        let source = Messages(records: [LogRecord(time: 1), LogRecord(time: 2)], kept: 0..<4)
        #expect(read(LogCursor(source: source)) == [1, 2])
        #expect(read(LogCursor(source: messages([1, 2, 3]), where: { $0.time != 2 })) == [1, 3])
    }

    @Test func theEndIsTheNewestMessage() {
        #expect(messages([1, 5]).end == 5)
        #expect(messages([]).end == nil)
        #expect(Messages(records: [LogRecord(time: 3)], kept: 0..<5).end == 3)
    }
}

/// Expected pieces were read from OSLogStore on macOS 27.
@Suite struct ComponentTests {
    @Test func aPlainMessageIsOnePiece() {
        #expect(MessageComponent.components(format: "plain", arguments: []) == [MessageComponent(text: "plain")])
        #expect(MessageComponent.components(format: "", arguments: []) == [MessageComponent(text: "")])
    }

    @Test func eachPlaceholderEndsAPiece() {
        #expect(MessageComponent.components(format: "%x %llu %.2f %5d|", arguments: [.unsigned(255), .unsigned(.max), .double(2.345), .signed(42)]) == [
            MessageComponent(text: "", placeholder: "%x", argument: .unsigned(255)),
            MessageComponent(text: " ", placeholder: "%llu", argument: .unsigned(.max)),
            MessageComponent(text: " ", placeholder: "%.2f", argument: .double(2.345)),
            MessageComponent(text: " ", placeholder: "%5d", argument: .signed(42)),
            MessageComponent(text: "|"),
        ])
    }

    @Test func optionsAndEscapedPercents() {
        #expect(MessageComponent.components(format: "p %s %{private}d %{public}@ %%", arguments: [.string("a"), .none, .string("o")]) == [
            MessageComponent(text: "p ", placeholder: "%s", argument: .string("a")),
            MessageComponent(text: " ", placeholder: "%{private}d"),
            MessageComponent(text: " ", placeholder: "%{public}@", argument: .string("o")),
            MessageComponent(text: " %%"),
        ])
        #expect(MessageComponent.components(format: "%{public,uuid_t}.16P", arguments: [.data([1])]).first?.placeholder == "%{public,uuid_t}.16P")
        #expect(MessageComponent.components(format: "%{public}.*P", arguments: []).map(\.placeholder) == ["%{public}.*P", ""])
    }

    @Test func anUnfinishedPlaceholderIsText() {
        #expect(MessageComponent.components(format: "50%", arguments: []) == [MessageComponent(text: "50%")])
        #expect(MessageComponent.components(format: "a %{public", arguments: []) == [MessageComponent(text: "a %{public")])
    }
}

@Suite struct LevelTests {
    @Test(arguments: [(0, 3, "default"), (1, 2, "info"), (2, 1, "debug"), (16, 4, "error"), (17, 5, "fault"), (9, 0, "")] as [(UInt8, Int, String)])
    func levels(type: UInt8, level: Int, name: String) {
        #expect(LogLevel(logType: type).rawValue == level)
        #expect(LogLevel(logType: type).predicateName == name)
    }
}
