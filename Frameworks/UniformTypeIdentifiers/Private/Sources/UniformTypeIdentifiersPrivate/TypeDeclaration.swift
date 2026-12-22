extension TypeRecord {
    /// A type as a bundle's information property list declares it, or nil without an identifier.
    public init?(declaration: [String: Any]) {
        guard let identifier = declaration["UTTypeIdentifier"] as? String, TypeDatabase.isValid(identifier) else { return nil }
        /// A list, which a declaration may write as one string.
        func strings(_ value: Any?) -> [String] { value as? [String] ?? (value as? String).map { [$0] } ?? [] }
        let specification = declaration["UTTypeTagSpecification"] as? [String: Any] ?? [:]
        self.init(identifier: identifier, conformsTo: strings(declaration["UTTypeConformsTo"]),
                  tags: specification.mapValues(strings).filter { !$0.value.isEmpty },
                  description: declaration["UTTypeDescription"] as? String,
                  version: declaration["UTTypeVersion"] as? Int ?? (declaration["UTTypeVersion"] as? String).flatMap { Int($0) },
                  referenceURL: declaration["UTTypeReferenceURL"] as? String)
    }

    /// The types a bundle's information property list declares, its own before those of others.
    public static func declarations(in information: [String: Any]) -> [TypeRecord] {
        ["UTExportedTypeDeclarations", "UTImportedTypeDeclarations"]
            .flatMap { information[$0] as? [[String: Any]] ?? [] }
            .compactMap(TypeRecord.init(declaration:))
    }
}
