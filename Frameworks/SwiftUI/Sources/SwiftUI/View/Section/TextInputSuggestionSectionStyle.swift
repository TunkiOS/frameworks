//
//  TextInputSuggestionSectionStyle.swift
//  SwiftUI
//
//  Audited for 6.5.4
//  Status: WIP

import SwiftUICore

#if os(macOS)
struct TextInputSuggestionSectionStyle: SectionStyle {
    func makeBody(configuration: Configuration) -> some View {
        // TODO: SuggestionSection and SuggestionMetrics.
        _swiftUIUnimplementedWarning()
        return EmptyView()
    }
}
#endif
