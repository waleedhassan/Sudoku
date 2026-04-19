import SwiftUI
import Combine

@MainActor
final class GameState: ObservableObject {

    // MARK: - Published state

    @Published private(set) var board: SudokuBoard
    @Published var difficulty: Difficulty
    @Published var selectedIndex: Int? = nil
    @Published private(set) var elapsedSeconds: Int = 0
    @Published private(set) var mistakeCount: Int = 0
    @Published var isNotesMode: Bool = false
    @Published var isPaused: Bool = false
    @Published var isComplete: Bool = false
    @Published var isGameOver: Bool = false
    @Published private(set) var canUndo: Bool = false

    // MARK: - Undo stack

    private struct UndoEntry {
        let cells: [Int]
        let notes: [[Set<Int>]]
        let mistakeCount: Int
    }

    private var undoStack: [UndoEntry] = []
    private var timer: Timer?

    // MARK: - Init

    init(board: SudokuBoard, difficulty: Difficulty) {
        self.board      = board
        self.difficulty = difficulty
        startTimer()
    }

    // MARK: - Input

    func enterDigit(_ digit: Int) {
        guard let idx = selectedIndex, !board.givens[idx] else { return }

        if isNotesMode {
            pushUndo()
            if board.notes[idx].contains(digit) {
                board.notes[idx].remove(digit)
            } else {
                board.notes[idx].insert(digit)
                board.cells[idx] = 0  // clear any placed digit when entering notes
            }
        } else {
            guard board.cells[idx] != digit else { return }
            pushUndo()
            board.cells[idx] = digit
            board.notes[idx] = []

            // Auto-clear same digit from peer notes
            for peer in SudokuBoard.peerCache[idx] {
                board.notes[peer].remove(digit)
            }

            if digit != 0 && digit != board.solution[idx] {
                mistakeCount += 1
                if mistakeCount >= difficulty.mistakeLimit {
                    isGameOver = true
                    stopTimer()
                    return
                }
            }
            checkCompletion()
        }
    }

    func erase() {
        guard let idx = selectedIndex, !board.givens[idx] else { return }
        guard board.cells[idx] != 0 || !board.notes[idx].isEmpty else { return }
        pushUndo()
        board.cells[idx] = 0
        board.notes[idx] = []
    }

    func undo() {
        guard let entry = undoStack.popLast() else { return }
        board.cells  = entry.cells
        board.notes  = entry.notes
        mistakeCount = entry.mistakeCount
        canUndo      = !undoStack.isEmpty
    }

    func hint() {
        let unsolved = (0..<81).filter {
            !board.givens[$0] && board.cells[$0] != board.solution[$0]
        }
        guard let target = unsolved.randomElement() else { return }
        pushUndo()
        board.cells[target] = board.solution[target]
        board.notes[target] = []
        for peer in SudokuBoard.peerCache[target] {
            board.notes[peer].remove(board.solution[target])
        }
        selectedIndex = target
        checkCompletion()
    }

    func togglePause() {
        isPaused.toggle()
    }

    // MARK: - Highlight

    enum CellHighlight: Equatable {
        case none, peerGroup, sameNumber, selected, error
    }

    func highlight(for index: Int) -> CellHighlight {
        // Errors are always shown
        if board.cells[index] != 0 && board.cells[index] != board.solution[index] {
            return .error
        }
        guard let sel = selectedIndex else { return .none }
        if index == sel { return .selected }
        let selValue = board.cells[sel]
        if selValue != 0 && board.cells[index] == selValue { return .sameNumber }
        if SudokuBoard.peerCache[sel].contains(index) { return .peerGroup }
        return .none
    }

    // MARK: - Timer

    func startTimer() {
        stopTimer()
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in
                guard let self, !self.isPaused, !self.isComplete, !self.isGameOver else { return }
                self.elapsedSeconds += 1
            }
        }
    }

    func stopTimer() {
        timer?.invalidate()
        timer = nil
    }

    // MARK: - Private helpers

    private func pushUndo() {
        undoStack.append(UndoEntry(
            cells: board.cells,
            notes: board.notes,
            mistakeCount: mistakeCount
        ))
        if undoStack.count > 100 { undoStack.removeFirst() }
        canUndo = true
    }

    private func checkCompletion() {
        if board.isComplete {
            isComplete = true
            stopTimer()
            BestTimesStore.shared.submit(seconds: elapsedSeconds, for: difficulty)
        }
    }
}
