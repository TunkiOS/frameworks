extension Registry {
    /// Whether an entry is what a matching dictionary describes. All of the keys known here have to agree, and others don't count.
    public func matches(_ entry: RegistryEntry, _ query: [String: RegistryValue]) -> Bool {
        query.allSatisfy { key, wanted in
            switch key {
            // A class or an identifier of the wrong type is as good as none.
            case "IOProviderClass": wanted.string.map(entry.conforms) ?? true
            case "IORegistryEntryID": wanted.integer.map { UInt64(bitPattern: $0) == entry.identifier } ?? true
            case "IONameMatch": wanted.alternatives.contains { $0.string == entry.name }
            case "BSD Name": wanted.string != nil && entry.properties[key] == wanted
            case "IOLocationMatch": wanted.string != nil && wanted.string == entry.location
            case "IOPathMatch": wanted.string.flatMap(self.entry(at:)) === entry
            case "IOPropertyExistsMatch": wanted.alternatives.contains { $0.string.map { entry.properties[$0] != nil } ?? false }
            case "IOPropertyMatch":
                wanted.alternatives.contains { $0.dictionary.map { $0.allSatisfy { entry.properties[$0.key] == $0.value } } ?? false }
            case "IOParentMatch":
                wanted.dictionary.map { query in entry.ancestors.contains { $0.isService && matches($0, query) } } ?? false
            default: true
            }
        }
    }
}
