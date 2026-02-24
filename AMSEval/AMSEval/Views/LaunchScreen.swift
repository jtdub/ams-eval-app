import SwiftUI

/// SwiftUI launch screen view
/// Note: This view is designed to match the system launch screen appearance.
/// The actual launch screen is configured via Info.plist UILaunchScreen settings.
@MainActor
struct LaunchScreen: View {
    var body: some View {
        ZStack {
            Color.accentColor
                .ignoresSafeArea()

            VStack(spacing: 16) {
                Image(systemName: "mountain.2.fill")
                    .font(.system(size: 80))
                    .foregroundStyle(.white)

                Text("AMS Eval")
                    .font(.title.bold())
                    .foregroundStyle(.white)
            }
        }
    }
}

#Preview {
    LaunchScreen()
}
