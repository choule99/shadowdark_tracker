import Foundation

public struct Money: Codable, Equatable, Sendable {
    public var gp: Int
    public var sp: Int
    public var cp: Int

    public init(gp: Int = 0, sp: Int = 0, cp: Int = 0) {
        self.gp = gp
        self.sp = sp
        self.cp = cp
    }

    public var totalCoins: Int {
        gp + sp + cp
    }

    public var slots: Int {
        totalCoins / 100
    }
}
