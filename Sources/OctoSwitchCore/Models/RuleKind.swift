/// What a rule matches on.
public enum RuleKind: String, Codable, CaseIterable, Sendable {
    /// Repositories located under a folder on disk.
    case folder
    /// Repositories owned by a GitHub user or organisation (first path segment of the remote URL).
    case owner
}
