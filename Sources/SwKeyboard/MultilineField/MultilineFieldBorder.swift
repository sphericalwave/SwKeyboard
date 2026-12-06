import SwiftUI

public extension View {
    /// House style for multi-line text (notes, setup, reflections, messages):
    /// a rounded rect in `color` around the field, so the area you can type
    /// in stays visible as it grows.
    func multilineFieldBorder(_ color: Color = .secondary) -> some View {
        textFieldStyle(.plain)
            .padding(.horizontal, 8)
            .padding(.vertical, 6)
            .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(color, lineWidth: 1))
    }

    /// The whole house multi-line field on a `TextField(axis: .vertical)`:
    /// grows with `text` from `minLines` (to `maxLines`, or no cap), Return
    /// adds a line, bordered. Apply `.focused` etc. to the result as usual.
    func multilineField(_ text: String, minLines: Int = 1, maxLines: Int? = nil,
                        border: Color? = .secondary) -> some View {
        growsWithText(text, minLines: minLines, maxLines: maxLines)
            .returnAddsLine()
            .modifier(OptionalMultilineBorder(color: border))
    }
}

private struct OptionalMultilineBorder: ViewModifier {
    let color: Color?

    func body(content: Content) -> some View {
        if let color {
            content.multilineFieldBorder(color)
        } else {
            content
        }
    }
}
