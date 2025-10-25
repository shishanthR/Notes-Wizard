import SwiftUI

enum Theme {
    // Light brown palette
    static let accent   = Color(hue: 0.08, saturation: 0.45, brightness: 0.65) // caramel
    static let caramel  = Color(hue: 0.09, saturation: 0.30, brightness: 0.95)
    static let corner: CGFloat = 16
}

// Elegant sandy background
struct SandBackground: View {
    var body: some View {
        LinearGradient(
            colors: [Theme.caramel.opacity(0.35), Color.black.opacity(0.06)],
            startPoint: .topLeading, endPoint: .bottomTrailing
        )
        .ignoresSafeArea()
    }
}

// Card
struct SectionCard<Content: View>: View {
    let title: String
    @ViewBuilder var content: Content
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.headline)
                .accessibilityAddTraits(.isHeader)
            content
        }
        .padding(14)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: Theme.corner, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: Theme.corner).stroke(.quaternary))
    }
}

// Buttons
struct CoffeePrimaryButton: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(Theme.accent, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .foregroundStyle(.white)
            .opacity(configuration.isPressed ? 0.85 : 1)
    }
}

struct CoffeeSecondaryButton: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .foregroundStyle(.primary)
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(Theme.accent.opacity(0.25)))
            .opacity(configuration.isPressed ? 0.85 : 1)
    }
}

struct PulsingRecordButton: View {
    var isRecording: Bool
    var action: () -> Void
    
    @State private var pulse = false
    
    var body: some View {
        Button(action: action) {
            Image(systemName: isRecording ? "stop.fill" : "record.circle.fill")
                .font(.system(size: 48, weight: .bold))
                .symbolRenderingMode(.palette)
                .foregroundStyle(isRecording ? .white : Theme.accent)
                .padding(22)
                .background(
                    Circle()
                        .fill(isRecording ? Color.red : Color.clear)
                        .background(
                            Circle().fill(.thinMaterial)
                        )
                        .shadow(color: .black.opacity(0.15), radius: 10, y: 6)
                )
                .accessibilityLabel(isRecording ? "Stop recording" : "Start recording")
        }
        .scaleEffect(pulse && isRecording ? 1.06 : 1.0)
        .animation(isRecording ? .easeInOut(duration: 1.0).repeatForever(autoreverses: true) : .default, value: isRecording)
        .onAppear { pulse = true }
    }
}

// Busy overlay
struct LoadingOverlay: View {
    var title: String = "Working…"
    var body: some View {
        ZStack {
            Color.black.opacity(0.45).ignoresSafeArea()
            VStack(spacing: 14) {
                ProgressView().scaleEffect(1.4)
                Text(title).font(.headline).foregroundStyle(.white)
            }
            .padding(24)
            .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        }
    }
}

// Haptics
enum Haptics {
    static func success() {
#if os(iOS)
        UIImpactFeedbackGenerator(style: .soft).impactOccurred()
#endif
    }
    
    static func error() {
#if os(iOS)
        UINotificationFeedbackGenerator().notificationOccurred(.error)
#endif
    }
}
