import Foundation

enum SudokuGenerator {

    // MARK: - Public API

    static func generate(difficulty: Difficulty) -> SudokuBoard {
        let solution    = generateSolution()
        let givenCount  = difficulty.givenCount
        let givenIndices = removeClues(from: solution, keeping: givenCount)
        return SudokuBoard(solution: solution, givenIndices: givenIndices)
    }

    // MARK: - Phase 1: Complete board via backtracking

    private static func generateSolution() -> [Int] {
        var board = [Int](repeating: 0, count: 81)
        _ = fill(&board, at: 0)
        return board
    }

    private static func fill(_ board: inout [Int], at index: Int) -> Bool {
        if index == 81 { return true }
        let candidates = [1, 2, 3, 4, 5, 6, 7, 8, 9].shuffled()
        for digit in candidates {
            if canPlace(board, digit: digit, at: index) {
                board[index] = digit
                if fill(&board, at: index + 1) { return true }
                board[index] = 0
            }
        }
        return false
    }

    private static func canPlace(_ board: [Int], digit: Int, at index: Int) -> Bool {
        let r = index / 9
        let c = index % 9
        let boxRow = (r / 3) * 3
        let boxCol = (c / 3) * 3

        for i in 0..<9 {
            if board[r * 9 + i] == digit { return false }
            if board[i * 9 + c] == digit { return false }
            let br = boxRow + i / 3
            let bc = boxCol + i % 3
            if board[br * 9 + bc] == digit { return false }
        }
        return true
    }

    // MARK: - Phase 2: Remove cells preserving unique solution

    private static func removeClues(from solution: [Int], keeping givenCount: Int) -> Set<Int> {
        var givens   = Set(0..<81)
        var indices  = Array(0..<81).shuffled()
        let target   = givenCount

        for idx in indices {
            guard givens.count > target else { break }
            givens.remove(idx)

            var puzzle = makePuzzle(solution: solution, givens: givens)
            if countSolutions(&puzzle, solution: solution, limit: 2) == 1 {
                continue  // removal keeps unique solution
            } else {
                givens.insert(idx)  // restore
            }
        }

        return givens
    }

    private static func makePuzzle(solution: [Int], givens: Set<Int>) -> [Int] {
        (0..<81).map { givens.contains($0) ? solution[$0] : 0 }
    }

    // MARK: - Bounded solution counter

    private static func countSolutions(_ board: inout [Int], solution: [Int], limit: Int) -> Int {
        guard let empty = board.firstIndex(of: 0) else { return 1 }
        var count = 0
        for digit in 1...9 {
            if canPlace(board, digit: digit, at: empty) {
                board[empty] = digit
                count += countSolutions(&board, solution: solution, limit: limit)
                board[empty] = 0
                if count >= limit { return count }
            }
        }
        return count
    }
}
