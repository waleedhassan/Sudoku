import SwiftUI

struct GameHeaderView: View {
    @ObservedObject var state: GameState

    var body: some View {
        HStack {
            // Difficulty label
            Text(state.difficulty.rawValue)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(state.difficulty.color)
                .padding(.horizontal, 12)
                .padding(.vertical, 5)
                .background(state.difficulty.color.opacity(0.12))
                .clipShape(Capsule())

            Spacer()

            // Timer
            Button {
                state.togglePause()
            } label: {
                HStack(spacing: 5) {
                    Image(systemName: state.isPaused ? "play.fill" : "pause.fill")
                        .font(.system(size: 12))
                    Text(TimerFormatter.format(state.elapsedSeconds))
                        .font(.system(size: 17, weight: .medium, design: .monospaced))
                }
                .foregroundStyle(Color(.label))
            }

            Spacer()

            // Mistake hearts
            HStack(spacing: 4) {
                ForEach(0..<state.difficulty.mistakeLimit, id: \.self) { i in
                    Image(systemName: i < state.mistakeCount ? "heart.slash.fill" : "heart.fill")
                        .font(.system(size: 16))
                        .foregroundStyle(i < state.mistakeCount ? Color(.tertiaryLabel) : Color.red)
                }
            }
        }
    }
}
