import SwiftUI

struct HPBar: View {
    let current: Int
    let max: Int

    private var fraction: Double {
        guard max > 0 else {
            return 0
        }
        return Double(current) / Double(max)
    }

    private var color: Color {
        if fraction > 0.5 {
            return .green
        }
        if fraction > 0.25 {
            return .orange
        }
        return .red
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("\(current)/\(max) HP")
                .font(AppFont.mono)
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 3)
                        .fill(.quaternary)
                    RoundedRectangle(cornerRadius: 3)
                        .fill(color)
                        .frame(width: geo.size.width * fraction)
                }
            }
            .frame(height: 10)
        }
    }
}
