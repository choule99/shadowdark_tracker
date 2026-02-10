import SwiftUI
import ShadowdarkKit

struct DiceExpressionField: View {
    let label: String
    @Binding var expression: DiceExpression

    @State private var text: String = ""

    var body: some View {
        HStack {
            Text(label)
                .font(AppFont.label)
                .frame(width: 80, alignment: .leading)
            TextField("e.g. 2d6+3", text: $text)
                .textFieldStyle(.roundedBorder)
                .font(AppFont.mono)
                .frame(width: 100)
                .onChange(of: text) { _, newValue in
                    if let parsed = DiceParser.parse(newValue) {
                        expression = parsed
                    }
                }
                .onAppear {
                    text = expression.description
                }
        }
    }
}
