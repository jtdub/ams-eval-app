import Foundation
import CloudKit

/// Status of iCloud sync
enum SyncStatus: Equatable, Sendable {
    case synced
    case syncing
    case offline
    case error(String)

    var description: String {
        switch self {
        case .synced: return "Synced"
        case .syncing: return "Syncing..."
        case .offline: return "Offline"
        case .error(let message): return message
        }
    }

    var iconName: String {
        switch self {
        case .synced: return "checkmark.circle.fill"
        case .syncing: return "arrow.triangle.2.circlepath"
        case .offline: return "icloud.slash"
        case .error: return "exclamationmark.triangle.fill"
        }
    }

    var accessibilityLabel: String {
        switch self {
        case .synced: return "iCloud sync is active and up to date"
        case .syncing: return "Syncing with iCloud"
        case .offline: return "iCloud sync is offline"
        case .error(let message): return "iCloud sync error: \(message)"
        }
    }
}

/// Service for monitoring and managing iCloud sync status
@MainActor
@Observable
final class CloudSyncService {

    // MARK: - Published State

    private(set) var status: SyncStatus = .offline
    private(set) var lastSyncDate: Date?

    // MARK: - Computed Properties

    var formattedLastSync: String {
        guard let date = lastSyncDate else { return "Never" }

        let now = Date()
        let interval = now.timeIntervalSince(date)

        if interval < 60 {
            return "Just now"
        } else if interval < 3600 {
            let minutes = Int(interval / 60)
            return "\(minutes) minute\(minutes == 1 ? "" : "s") ago"
        } else if interval < 86400 {
            let hours = Int(interval / 3600)
            return "\(hours) hour\(hours == 1 ? "" : "s") ago"
        } else {
            let formatter = DateFormatter()
            formatter.dateStyle = .short
            formatter.timeStyle = .short
            return formatter.string(from: date)
        }
    }

    // MARK: - Initialization

    init() {
        checkAccountStatus()
    }

    // MARK: - Public Methods

    /// Check current iCloud account status
    func checkAccountStatus() {
        #if targetEnvironment(simulator)
        // Skip CloudKit check in simulator to avoid entitlement warnings
        self.status = .offline
        return
        #else
        Task {
            do {
                let accountStatus = try await CKContainer.default().accountStatus()

                switch accountStatus {
                case .available:
                    self.status = .synced
                    self.lastSyncDate = Date()
                case .noAccount:
                    self.status = .error("No iCloud account")
                case .restricted:
                    self.status = .error("iCloud restricted")
                case .couldNotDetermine:
                    self.status = .offline
                case .temporarilyUnavailable:
                    self.status = .offline
                @unknown default:
                    self.status = .offline
                }
            } catch {
                self.status = .error("Cannot connect to iCloud")
            }
        }
        #endif
    }

    /// Trigger a manual sync attempt
    func triggerSync() {
        #if targetEnvironment(simulator)
        // No-op in simulator
        return
        #else
        status = .syncing

        Task {
            // Small delay to show syncing state
            try? await Task.sleep(for: .milliseconds(500))
            checkAccountStatus()
        }
        #endif
    }
}

// MARK: - Preview Helpers

extension CloudSyncService {
    /// Creates a service with a preset status for previews
    static func preview(status: SyncStatus, lastSync: Date? = Date()) -> CloudSyncService {
        let service = CloudSyncService()
        service.status = status
        service.lastSyncDate = lastSync
        return service
    }
}
