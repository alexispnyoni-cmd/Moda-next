import SwiftUI

struct ModaBackground: View {
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        Image(scheme == .dark ? "ModaBG_Dark" : "ModaBG_Light")
            .resizable()
            .scaledToFill()
            .ignoresSafeArea()
    }
}
