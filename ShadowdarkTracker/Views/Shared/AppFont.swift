import SwiftUI

enum AppFont {
    // Core sizes
    static let title = Font.system(size: 24, weight: .bold)
    static let title2 = Font.system(size: 20, weight: .bold)
    static let heading = Font.system(size: 18, weight: .semibold)
    static let toolbarButton = Font.system(size: 22)
    static let body = Font.system(size: 16)
    static let bodyBold = Font.system(size: 16, weight: .bold)
    static let label = Font.system(size: 14)
    static let labelBold = Font.system(size: 14, weight: .semibold)
    static let small = Font.system(size: 13)
    static let smallBold = Font.system(size: 13, weight: .semibold)

    // Monospaced variants
    static let mono = Font.system(size: 16, weight: .regular, design: .monospaced)
    static let monoSmall = Font.system(size: 14, weight: .regular, design: .monospaced)
    static let monoBold = Font.system(size: 16, weight: .bold, design: .monospaced)
}
