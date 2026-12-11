import SwiftUI

// MARK: - NOOP visual foundation
//
// These tokens describe the visual treatment used by NOOP's existing views. They deliberately
// contain no navigation, state, or domain semantics: screens keep their current hierarchy and data
// bindings, while cards, gauges, typography, and chrome share one maintainable source of truth.

public enum NoopVisualStyle {
    // Neutral, low-chroma surfaces: an off-black canvas (never #000) with each layer a small, even
    // step lighter, and the Apple grouped-list canvas in light. Depth comes from the step between
    // layers and a hairline, not from gradients or shadows. Text tokens clear 4.5:1 on `surface`.
    public static let canvas = Color(light: "#F2F2F7", dark: "#0F1013")
    public static let surface = Color(light: "#FFFFFF", dark: "#181A1F")
    public static let surfaceTop = Color(light: "#FFFFFF", dark: "#1D1F25")
    public static let surfaceBottom = Color(light: "#FFFFFF", dark: "#181A1F")
    public static let inset = Color(light: "#E9E9EF", dark: "#121317")

    public static let border = Color(light: "#E1E2E8", dark: "#262830")
    public static let borderHighlight = Color(light: "#FFFFFF", dark: "#2F323B")
    public static let divider = Color(light: "#E6E7EC", dark: "#25272E")

    public static let primaryText = Color(light: "#111214", dark: "#F5F6F8")
    public static let secondaryText = Color(light: "#5B5F69", dark: "#A9ADB7")
    public static let tertiaryText = Color(light: "#70747E", dark: "#858996")

    public static let mint = Color(light: "#149A78", dark: "#69DDB8")
    public static let mintDeep = Color(light: "#0D765C", dark: "#13A982")
    public static let mintGlow = Color(light: "#38C99E", dark: "#54E6BD")

    public static let cardRadius: CGFloat = 20
    public static let compactRadius: CGFloat = 16
    public static let pillRadius: CGFloat = 999
    public static let pagePadding: CGFloat = 16
    public static let cardPadding: CGFloat = 16
    public static let itemGap: CGFloat = 12
    public static let sectionGap: CGFloat = 26
}

/// Shared card/panel treatment: a flat fill and a hairline, identical on every platform and in the
/// Android twin (`frostedCardSurface`). `tint` is a faint rim colour so metric identity never turns the
/// whole card into a coloured tile. Only an `elevated` card (a sheet, a floating control) casts a soft
/// shadow; resting cards separate by the step from the canvas and the hairline alone.
public struct NoopPanelSurface: View {
    public var tint: Color?
    public var cornerRadius: CGFloat
    public var elevated: Bool
    public var surfaceOpacity: Double

    public init(
        tint: Color? = nil,
        cornerRadius: CGFloat = NoopVisualStyle.cardRadius,
        elevated: Bool = false,
        surfaceOpacity: Double = 1
    ) {
        self.tint = tint
        self.cornerRadius = cornerRadius
        self.elevated = elevated
        self.surfaceOpacity = surfaceOpacity
    }

    public var body: some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        // Resting cards carry no shadow modifier at all: scrolling stacks hold many panels, and a
        // clear shadow still costs an offscreen pass.
        let base = shape
            .fill(elevated ? NoopVisualStyle.surfaceTop : NoopVisualStyle.surface)
            .overlay(shape.strokeBorder(tint?.opacity(0.14) ?? NoopVisualStyle.border, lineWidth: 0.8))
        if elevated {
            base.shadow(color: .black.opacity(0.16), radius: 16, x: 0, y: 8).opacity(surfaceOpacity)
        } else {
            base.opacity(surfaceOpacity)
        }
    }
}

/// Shared edge-to-edge chrome for sheet and split-view headers. Unlike a card it has no
/// rounded outline or elevation, but it uses the same top-lit surface ramp and divider token.
public struct NoopChromeSurface: View {
    public init() {}

    public var body: some View {
        LinearGradient(
            colors: [NoopVisualStyle.surfaceTop, NoopVisualStyle.surfaceBottom],
            startPoint: .top,
            endPoint: .bottom
        )
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(NoopVisualStyle.divider)
                .frame(height: 0.5)
        }
    }
}

public extension View {
    func noopPanel(
        tint: Color? = nil,
        cornerRadius: CGFloat = NoopVisualStyle.cardRadius,
        elevated: Bool = false,
        surfaceOpacity: Double = 1
    ) -> some View {
        background {
            NoopPanelSurface(
                tint: tint,
                cornerRadius: cornerRadius,
                elevated: elevated,
                surfaceOpacity: surfaceOpacity
            )
        }
    }
}
