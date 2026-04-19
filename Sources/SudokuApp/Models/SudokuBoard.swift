import Foundation

struct SudokuBoard {
    var solution: [Int]
    var givens:   [Bool]
    var cells:    [Int]
    var notes:    [[Set<Int>]]

    init(solution: [Int], givenIndices: Set<Int>) {
        self.solution = solution
        self.givens   = (0..<81).map { givenIndices.contains($0) }
        self.cells    = (0..<81).map { givenIndices.contains($0) ? solution[$0] : 0 }
        self.notes    = Array(repeating: Set<Int>(), count: 81)
    }

    // MARK: - Coordinate helpers

    static func index(_ row: Int, _ col: Int) -> Int { row * 9 + col }
    static func row(of i: Int) -> Int { i / 9 }
    static func col(of i: Int) -> Int { i % 9 }
    static func box(of i: Int) -> Int { (i / 9 / 3) * 3 + (i % 9 / 3) }

    static func peers(of index: Int) -> Set<Int> {
        let r = row(of: index)
        let c = col(of: index)
        let b = box(of: index)
        var result = Set<Int>()
        for i in 0..<81 where i != index {
            if row(of: i) == r || col(of: i) == c || box(of: i) == b {
                result.insert(i)
            }
        }
        return result
    }

    // Pre-computed peer cache for performance
    static let peerCache: [Set<Int>] = (0..<81).map { peers(of: $0) }

    // MARK: - Validation

    func isCorrect(at index: Int) -> Bool {
        cells[index] == 0 || cells[index] == solution[index]
    }

    var isComplete: Bool { cells == solution }
}
