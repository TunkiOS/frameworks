// URLSessionWebSocketTask's Swift API: a message as an enumeration, and
// sending and receiving one.

@available(macOS 10.15, iOS 13.0, watchOS 6.0, tvOS 13.0, *)
extension URLSessionWebSocketTask {
    /// What is sent and received: bytes, or text.
    public enum Message: Sendable {
        /// Bytes, sent as a binary message.
        case data(Data)
        /// Text, sent as UTF-8 in a text message.
        case string(String)

        fileprivate var object: __NSURLSessionWebSocketMessage {
            switch self {
            case .data(let data): __NSURLSessionWebSocketMessage(data: data)
            case .string(let string): __NSURLSessionWebSocketMessage(string: string)
            }
        }

        fileprivate init?(_ object: __NSURLSessionWebSocketMessage) {
            if let string = object.string {
                self = .string(string)
            } else if let data = object.data {
                self = .data(data)
            } else {
                return nil
            }
        }
    }

    /// Sends a message. The handler gets the error if it wasn't written, and
    /// nil if it was.
    @preconcurrency
    public func send(_ message: Message, completionHandler: @escaping @Sendable ((any Error)?) -> Void) {
        __send(message.object, completionHandler: completionHandler)
    }

    /// Waits for the next message, once. The handler gets it, or why there is
    /// none.
    @preconcurrency
    public func receive(completionHandler: @escaping @Sendable (Result<Message, any Error>) -> Void) {
        __receiveMessage { object, error in
            if let message = object.flatMap({ Message($0) }) {
                completionHandler(.success(message))
            } else {
                completionHandler(.failure(error ?? URLError(.badServerResponse)))
            }
        }
    }

    /// Sends a message, and returns when it is written.
    @_alwaysEmitIntoClient
    public func send(_ message: Message) async throws {
        try await withCheckedThrowingContinuation { (written: CheckedContinuation<Void, any Error>) in
            send(message) { error in
                if let error { written.resume(throwing: error) } else { written.resume() }
            }
        }
    }

    /// The next message.
    @_alwaysEmitIntoClient
    public func receive() async throws -> Message {
        try await withCheckedThrowingContinuation { received in
            receive { received.resume(with: $0) }
        }
    }
}
