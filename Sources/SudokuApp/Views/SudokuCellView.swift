import SwiftUI

struct SudokuCellView: View {
    let index: Int
    let size: CGFloat
    @ObservedObject var state: GameState

    var body: some View {
        let highlight = state.highlight(for: index)
        let value     = state.board.cells[index]
        let isGiven   = state.board.givens[index]
        let notes     = state.board.notes[index]

        ZStack {
            highlightColor(highlight)

            if value != 0 {
                Text("\(value)")
                    .font(.system(size: size * 0.46, weight: isGiven ? .bold : .semibold, design: .rounded))
                    .foregroundStyle(digitColor(highlight, isGiven: isGiven))
            } else if !notes.isEmpty {
                NotesGridView(notes: notes, cellSize: size)
            }
        }
        .frame(width: size, height: size)
        .border(Color(.separator), width: 0.5)
        .animation(.easeInOut(duration: 0.12), value: highlight)
    }

    private func highlightColor(_ h: GameState.CellHighlight) -> Color {
        switch h {
        case .selected:   return Color(hex: "B3D1FF")
        case .sameNumber: return Color(hex: "C5D8FF")
        case .peerGroup:  return Color(hex: "E8EEF8")
        case .error:      return Color(hex: "FFD0D0")
        case .none:       return .white
        }
    }

    private func digitColor(_ h: GameState.CellHighlight, isGiven: Bool) -> Color {
        if h == .error { return Color(hex: "D0021B") }
        return isGiven ? Color(.label) : Color(hex: "3A6DD8")
    }
}

// MARK: - Notes micro-grid

struct NotesGridView: View {
    let notes: Set<Int>
    let cellSize: CGFloat

    var body: some View {
        let noteSize = max(7, cellSize / 4.2)
        VStack(spacing: 0) {
            ForEach(0..<3, id: \.self) { row in
                HStack(spacing: 0) {
                    ForEach(1..<4, id: \.self) { col in
                        let digit = row * 3 + col
                        Text(notes.contains(digit) ? "\(digit)" : " ")
                            .font(.system(size: noteSize))
                            .foregroundStyle(Color(.secondaryLabel))
                            .frame(width: cellSize / 3, height: cellSize / 3)
                    }
                }
            }
        }
    }
}
