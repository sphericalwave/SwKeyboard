//
//  GrowingTextEditor.swift
//  SwKeyboard
//
//  Multiline text input that grows with its content — the supported
//  replacement for the `TextEditor(...).scrollDisabled(true)` + hidden
//  mirror-`Text` hack (which broke caret tracking inside Forms: after a
//  long paste the insertion point ended up under the keyboard).
//
//  Built on `TextField(axis: .vertical)`, so the containing Form/ScrollView
//  scrolls to follow the caret natively.
//

import SwiftUI

public struct GrowingTextEditor: View {
    @Binding private var text: String
    private let prompt: String
    private let minLines: Int
    private let maxLines: Int?
    private let border: Color?
    @FocusState private var isFocused: Bool

    /// The house multi-line editor (same as exoCortex's note fields).
    /// - Parameter minLines: the field never renders shorter than this.
    /// - Parameter maxLines: past this it scrolls; nil (default) grows without
    ///   limit, so long text is never cut off.
    /// - Parameter border: stroke colour of the rounded house border
    ///   (`.secondary` by default); nil for a bare field.
    public init(text: Binding<String>,
                prompt: String = "",
                minLines: Int = 1,
                maxLines: Int? = nil,
                border: Color? = .secondary) {
        self._text = text
        self.prompt = prompt
        self.minLines = minLines
        self.maxLines = maxLines
        self.border = border
    }

    /// Legacy range-based initializer. The upper bound is ignored — capping the
    /// line limit truncated long text instead of scrolling it.
    @available(*, deprecated, message: "Use minLines: instead; the upper bound is ignored.")
    public init(text: Binding<String>,
                prompt: String = "",
                lines: ClosedRange<Int>) {
        self.init(text: text, prompt: prompt, minLines: lines.lowerBound)
    }

    public var body: some View {
        // A Mac Form draws a TextField's title as a label beside the field, so
        // the prompt goes in as a real prompt and the label stays hidden.
        TextField(prompt, text: $text, prompt: Text(prompt), axis: .vertical)
            .labelsHidden()
            .multilineTextAlignment(.leading)
            .focused($isFocused)
            // While empty, tall enough for the whole prompt.
            .multilineField(text.isEmpty ? prompt : text, minLines: minLines, maxLines: maxLines, border: border)
            // Tapping the border's padding focuses the field too.
            .contentShape(Rectangle())
            .onTapGesture { isFocused = true }
    }
}

#if DEBUG
#Preview("GrowingTextEditor") {
    Form {
        GrowingTextEditor(
            text: .constant("A few lines of sample notes.\nThe field grows to hug its content."),
            prompt: "Notes"
        )
    }
}
#endif
