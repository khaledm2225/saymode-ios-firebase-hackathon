import Domain
import Features
import SwiftUI

struct ContentView: View {
    let root: CompositionRoot

    var body: some View {
        NavigationStack {
            FixSentenceView(
                viewModel: root.makeFixSentenceViewModel(learningLanguage: .spanish, ownLanguage: .english),
                onBack: {}
            )
        }
    }
}
