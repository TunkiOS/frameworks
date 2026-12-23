/// The full name of a Bonjour service, as DNS writes it: the spaces and other special characters of its first label are escaped.
public func fullServiceName(_ name: String, type: String, domain: String) -> String {
    let label = name.unicodeScalars.reduce(into: "") { text, character in
        switch character {
        case ".", "\\":
            text += "\\" + String(character)
        case _ where character.value <= 32 || character.value == 127:
            let digits = String(character.value)
            text += "\\" + String(repeating: "0", count: 3 - digits.count) + digits
        default:
            text.unicodeScalars.append(character)
        }
    }
    return [label[...], trimmed(type), trimmed(domain)].filter { !$0.isEmpty }.joined(separator: ".") + "."
}

private func trimmed(_ name: String) -> Substring {
    var name = name[...]
    while name.hasSuffix(".") { name.removeLast() }
    while name.hasPrefix(".") { name.removeFirst() }
    return name
}
