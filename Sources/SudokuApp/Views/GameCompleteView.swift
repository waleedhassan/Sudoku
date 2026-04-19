import SwiftUI

struct GameCompleteView: View {
    @ObservedObject var state: GameState
    @Environment(\.dismiss) private var dismiss
    var onNewGame: () -> Void

    var body: some View {
        VStack(spacing: 28) {
            Spacer()

            Image(systemName: "trophy.fill")
                .font(.system(size: 72))
                .foregroundStyle(.yellow)
                .symbolEffect(.bounce)

            Text("Puzzle Complete!")
                .font(.title.bold())

            VStack(spacing: 0) {
                statRow(label: "Difficulty", value: state.difficulty.rawValue,
                        valueColor: state.difficulty.color)
                Divider().padding(.horizontal)
                statRow(label: "Time", value: TimerFormatter.format(state.elapsedSeconds))
                Divider().padding(.horizontal)
                statRow(label: "Mistakes", value: "\(state.mistakeCount) / \(state.difficulty.mistakeLimit)")

                if let best = BestTimesStore.shared.best(for: state.difficulty) {
                    Divider().padding(.horizontal)
                    statRow(label: "Best Time", value: TimerFormatter.format(best),
                            valueColor: .green)
                }
            }
            .background(.ultraThinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .padding(.horizontal, 24)

            Spacer()

            VStack(spacing: 12) {
                Button("New Game") {
                    dismiss()
                    onNewGame()
                }
                .buttonStyle(PrimaryButtonStyle(color: state.difficulty.color))
                .padding(.horizontal, 40)

                Button("Home") { dismiss() }
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .padding(.bottom, 8)
            }
            .padding(.bottom, 32)
        }
        .interactiveDismissDisabled(true)
    }

    private func statRow(label: String, value: String, valueColor: Color = Color(.label)) -> some View {
        HStack {
            Text(label)
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .fontWeight(.semibold)
                .foregroundStyle(valueColor)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 14)
    }
}
