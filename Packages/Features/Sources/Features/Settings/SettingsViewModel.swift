import Domain
import Observation

/// The state of the Settings tab. Its only action with state is Delete my data.
@MainActor
@Observable
public final class SettingsViewModel {
    /// True while the system alert asks whether to delete.
    public var isConfirmingDelete = false
    public private(set) var isDeleting = false
    public private(set) var didFailToDelete = false

    private let useCase: DeleteMyDataUseCase
    private let onDeleted: () -> Void

    public init(useCase: DeleteMyDataUseCase, onDeleted: @escaping () -> Void) {
        self.useCase = useCase
        self.onDeleted = onDeleted
    }

    public func askToDelete() {
        isConfirmingDelete = true
    }

    /// Runs after the user confirms in the alert. The app decides where to go once the data is gone.
    public func deleteMyData() async {
        guard !isDeleting else { return }
        isDeleting = true
        didFailToDelete = false
        defer { isDeleting = false }
        do {
            try await useCase.deleteEverything()
            onDeleted()
        } catch {
            didFailToDelete = true
        }
    }
}
