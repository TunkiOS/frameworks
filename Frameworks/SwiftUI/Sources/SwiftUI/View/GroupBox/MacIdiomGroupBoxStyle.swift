//
//  MacIdiomGroupBoxStyle.swift
//  SwiftUI
//
//  Audited for 6.5.4
//  Status: Complete
//  ID: 9FE0D7630001934EE287FFEB520F6F19 (SwiftUI)

#if os(macOS)
@_spi(ForSwiftUIOnly)
import SwiftUICore

// MARK: - Const Value

private let approximateCornerRadius: CGFloat = 5.0
private let horizontalLabelInset: CGFloat = 10.0
private let verticalLabelInset: CGFloat = 3.0
private let contentToBackgroundInset: CGFloat = 5.0

// MARK: - MacIdiomGroupBoxStyle

struct MacIdiomGroupBoxStyle: GroupBoxStyle {
    @Environment(\.disableGroupBoxPadding)
    private var disablePadding

    @Environment(\.disableGroupBoxBackground)
    private var disableBackground

    func makeBody(configuration: Configuration) -> some View {
        VStack(alignment: .leading, spacing: verticalLabelInset) {
            configuration.label
                .font(.subheadline)
                .padding(.leading, horizontalLabelInset)
            StaticIf(in: GroupedFormStyleContext()) {
                makeContent(configuration.content, borderWidth: 0)
            } else: {
                makeContent(configuration.content, borderWidth: 1)
            }
        }
        .spacing(Spacing())
    }

    private func makeContent<Content: View>(_ content: Content, borderWidth: CGFloat) -> some View {
        let shape = RoundedRectangle(cornerRadius: approximateCornerRadius, style: .continuous)
        return VStack { content }
            .styleContext(.container, in: NoStyleContext())
            .styleContext(.container, in: WindowRootContext())
            .padding(disablePadding ? 0 : contentToBackgroundInset - borderWidth)
            .clipShape(ContainerRelativeShape())
            .padding(borderWidth)
            .containerShape(shape)
            .environment(\.groupBoxCornerRadius, approximateCornerRadius)
            .background {
                if !disableBackground {
                    GroupBoxBackground()
                }
            }
            .overlay {
                if !disableBackground {
                    GroupBoxStroke()
                }
            }
    }
}

private typealias GroupBoxBackground = EmptyView
private typealias GroupBoxStroke = EmptyView

// MARK: - EnvironmentValues

struct DisableGroupBoxBackground: EnvironmentKey {
    static let defaultValue = false
}

extension EnvironmentValues {
    var disableGroupBoxBackground: Bool {
        get { self[DisableGroupBoxBackground.self] }
        set { self[DisableGroupBoxBackground.self] = newValue }
    }

    private struct GroupBoxCornerRadiusKey: EnvironmentKey {
        static let defaultValue: CGFloat = 0
    }

    var groupBoxCornerRadius: CGFloat {
        get { self[GroupBoxCornerRadiusKey.self] }
        set { self[GroupBoxCornerRadiusKey.self] = newValue }
    }
}

#endif
