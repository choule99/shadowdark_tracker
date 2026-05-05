import Foundation

public enum DiceRoller {
    public static func rollD20(modifier: Int, mode: RollMode = .normal) -> (values: [Int], total: Int, isNat20: Bool, isNat1: Bool) {
        switch mode {
            case .normal:
                let roll = Int.random(in: 1 ... 20)
                return ([roll], roll + modifier, roll == 20, roll == 1)
            case .advantage:
                let a = Int.random(in: 1 ... 20)
                let b = Int.random(in: 1 ... 20)
                let best = max(a, b)
                return ([a, b], best + modifier, best == 20, best == 1)
            case .disadvantage:
                let a = Int.random(in: 1 ... 20)
                let b = Int.random(in: 1 ... 20)
                let worst = min(a, b)
                return ([a, b], worst + modifier, worst == 20, worst == 1)
        }
    }

    public static func roll(_ expression: DiceExpression) -> (values: [Int], total: Int) {
        guard !expression.isEmpty, expression.sides > 0 else {
            return ([], expression.modifier)
        }
        var values: [Int] = []
        for _ in 0 ..< expression.count {
            values.append(Int.random(in: 1 ... expression.sides))
        }
        let total = values.reduce(0, +) + expression.modifier
        return (values, max(total, 0))
    }

    public static func rollInitiative(dexModifier: Int) -> (values: [Int], total: Int) {
        let roll = Int.random(in: 1 ... 20)
        return ([roll], roll + dexModifier)
    }
}
