import SwiftUI

struct GameView: View {
    @StateObject private var state: GameState
    @Environment(\.dismiss) private var dismiss
    @State private var showNewGame = false

    init(board: SudokuBoard, difficulty: Difficulty) {
        _state = StateObject(wrappedValue: GameState(board: board, difficulty: difficulty))
    }

    var body: some View {
        ZStack {
            Color(.systemGroupedBackground)
                .ignoresSafeArea()

            VStack(spacing: 0) {
                GameHeaderView(state: state)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 14)

                SudokuGridView(state: state)
                    .padding(.horizontal, 12)

                Spacer().frame(height: 22)

                ControlsRowView(state: state)
                    .padding(.horizontal, 8)

                Spacer().frame(height: 16)

                NumberPadView(state: state)
                    .padding(.horizontal, 12)

                Spacer()
            }

            // Pause overlay
            if state.isPaused {
                pauseOverlay
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button {
                    state.stopTimer()
                    dismiss()
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left")
                        Text("Home")
                    }
                }
            }
        }
        .sheet(isPresented: $state.isComplete) {
            GameCompleteView(state: state) {
                showNewGame = true
            }
        }
        .sheet(isPresented: $state.isGameOver) {
            GameOverView(state: state) {
                showNewGame = true
            }
        }
        .onChange(of: showNewGame) { _, show in
            if show { dismiss() }
        }
    }

    private var pauseOverlay: some View {
        ZStack {
            Color(.systemBackground).opacity(0.92)
                .ignoresSafeArea()
            VStack(spacing: 20) {
                Image(systemName: "pause.circle.fill")
                    .font(.system(size: 60))
                    .foregroundStyle(.secondary)
                Text("Paused")
                    .font(.title2.bold())
                Button("Resume") { state.togglePause() }
                    .buttonStyle(PrimaryButtonStyle(color: state.difficulty.color))
                    .padding(.horizontal, 60)
            }
        }
    }
}

// MARK: - Shared button style

struct PrimaryButtonStyle: ButtonStyle {
    let color: Color

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(color.opacity(configuration.isPressed ? 0.75 : 1))
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}
