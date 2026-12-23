//
//  QuartzCoreNonDarwinShims.swift
//  SwiftUICore

#if !canImport(QuartzCore)
package import QuartzCore

extension CALayerContentsFormat {
    package static let A8 = CALayerContentsFormat(rawValue: "A8")
}
#endif
