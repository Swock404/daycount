import SwiftUI

struct ContentView: View {
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            Text("HELLO")
                .font(.system(size: 48, weight: .bold))
                .foregroundColor(.red)
        }
    }
}
