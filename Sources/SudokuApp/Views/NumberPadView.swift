import SwiftUI

struct NumberPadView: View {
    @ObservedObject var state: GameState

    var body: some View {
        HStack(spacing: 6) {
            ForEach(1...9, id: \.self) { digit in
                NumberPadButton(digit: digit, state: state)
            }
        }
    }
}

private struct NumberPadButton: View {
    let digit: Int
    @ObservedObject var state: GameState

    private var remaining: Int {
        let placed = state.board.cells.filter { $0 == digit }.count
        return max(0, 9 - placed)
    }

    var body: some View {
        Button {
            state.enterDigit(digit)
        } label: {
            ZStack(alignment: .topTrailing) {
                Text("\(digit)")
                    .font(.system(size: 26, weight: .semibold, design: .rounded))
                    .foregroundStyle(Color(.label))
                    .frame(maxWidth: .infinity)
                    .frame(height: 54)
                    .background(Color(.systemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                    .shadow(color: .black.opacity(0.09), radius: 4, x: 0, y: 2)

                if remaining > 0 && remaining < 9 {
                    Text("\(remaining)")
                        .font(.system(size: 9, weight: .medium))
                        .foregroundStyle(Color(.tertiaryLabel))
                        .padding(.trailing, 4)
                        .padding(.top, 4)
                }
            }
        }
        .opacity(remaining == 0 ? 0.28 : 1.0)
        .disabled(remaining == 0)
    }
}
