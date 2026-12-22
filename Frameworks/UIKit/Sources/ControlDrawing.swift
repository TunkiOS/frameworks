import UIKitPrivate
import Foundation
import CoreGraphics

/// Shapes and colors the controls draw themselves with.
enum ControlDrawing {
    /// The tint a control uses when none is set.
    static var accent: UIColor { UIColor.systemBlue }
    /// The color of an unfilled track.
    static var track: UIColor { UIColor(red: 120 / 255, green: 120 / 255, blue: 128 / 255, alpha: 0.2) }
    /// A knob's color.
    static var knob: UIColor { UIColor.white }
    /// The color of secondary marks, such as a spinner's spokes.
    static var secondary: UIColor { UIColor(red: 60 / 255, green: 60 / 255, blue: 67 / 255, alpha: 0.6) }

    /// Fills a rounded rectangle in the current context.
    static func fill(_ rect: CGRect, radius: CGFloat, color: UIColor, in ctx: CGContext) {
        guard rect.width > 0, rect.height > 0 else { return }
        let r = min(radius, rect.width / 2, rect.height / 2)
        ctx.setFillColor(color.cgColor)
        ctx.addPath(CGPath(roundedRect: rect, cornerWidth: r, cornerHeight: r, transform: nil))
        ctx.fillPath()
    }

    /// Fills a circle in the current context.
    static func fillCircle(_ rect: CGRect, color: UIColor, in ctx: CGContext) {
        ctx.setFillColor(color.cgColor)
        ctx.fillEllipse(in: rect)
    }

    /// Draws the lines of a plus or minus sign centered at a point.
    static func sign(plus: Bool, at center: CGPoint, size: CGFloat, color: UIColor, in ctx: CGContext) {
        ctx.setStrokeColor(color.cgColor)
        ctx.setLineWidth(1.5)
        ctx.move(to: CGPoint(x: center.x - size / 2, y: center.y))
        ctx.addLine(to: CGPoint(x: center.x + size / 2, y: center.y))
        if plus {
            ctx.move(to: CGPoint(x: center.x, y: center.y - size / 2))
            ctx.addLine(to: CGPoint(x: center.x, y: center.y + size / 2))
        }
        ctx.strokePath()
    }

    /// A color dimmed for a disabled control.
    static func dimmed(_ color: UIColor, enabled: Bool) -> UIColor {
        enabled ? color : color.withAlphaComponent(0.4)
    }
}

extension Box {
    /// The same rectangle in Core Graphics' type.
    init(_ rect: CGRect) {
        self.init(x: Double(rect.minX), y: Double(rect.minY), width: Double(rect.width), height: Double(rect.height))
    }

    /// The rectangle in Core Graphics' type.
    var cgRect: CGRect { CGRect(x: x, y: y, width: width, height: height) }
}
