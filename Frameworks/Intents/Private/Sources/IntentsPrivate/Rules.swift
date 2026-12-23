import Foundation

/// How far the handling of an intent is, with the values of INIntentHandlingStatus.
@frozen public enum HandlingStatus: Int, Sendable {
    case unspecified, ready, inProgress, success, failure, deferredToApplication, needsConfirmation

    /// The status that a response's code means. Codes begin with unspecified and ready, some then have one to continue in the
    /// app, and all go on with in progress, success, failure, failure that needs the app, and other failures up to `last`.
    ///
    /// QUIRK: every failure after the one that needs the app is a failure, and an unknown code is unspecified. Observed on
    /// macOS 27.0 with the codes from 0 to 9 of seven responses; the test is "statuses" in IntentsTests.swift.
    public init(code: Int, continuesInApp: Bool, last: Int) {
        guard code >= 0, code <= last else {
            self = .unspecified
            return
        }
        if continuesInApp, code == 2 {
            self = .deferredToApplication
            return
        }
        self = HandlingStatus(rawValue: continuesInApp && code > 2 ? code - 1 : code).flatMap { $0 == .needsConfirmation ? nil : $0 } ?? .failure
    }
}

/// What to call people.
public enum PersonName {
    /// The name to show, or else the one made of its parts, or else the address, or else nothing.
    ///
    /// QUIRK: the address stands for the name. Observed on macOS 27.0; the test is "people" in Tests/main.swift.
    public static func shown(_ name: String?, components: String?, handle: String?) -> String {
        [name, components, handle].lazy.compactMap { $0 }.first { !$0.isEmpty } ?? ""
    }
}

/// The formats of texts that are localized later, whose arguments are all objects.
public enum DeferredFormat {
    /// The pieces of a format: text, or the place of an argument from 0.
    private enum Piece { case text(String), argument(Int, String) }

    private static func pieces(_ format: String) -> [Piece] {
        var pieces: [Piece] = [], text = "", next = 0
        var rest = Substring(format)
        while let character = rest.popFirst() {
            guard character == "%" else {
                text.append(character)
                continue
            }
            if rest.first == "%" {
                rest.removeFirst()
                text.append("%")
                continue
            }
            let digits = rest.prefix { $0.isASCII && $0.isNumber }
            let after = rest.dropFirst(digits.count)
            if rest.first == "@" {
                rest.removeFirst()
                pieces += [.text(text), .argument(next, "%@")]
                next += 1
                text = ""
            } else if after.hasPrefix("$@"), let place = Int(digits), place > 0 {
                rest = after.dropFirst(2)
                pieces += [.text(text), .argument(place - 1, "%\(place)$@")]
                text = ""
            } else {
                text.append("%")
            }
        }
        return pieces + [.text(text)]
    }

    /// How many arguments a format reads.
    public static func count(_ format: String) -> Int {
        pieces(format).reduce(0) { count, piece in if case .argument(let index, _) = piece { max(count, index + 1) } else { count } }
    }

    /// The text with its arguments in their places.
    public static func text(_ format: String, _ arguments: [String]) -> String {
        pieces(format).map { piece in
            switch piece {
            case .text(let text): text
            case .argument(let index, let place): index < arguments.count ? arguments[index] : place
            }
        }.joined()
    }
}
