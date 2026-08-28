import Foundation
import AppKit
import SwiftUI

@MainActor
final class IslandState: ObservableObject {
    @Published var isExpanded = false
    @Published var selectedMode: MDIMode = .glance
    @Published var gitBranch = "Detecting..."
    @Published var gitStatus = "Working tree"
    @Published var buildStatus: BuildStatus = .idle
    @Published var localServices: [LocalService] = []
    @Published var cpuLoad = 0.0
    @Published var memoryUsed = 0.0
    @Published var droppedItems: [String] = []
    @Published var focusSeconds = 25 * 60
    @Published var githubState: GitHubNotificationState = .missingToken
    @Published var githubAuthState: GitHubAuthState = .signedOut
    @Published var githubNotifications: [GitHubNotification] = []
    @Published var activeBanner: IslandBanner?
    @Published var timerRunning = false
    @Published var lastUpdated = Date()
    @Published private(set) var configuration: AppConfiguration
    @Published var configurationMessage: String?

    private let shell: Shell
    private let sampler: SystemSampler
    private let githubClient: GitHubNotificationsClient
    private let githubAuthClient: GitHubDeviceAuthClient
    private let githubTokenStore: GitHubTokenStore
    private let configurationStore: ConfigurationStore
    private var systemTimer: Timer?
    private var focusTimer: Timer?
    private var githubTimer: Timer?
    private var bannerTask: Task<Void, Never>?

    init(
        shell: Shell = Shell(),
        sampler: SystemSampler = SystemSampler(),
        githubClient: GitHubNotificationsClient = GitHubNotificationsClient(),
        githubAuthClient: GitHubDeviceAuthClient = GitHubDeviceAuthClient(),
        githubTokenStore: GitHubTokenStore = GitHubTokenStore(),
        configurationStore: ConfigurationStore = ConfigurationStore()
    ) {
        self.shell = shell
        self.sampler = sampler
        self.githubClient = githubClient
        self.githubAuthClient = githubAuthClient
        self.githubTokenStore = githubTokenStore
        self.configurationStore = configurationStore
        configuration = configurationStore.load()

        refreshNow()
        refreshGitHubNotifications()
        startTimers()
    }

    deinit {
        systemTimer?.invalidate()
        focusTimer?.invalidate()
        githubTimer?.invalidate()
        bannerTask?.cancel()
    }


    var configurationURL: URL {
        configurationStore.configurationURL
    }

    var githubClientID: String? {
        let configured = configuration.github.customOAuthClientID.trimmingCharacters(in: .whitespacesAndNewlines)
        if !configured.isEmpty { return configured }
        return GitHubOAuthConfig.environmentOverrideClientID ?? (GitHubOAuthConfig.hasOfficialClientID ? GitHubOAuthConfig.officialClientID : nil)
    }

    func isPluginEnabled(_ mode: MDIMode) -> Bool {
        configuration.plugins.isEnabled(mode)
    }

    func setPluginEnabled(_ enabled: Bool, for mode: MDIMode) {
        configuration.plugins.setEnabled(enabled, for: mode)
        saveConfiguration()
        if !enabled, selectedMode == mode {
            selectedMode = .glance
        }
    }

    func updateGitHubOAuthClientID(_ clientID: String) {
        configuration.github.customOAuthClientID = clientID.trimmingCharacters(in: .whitespacesAndNewlines)
        saveConfiguration()
        refreshGitHubNotifications()
    }

    func exportConfiguration(to url: URL, passphrase: String) {
        do {
            try configurationStore.export(configuration, to: url, passphrase: passphrase)
            configurationMessage = "Configuration exported"
        } catch {
            configurationMessage = error.localizedDescription
        }
    }

    func importConfiguration(from url: URL, passphrase: String) {
        do {
            configuration = try configurationStore.import(from: url, passphrase: passphrase)
            try configurationStore.save(configuration)
            configurationMessage = "Configuration imported"
            refreshNow()
            refreshGitHubNotifications()
        } catch {
            configurationMessage = error.localizedDescription
        }
    }

    private func saveConfiguration() {
        do {
            try configurationStore.save(configuration)
            configurationMessage = "Configuration saved"
        } catch {
            configurationMessage = error.localizedDescription
        }
    }

    func refreshNow() {
        lastUpdated = Date()
        gitBranch = shell.read("git rev-parse --abbrev-ref HEAD", fallback: "No repo").trimmingCharacters(in: .whitespacesAndNewlines)

        let changes = shell.read("git status --porcelain", fallback: "")
        gitStatus = changes.isEmpty ? "Clean" : "\(changes.split(separator: "\n").count) changes"

        localServices = configuration.localServices.map { service in
            LocalService(configuration: service, isRunning: shell.portIsOpen(service.port))
        }

        cpuLoad = sampler.cpuLoad()
        memoryUsed = sampler.memoryPressure()
    }

    func runBuildCheck() {
        buildStatus = .running
        Task.detached { [shell] in
            let result = shell.run("swift build")
            await MainActor.run {
                self.buildStatus = result == 0 ? .success : .failed
                self.refreshNow()
            }
        }
    }

    func selectMode(_ mode: MDIMode) {
        selectedMode = mode
        isExpanded = true
    }

    func registerDroppedFile(_ path: String) {
        droppedItems.insert(path, at: 0)
        droppedItems = Array(droppedItems.prefix(4))
        selectedMode = .drop
    }

    func toggleFocusTimer() {
        timerRunning.toggle()

        if timerRunning {
            focusTimer?.invalidate()
            focusTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
                Task { @MainActor in
                    self?.tickFocusTimer()
                }
            }
        } else {
            focusTimer?.invalidate()
        }
    }

    func resetFocusTimer() {
        timerRunning = false
        focusTimer?.invalidate()
        focusSeconds = 25 * 60
    }


    func loadGitHubDemoNotifications() {
        githubAuthState = .signedIn
        githubState = .loaded
        githubNotifications = GitHubNotificationFixtures.sampleUnread
        selectedMode = .github
        showBanner(for: GitHubNotificationFixtures.sampleUnread[0], playSound: true)
    }

    func clearGitHubDemoNotifications() {
        githubNotifications = []
        refreshGitHubNotifications()
    }

    func refreshGitHubNotifications() {
        guard let token = githubTokenStore.readToken() else {
            githubState = .missingToken
            githubAuthState = githubClientID == nil ? .missingClientID : .signedOut
            githubNotifications = []
            return
        }

        githubState = .loading
        githubAuthState = .signedIn
        Task {
            do {
                let previousNotifications = githubNotifications
                let fetchedNotifications = try await githubClient.fetch(token: token)
                githubNotifications = fetchedNotifications
                githubState = .loaded
                if let notification = Self.newestUnreadNotification(previous: previousNotifications, current: fetchedNotifications) {
                    selectedMode = .github
                    showBanner(for: notification, playSound: true)
                }
            } catch {
                githubState = .failed(error.localizedDescription)
            }
        }
    }

    func connectGitHub() {
        guard let clientID = githubClientID else {
            githubAuthState = .missingClientID
            githubState = .missingToken
            return
        }

        githubAuthState = .polling
        Task {
            do {
                let code = try await githubAuthClient.requestDeviceCode(clientID: clientID, scopes: GitHubOAuthConfig.scopes)
                githubAuthState = .waitingForBrowser(userCode: code.userCode, verificationURL: code.verificationURI)
                NSWorkspace.shared.open(code.verificationURI)
                try await pollGitHubAuthorization(clientID: clientID, deviceCode: code.deviceCode, interval: code.interval, expiresIn: code.expiresIn)
            } catch {
                githubAuthState = .failed(error.localizedDescription)
                githubState = .failed(error.localizedDescription)
            }
        }
    }

    func disconnectGitHub() {
        githubTokenStore.deleteToken()
        githubNotifications = []
        githubState = .missingToken
        githubAuthState = githubClientID == nil ? .missingClientID : .signedOut
    }

    private func pollGitHubAuthorization(clientID: String, deviceCode: String, interval: Int, expiresIn: Int) async throws {
        var currentInterval = interval
        let deadline = Date().addingTimeInterval(TimeInterval(expiresIn))

        while Date() < deadline {
            try await Task.sleep(nanoseconds: UInt64(currentInterval) * 1_000_000_000)
            let response = try await githubAuthClient.pollForAccessToken(clientID: clientID, deviceCode: deviceCode)

            if let token = response.accessToken {
                try githubTokenStore.saveToken(token)
                githubAuthState = .signedIn
                refreshGitHubNotifications()
                return
            }

            switch response.error {
            case "authorization_pending":
                continue
            case "slow_down":
                currentInterval += 5
            case .some(let error):
                throw GitHubAuthError.oauth(error)
            case .none:
                throw GitHubAuthError.missingToken
            }
        }

        throw GitHubAuthError.expired
    }

    private func startTimers() {
        systemTimer = Timer.scheduledTimer(withTimeInterval: 8, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.refreshNow()
            }
        }

        githubTimer = Timer.scheduledTimer(withTimeInterval: 60, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.refreshGitHubNotifications()
            }
        }
    }

    private func tickFocusTimer() {
        if focusSeconds > 0 {
            focusSeconds -= 1
        } else {
            timerRunning = false
            focusTimer?.invalidate()
        }
    }

    private func showBanner(for notification: GitHubNotification, playSound: Bool) {
        bannerTask?.cancel()
        activeBanner = IslandBanner(notification: notification)

        if playSound {
            NSSound(named: "Glass")?.play()
        }

        bannerTask = Task {
            try? await Task.sleep(nanoseconds: 4_000_000_000)
            guard !Task.isCancelled else { return }
            await MainActor.run {
                activeBanner = nil
            }
        }
    }

    nonisolated static func newestUnreadNotification(previous: [GitHubNotification], current: [GitHubNotification]) -> GitHubNotification? {
        let previousIDs = Set(previous.map(\.id))
        return current
            .filter { $0.unread && !previousIDs.contains($0.id) }
            .sorted { $0.updatedAt > $1.updatedAt }
            .first
    }
}
