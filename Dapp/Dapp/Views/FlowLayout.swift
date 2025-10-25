//
//  FlowLayout.swift
//  Dapp
//
//  A simple wrapping flow layout for SwiftUI content.
//

import SwiftUI

/// A layout that arranges subviews horizontally and wraps them onto new lines when they exceed the available width.
struct FlowLayoutLayout: Layout {
    var spacing: CGFloat

    init(spacing: CGFloat = 8) {
        self.spacing = spacing
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let maxWidth = proposal.width ?? .infinity
        var currentRowWidth: CGFloat = 0
        var currentRowHeight: CGFloat = 0
        var totalHeight: CGFloat = 0
        var maxRowWidth: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            let itemWidth = size.width
            let itemHeight = size.height

            // Wrap if needed
            if currentRowWidth > 0 && currentRowWidth + spacing + itemWidth > maxWidth {
                // finalize current row
                totalHeight += currentRowHeight + spacing
                maxRowWidth = max(maxRowWidth, currentRowWidth)
                currentRowWidth = 0
                currentRowHeight = 0
            }

            // place in current row
            if currentRowWidth == 0 {
                currentRowWidth = itemWidth
            } else {
                currentRowWidth += spacing + itemWidth
            }
            currentRowHeight = max(currentRowHeight, itemHeight)
        }

        // finalize last row
        maxRowWidth = max(maxRowWidth, currentRowWidth)
        totalHeight += currentRowHeight

        let resolvedWidth = maxWidth.isInfinite ? maxRowWidth : maxWidth
        return CGSize(width: resolvedWidth, height: totalHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let maxWidth = bounds.width
        var x: CGFloat = bounds.minX
        var y: CGFloat = bounds.minY
        var currentRowHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            let itemWidth = size.width
            let itemHeight = size.height

            // Wrap if needed
            if x > bounds.minX && x + itemWidth > bounds.minX + maxWidth {
                // move to next line
                x = bounds.minX
                y += currentRowHeight + spacing
                currentRowHeight = 0
            }

            subview.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(width: itemWidth, height: itemHeight))
            x += (x == bounds.minX ? 0 : spacing) + itemWidth
            currentRowHeight = max(currentRowHeight, itemHeight)
        }
    }
}

/// A convenience SwiftUI view that wraps its child views using a flow layout.
struct FlowLayout<Content: View>: View {
    let spacing: CGFloat
    let alignment: HorizontalAlignment
    @ViewBuilder var content: () -> Content

    init(spacing: CGFloat = 8, alignment: HorizontalAlignment = .leading, @ViewBuilder content: @escaping () -> Content) {
        self.spacing = spacing
        self.alignment = alignment
        self.content = content
    }

    var body: some View {
        FlowLayoutLayout(spacing: spacing) {
            content()
        }
        .frame(maxWidth: .infinity, alignment: Alignment(horizontal: alignment, vertical: .top))
    }
}

extension FlowLayoutLayout {
    // Convenience builder to use Layout as a View
    @ViewBuilder
    func callAsFunction<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        LayoutContainer(layout: self, content: content)
    }
}

/// A helper to host a Layout as a View while passing through content.
private struct LayoutContainer<L: Layout, Content: View>: View {
    let layout: L
    let content: Content

    init(layout: L, @ViewBuilder content: () -> Content) {
        self.layout = layout
        self.content = content()
    }

    var body: some View {
        layout {
            content
        }
    }
}
