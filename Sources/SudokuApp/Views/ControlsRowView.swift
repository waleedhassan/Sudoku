import SwiftUI

struct ControlsRowView: View {
    @ObservedObject var state: GameState

    var body: some View {
        HStack(spacing: 0) {
            ControlButton(
                icon: "arrow.uturn.backward",
                label: "Undo",
                isActive: false,
                isDisabled: !state.canUndo,
                action: { state.undo() }
            )
            ControlButton(
                icon: "eraser.fill",
                label: "Erase",
                isActive: false,
                isDisabled: false,
                action: { state.erase() }
            )
            ControlButton(
                icon: "pencil",
                label: "Notes",
                isActive: state.isNotesMode,
                isDisabled: false,
                action: { state.isNotesMode.toggle() }
            )
            ControlButton(
                icon: "lightbulb.fill",
                label: "Hint",
                isActive: false,
                isDisabled: false,
                action: { state.hint() }
            )
        }
    }
}

private struct ControlButton: View {
    let icon: String
    let label: String
    let isActive: Bool
    let isDisabled: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 5) {
                Image(systemName: icon)
                    .font(.system(size: 22))
                Text(label)
                    .font(.caption2)
            }
            .foregroundStyle(isActive ? Color.accentColor : Color(.label))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
        }
        .disabled(isDisabled)
        .opacity(isDisabled ? 0.3 : 1.0)
    }
}
