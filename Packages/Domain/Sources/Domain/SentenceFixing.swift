public protocol SentenceFixing: Sendable {
    func fix(_ request: FixRequest) async throws -> SentenceFix
}
