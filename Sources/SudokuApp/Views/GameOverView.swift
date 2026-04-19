import SwiftUI

struct GameOverView: View {
    @ObservedObject var state: GameState
    @Environment(\.dismiss) private var dismiss
    var onNewGame: () -> Void

    var body: some View {
        VStack(spacing: 28) {
            Spacer()

            Image(systemName: "xmark.circle.fill")
                .font(.system(size: 72))
                .foregroundStyle(.red)
                .symbolEffect(.bounce)

            Text("Game Over")
                .font(.title.bold())

            HStack(spacing: 12) {
                ForEach(0..<state.difficulty.mistakeLimit, id: \.self) { _ in
                    Image(systemName: "heart.slash.fill")
                        .font(.system(size: 28))
                        .foregroundStyle(Color(.tertiaryLabel))
                }
            }

            Text("You made \(state.difficulty.mistakeLimit) mistakes.\nBetter luck next time!")
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
                .padding(.horizontal, 32)

            Spacer()

            VStack(spacing: 12) {
                Button("Try Again") {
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
}
