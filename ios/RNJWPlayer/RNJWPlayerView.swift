//
//  RNJWPlayerViewController.m
//  RNJWPlayer
//
//  Created by Chaim Paneth on 3/30/22.
//

import UIKit
import AVFoundation
import AVKit
import MediaPlayer
import React
import JWPlayerKit

#if USE_GOOGLE_CAST
    import GoogleCast
#endif

class RNJWPlayerView: UIView, JWPlayerDelegate, JWPlayerStateDelegate,
    JWAdDelegate, JWAVDelegate, JWPlayerViewDelegate,
    JWPlayerViewControllerUIDelegate,
    JWPlayerViewControllerRelatedDelegate, JWDRMContentKeyDataSource,
    JWTimeEventListener, AVPictureInPictureControllerDelegate,
    JWID3MetadataDelegate, JWDateRangeMetadataDelegate, JWExternalMetadataDelegate,
    JWProgramDateTimeMetadataDelegate, JWMediaMetadataDelegate, JWAccessLogMetadataDelegate
{
    
    // MARK: - RNJWPlayer allocation

    var playerViewController: RNJWPlayerViewController!
    var playerView: JWPlayerView!
    var audioSession: AVAudioSession!
    var pipEnabled: Bool = true
    var backgroundAudioEnabled: Bool = true
    var userPaused: Bool = false
    var wasInterrupted: Bool = false
    /// Set when this player reported `lostTransient`; its `gained` is reported only then.
    var reportedFocusLoss: Bool = false
    /// Whether this player means to be playing: set on play, cleared by an explicit pause
    /// (API or player UI), stop, completion or idle, but not by system pauses (viewability,
    /// interruptions). Interruption events and the bridge's resume apply only when it is set.
    var playIntent: Bool = false {
        // A player that no longer means to play must not report `gained` for an earlier loss.
        didSet { if !playIntent { reportedFocusLoss = false } }
    }
    /// Lock-screen feedback commands (like / dislike / bookmark) built from `notificationButtons`.
    /// Created lazily the first time there are buttons to show, never during teardown: creating it
    /// captures self weakly, and forming a weak reference to an object in deinit traps.
    var remoteCommands: RNJWPlayerRemoteCommands?
    /// Last buttons from the config / setNotificationButtons. Shown only while
    /// backgroundAudioEnabled is on (as on Android), and kept so they come back when it is.
    var notificationButtons: [[String: Any]] = []
    /// Set by reset(); stops a late setNotificationButtons from re-registering commands.
    var isTornDown = false
    var interfaceBehavior: JWInterfaceBehavior!
    var fairplayCertUrl: String!
    var processSpcUrl: String!
    var contentUUID: String!
    var audioCategory: String!
    var audioMode: String!
    var audioCategoryOptions: [String]!
    var settingConfig: Bool = false
    var pendingConfig: Bool = false
    var currentConfig: [String : Any]!
    var playerFailed = false
    var castController: JWCastController!
    var isCasting: Bool = false

    /// Checks actual GCK cast session state, independent of our delegate callbacks.
    /// The SDK's built-in cast UI can start casting without going through our castController,
    /// so we check GCKCastContext directly for the most reliable result.
    var isActivelyCasting: Bool {
        #if USE_GOOGLE_CAST
        return GCKCastContext.sharedInstance().castState == .connected
        #else
        return false
        #endif
    }
    var availableDevices: [AnyObject]!
    var onBeforeNextPlaylistItemCompletion: ((JWPlayerItem?) -> ())?
    var pendingConfigAfterPlaylistItemCallback: [String: Any]?
    var hasTriggeredFirstPlaylistItemCallback: Bool = false
    var currentPlayingIndex: Int = 0
    
    @objc var onBuffer: RCTDirectEventBlock?
    @objc var onUpdateBuffer: RCTDirectEventBlock?
    @objc var onPlay: RCTDirectEventBlock?
    @objc var onBeforePlay: RCTDirectEventBlock?
    @objc var onAttemptPlay: RCTDirectEventBlock?
    @objc var onPause: RCTDirectEventBlock?
    @objc var onIdle: RCTDirectEventBlock?
    @objc var onPlaylistItem: RCTDirectEventBlock?
    @objc var onPlaylistItemMetadataChanged: RCTDirectEventBlock?
    @objc var onLoaded: RCTDirectEventBlock?
    @objc var onVisible: RCTDirectEventBlock?
    @objc var onTime: RCTDirectEventBlock?
    @objc var onSeek: RCTDirectEventBlock?
    @objc var onSeeked: RCTDirectEventBlock?
    @objc var onRateChanged: RCTDirectEventBlock?
    @objc var onPlaylist: RCTDirectEventBlock?
    @objc var onPlaylistComplete: RCTDirectEventBlock?
    @objc var onBeforeComplete: RCTDirectEventBlock?
    @objc var onComplete: RCTDirectEventBlock?
    @objc var onAudioTracks: RCTDirectEventBlock?
    @objc var onPlayerReady: RCTDirectEventBlock?
    @objc var onAudioFocusChange: RCTDirectEventBlock?
    @objc var onNotificationButtonClick: RCTDirectEventBlock?
    @objc var onSetupPlayerError: RCTDirectEventBlock?
    @objc var onPlayerError: RCTDirectEventBlock?
    @objc var onPlayerWarning: RCTDirectEventBlock?
    @objc var onPlayerAdWarning: RCTDirectEventBlock?
    @objc var onPlayerAdError: RCTDirectEventBlock?
    @objc var onAdEvent: RCTDirectEventBlock?
    @objc var onAdTime: RCTDirectEventBlock?
    @objc var onFriendlyObstructionsPruned: RCTDirectEventBlock?
    @objc var onScreenTapped: RCTDirectEventBlock?
    @objc var onControlBarVisible: RCTDirectEventBlock?
    @objc var onFullScreen: RCTDirectEventBlock?
    @objc var onFullScreenRequested: RCTDirectEventBlock?
    @objc var onFullScreenExit: RCTDirectEventBlock?
    @objc var onFullScreenExitRequested: RCTDirectEventBlock?
    @objc var onPlayerSizeChange: RCTDirectEventBlock?
    @objc var onCastingDevicesAvailable: RCTDirectEventBlock?
    @objc var onConnectedToCastingDevice: RCTDirectEventBlock?
    @objc var onDisconnectedFromCastingDevice: RCTDirectEventBlock?
    @objc var onConnectionTemporarilySuspended: RCTDirectEventBlock?
    @objc var onConnectionRecovered: RCTDirectEventBlock?
    @objc var onConnectionFailed: RCTDirectEventBlock?
    @objc var onCasting: RCTDirectEventBlock?
    @objc var onCastingEnded: RCTDirectEventBlock?
    @objc var onCastingFailed: RCTDirectEventBlock?
    @objc var onCaptionsChanged: RCTDirectEventBlock?
    @objc var onCaptionsList: RCTDirectEventBlock?
    @objc var onBeforeNextPlaylistItem: RCTDirectEventBlock?
    @objc var onMeta: RCTDirectEventBlock?
    @objc var onMetadataCueParsed: RCTDirectEventBlock?
    
    init() {
        super.init(frame: CGRect(x: 20, y: 0, width: UIScreen.main.bounds.width - 40, height: 300))
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        NotificationCenter.default.addObserver(self, selector: #selector(rotated), name: UIDevice.orientationDidChangeNotification, object: nil)
    }
    
    deinit {
        self.startDeinitProcess()
    }
    
    override func removeFromSuperview() {
        self.startDeinitProcess()
    }

    func startDeinitProcess() {
        NotificationCenter.default.removeObserver(self, name:UIDevice.orientationDidChangeNotification, object:nil)

        self.reset()
        super.removeFromSuperview()
    }

    func reset() {
        NotificationCenter.default.removeObserver(self, name:AVAudioSession.mediaServicesWereResetNotification, object:audioSession)
        NotificationCenter.default.removeObserver(self, name:AVAudioSession.interruptionNotification, object:audioSession)

        NotificationCenter.default.removeObserver(self, name:UIApplication.willResignActiveNotification, object:nil)
        NotificationCenter.default.removeObserver(self, name:UIApplication.didEnterBackgroundNotification, object:nil)
        NotificationCenter.default.removeObserver(self, name:UIApplication.willEnterForegroundNotification, object:nil)
        NotificationCenter.default.removeObserver(self, name:AVAudioSession.routeChangeNotification, object:nil)

        if (playerViewController != nil) || (playerView != nil) {
//            playerViewController.player.currentItem!.removeObserver(self, forKeyPath:"playbackLikelyToKeepUp", context:nil)
            if (playerView != nil) {
                NotificationCenter.default.removeObserver(self, forKeyPath:"isPictureInPicturePossible", context:nil)
            }
        }

        self.removePlayerView()
        self.dismissPlayerViewController()

        self.deinitAudioSession()
        self.isTornDown = true
        // reset() can run from deinit off the main thread; RNJWPlayerRemoteCommands is main-only.
        // Capture the object (not self) so the hop is safe during deinit.
        if let commands = self.remoteCommands {
            self.remoteCommands = nil
            if Thread.isMainThread { commands.invalidate() } else { DispatchQueue.main.async { commands.invalidate() } }
        }
    }

    override func layoutSubviews() {
        super.layoutSubviews()

        if self.playerView != nil {
            self.playerView.frame = self.frame
        }

        if self.playerViewController != nil {
            self.playerViewController.view.frame = self.frame
        }
    }

    @objc func rotated(notification: Notification) {
        if UIDevice.current.orientation.isLandscape {
            print("Landscape")
        }

        if UIDevice.current.orientation.isPortrait {
            print("Portrait")
        }

        self.layoutSubviews()
    }

    func shouldAutorotate() -> Bool {
        return false
    }

    // MARK: - RNJWPlayer props

    func setLicense(license:String?) {
        if (license != nil) {
            JWPlayerKitLicense.setLicenseKey(license!)
        } else {
            print("JW SDK License key not set.")
        }
    }

    func keysForDifferingValues(in dict1: [String: Any], and dict2: [String: Any]) -> [String] {
        var diffKeys = [String]()

        for key in dict1.keys {
            if let value1 = dict1[key], let value2 = dict2[key] {
                if !areEqual(value1, value2) {
                    diffKeys.append(key)
                }
            } else {
                // One of the dictionaries does not contain the key
                diffKeys.append(key)
            }
        }

        return diffKeys
    }

    func areEqual(_ value1: Any, _ value2: Any) -> Bool {
        let mirror1 = Mirror(reflecting: value1)
        let mirror2 = Mirror(reflecting: value2)

        if mirror1.displayStyle != mirror2.displayStyle {
            // Different types
            return false
        }

        switch (value1, value2) {
        case let (dict1 as [String: Any], dict2 as [String: Any]):
            // Both are dictionaries, recursively compare
            return keysForDifferingValues(in: dict1, and: dict2).isEmpty
        case let (array1 as [Any], array2 as [Any]):
            // Both are arrays, compare elements
            return array1.count == array2.count && zip(array1, array2).allSatisfy(areEqual)
        default:
            // Use default String description for comparison
            return String(describing: value1) == String(describing: value2)
        }
    }

    
    func dictionariesAreEqual(_ dict1: [String: Any]?, _ dict2: [String: Any]?) -> Bool {
        return NSDictionary(dictionary: dict1 ?? [:]).isEqual(to: dict2 ?? [:])
    }
    
    @objc func setJsonConfig(_ config: JSONObject) {
        do {
            let configuration = try JWPlayerConfigurationBuilder().configuration(json: config).build()
            playerViewController.player.configurePlayer(with: configuration)
        } catch {
            print(error)
        }
    }

    @objc func setConfig(_ config: [String: Any]) {
        // Defer config changes while a playlist item callback is pending resolution.
        // React Native re-renders can trigger setConfig during the window between
        // onBeforeNextPlaylistItem firing and resolveNextPlaylistItem being called.
        // Reconfiguring the player during this window crashes the SDK.
        if onBeforeNextPlaylistItemCompletion != nil {
            print("Warning: setConfig deferred — playlist item callback pending resolution")
            pendingConfigAfterPlaylistItemCallback = config
            return
        }

        if (playerFailed) {
            playerFailed = false
            setNewConfig(config: config)
            return
        }
        
        // Create mutable copies of the dictionaries
        var configCopy = config
        var currentConfigCopy = currentConfig

        // Remove the playlist key
        configCopy.removeValue(forKey: "playlist")
        currentConfigCopy?.removeValue(forKey: "playlist")

        // Compare dictionaries without the playlist key
        if (currentConfigCopy == nil) || !dictionariesAreEqual(configCopy, currentConfigCopy!) {
            print("There are differences other than the 'playlist' key.")

            if (currentConfigCopy != nil) {
                let diffKeys = keysForDifferingValues(in: configCopy, and: currentConfigCopy!)
                print("There are differences in these keys: \(diffKeys)")
            } else {
                print("It's a new config")
            }

            setNewConfig(config: config)
        } else {
            // Compare original dictionaries
            if !dictionariesAreEqual(currentConfig, config) {
                print("The only difference is the 'playlist' key.")

                // Check if player is in PiP mode before loading new playlist
                var isPipActive = false
                var pipController: AVPictureInPictureController?

                if let playerView = playerView {
                    pipController = playerView.pictureInPictureController
                    isPipActive = pipController?.isPictureInPictureActive ?? false
                } else if let playerViewController = playerViewController {
                    pipController = playerViewController.playerView.pictureInPictureController
                    isPipActive = pipController?.isPictureInPictureActive ?? false
                }

                // URL-string playlist: fetch the Delivery API response, harvest
                // drm.fairplay URLs into bridge state so the JWDRMContentKeyDataSource
                // can answer key requests, then load the parsed items. Calling
                // loadPlayerItemAt after loadPlaylist is what causes an active Cast
                // session to receive the new media — loadPlaylist alone does not.
                if let playlistUrlString = config["playlist"] as? String,
                   let playlistUrl = URL(string: playlistUrlString) {
                    if isPipActive {
                        setNewConfig(config: config)
                        return
                    }
                    fetchDeliveryAPIPlaylist(url: playlistUrl) { [weak self] items, _ in
                        guard let self = self, let items = items, !items.isEmpty else {
                            self?.onPlayerError?(["error": "Failed to load JW Platform playlist URL", "errorCode": -1])
                            return
                        }
                        if let playerViewController = self.playerViewController {
                            playerViewController.player.loadPlaylist(items: items)
                            playerViewController.player.loadPlayerItemAt(index: 0)
                            self.currentConfig = config
                        } else if let playerView = self.playerView {
                            playerView.player.loadPlaylist(items: items)
                            playerView.player.loadPlayerItemAt(index: 0)
                            self.currentConfig = config
                        } else {
                            self.setNewConfig(config: config)
                        }
                    }
                    return
                }

                var playlistArray = [JWPlayerItem]()

                if let playlist = config["playlist"] as? [Any] {
                    playlistArray = buildPlayerItems(from: playlist)
                }

                if let playerViewController = playerViewController {
                    // We must treat PiP mode differently and setup as a new config
                    // or else the player will become unresponsive
                    if isPipActive {
                        setNewConfig(config: config)
                    } else {
                        playerViewController.player.loadPlaylist(items: playlistArray)
                        currentConfig = config
                    }
                } else if let playerView = playerView {
                    // If you use player only, consider doing a simpliar check for PiP as above
                    playerView.player.loadPlaylist(items: playlistArray)
                    currentConfig = config
                } else {
                    setNewConfig(config: config)
                }
            } else {
                print("There are no differences.")
            }
        }
    }

    private var pendingPlayerConfig: [String: Any]?
    private var playerConfigTimeout: Timer?
    private let maxPendingTime: TimeInterval = 5.0 // Maximum time to wait for PiP to close
    private var isRecreatingPlayer: Bool = false // Prevents re-entrant calls during recreation
    
    @objc func recreatePlayerWithConfig(_ config: [String: Any]) {

        // Prevent re-entrant calls while player is being recreated
        if isRecreatingPlayer {
            print("Warning: Player recreation already in progress, queueing this config change")
            // Override any pending config with the latest one
            pendingPlayerConfig = config
            return
        }
        
        // Cancel any existing pending configuration
        if pendingPlayerConfig != nil {
            print("Warning: Overriding pending content switch")
            playerConfigTimeout?.invalidate()
            pendingPlayerConfig = nil
        }
        
        // Validate config
        guard !config.isEmpty else {
            print("Error: Empty config provided to recreatePlayerWithConfig")
            return
        }
        
        // 1. Handle PiP state (must exit PiP before any changes)
        var isPipActive = false
        var pipController: AVPictureInPictureController?
        
        if let playerView = playerView {
            pipController = playerView.pictureInPictureController
            isPipActive = pipController?.isPictureInPictureActive ?? false
        } else if let playerViewController = playerViewController {
            pipController = playerViewController.playerView.pictureInPictureController
            isPipActive = pipController?.isPictureInPictureActive ?? false
        }

        if isPipActive {
            guard let pipController = pipController else {
                print("Warning: PiP appears active but controller is nil, proceeding with direct switch")
                proceedWithConfigChange(config: config)
                return
            }
            
            pendingPlayerConfig = config
            
            // Set a timeout to prevent infinite waiting
            playerConfigTimeout = Timer.scheduledTimer(withTimeInterval: maxPendingTime, repeats: false) { [weak self] _ in
                guard let self = self else { return }
                print("Warning: PiP close timeout reached, forcing content switch")
                if let pendingConfig = self.pendingPlayerConfig {
                    self.pendingPlayerConfig = nil
                    self.proceedWithConfigChange(config: pendingConfig)
                }
            }
            
            // Attempt to stop PiP
            pipController.stopPictureInPicture()
            return
        }
        
        // 2. Handle fullscreen state (only exit if we need to recreate)
        let isFullscreen = playerViewController?.isFullScreen ?? false
        
        if isFullscreen && requiresPlayerRecreation(config) {
            // Only exit fullscreen if we need to recreate the player
            // For reconfiguration, fullscreen state will be preserved automatically
            print("Fullscreen active and recreation needed - exiting fullscreen first")
            pendingPlayerConfig = config
            
            // Set a timeout to prevent infinite waiting
            playerConfigTimeout = Timer.scheduledTimer(withTimeInterval: maxPendingTime, repeats: false) { [weak self] _ in
                guard let self = self else { return }
                print("Warning: Fullscreen exit timeout reached, forcing content switch")
                if let pendingConfig = self.pendingPlayerConfig {
                    self.pendingPlayerConfig = nil
                    self.proceedWithConfigChange(config: pendingConfig)
                }
            }
            
            // Exit fullscreen
            playerViewController?.dismiss(animated: true) { [weak self] in
                guard let self = self else { return }
                self.playerConfigTimeout?.invalidate()
                self.playerConfigTimeout = nil
                if let pendingConfig = self.pendingPlayerConfig {
                    self.pendingPlayerConfig = nil
                    self.proceedWithConfigChange(config: pendingConfig)
                }
            }
            return
        }
        
        // 3. No special state handling needed - proceed with config change
        // If in fullscreen and just reconfiguring, state will be preserved
        proceedWithConfigChange(config: config)
    }
    
    /// Determines the appropriate way to apply the config change
    private func proceedWithConfigChange(config: [String: Any]) {
        // Clear any pending timeout
        playerConfigTimeout?.invalidate()
        playerConfigTimeout = nil
        
        // Ensure we're on the main thread
        guard Thread.isMainThread else {
            DispatchQueue.main.async { [weak self] in
                self?.proceedWithConfigChange(config: config)
            }
            return
        }
        
        // Decide: recreate or reconfigure?
        if requiresPlayerRecreation(config) {
            print("Player recreation required - performing full recreation")
            completePlayerRecreation(config: config)
        } else {
            print("Reconfiguring existing player without recreation (optimized)")
            reconfigurePlayer(config: config)
        }
    }
    
    /// Determines if a config change requires full player recreation.
    /// Only returns true for changes that genuinely cannot be handled by reconfiguration.
    private func requiresPlayerRecreation(_ config: [String: Any]) -> Bool {
        // If no player exists, we need to create one
        guard playerViewController != nil || playerView != nil else {
            return true
        }
        
        // If no previous config, this is first-time setup
        guard let currentConfig = currentConfig else {
            return true
        }
        
        // Check for license changes (requires recreation).
        // Only compare when the new config explicitly carries a `license` key. A
        // missing key means "the integrator didn't re-send it on this swap" — e.g.
        // the native recreatePlayerWithConfig call passes only the fields that
        // changed, while the initial render merged in a license via the React
        // `config` prop. Treat absent-key as "same license" to avoid a spurious
        // full recreation that tears down the active cast session.
        if config.keys.contains("license") {
            let newLicense = config["license"] as? String
            let oldLicense = currentConfig["license"] as? String
            if newLicense != oldLicense {
                if newLicense != nil && oldLicense != nil {
                    print("License changed from '\(oldLicense!)' to '\(newLicense!)' - recreation required")
                    return true
                } else if newLicense == nil || oldLicense == nil {
                    print("License presence changed - recreation required")
                    return true
                }
            }
        }
        
        // Check for viewOnly mode changes (playerView vs playerViewController)
        let newViewOnly = config["viewOnly"] as? Bool ?? false
        let oldViewOnly = currentConfig["viewOnly"] as? Bool ?? false
        if newViewOnly != oldViewOnly {
            print("viewOnly mode changed - recreation required")
            return true
        }
        
        // All other changes can be handled by reconfiguration (optimized path!)
        print("iOS: Using reconfiguration path (optimized)")
        return false
    }
    
    /// Reconfigures the existing player with new settings without recreation.
    /// This is the preferred path for config updates as it preserves the player instance
    /// and maintains state (fullscreen, etc.), following JWPlayer SDK's design intent.
    private func reconfigurePlayer(config: [String: Any]) {
        guard let playerViewController = playerViewController else {
            // No player exists, need to create
            print("No player exists - falling back to recreation")
            completePlayerRecreation(config: config)
            return
        }
        
        // Prevent re-entrant calls during reconfiguration (Issue #192 - Error 180001)
        if isRecreatingPlayer {
            print("Warning: Reconfiguration already in progress, queueing this config change")
            pendingPlayerConfig = config
            return
        }
        
        isRecreatingPlayer = true

        // Preserve state
        let wasFullscreen = playerViewController.isFullScreen
        let currentState = playerViewController.player.getState()
        let wasPlaying = currentState == .playing
        
        // Parse config early
        let forceLegacyConfig = config["forceLegacyConfig"] as? Bool ?? false
        let playlistItemCallback = config["playlistItemCallbackEnabled"] as? Bool ?? false

        // Set license FIRST (before parsing config fully)
        let license = config["license"] as? String
        self.setLicense(license: license)

        // Handle audio session for background/PiP
        // Read each key on its own: either may be set without the other.
        let previousBackgroundAudio = backgroundAudioEnabled
        if let bae = config["backgroundAudioEnabled"] as? Bool { backgroundAudioEnabled = bae }
        if let pe = config["pipEnabled"] as? Bool { pipEnabled = pe }

        if backgroundAudioEnabled || pipEnabled {
            let category = config["category"] != nil ? config["category"] as? String : "playback"
            let categoryOptions = config["categoryOptions"] as? [String]
            let mode = config["mode"] as? String
            self.initAudioSession(category: category, categoryOptions: categoryOptions, mode: mode)
        } else {
            self.deinitAudioSession()
        }
        self.applyNotificationButtons(from: config, backgroundAudioChanged: previousBackgroundAudio != backgroundAudioEnabled)

        // Handle DRM parameters (update bridge vars for local playback DRM callbacks)
        processSpcUrl = config["processSpcUrl"] as? String
        fairplayCertUrl = config["certificateUrl"] as? String
        contentUUID = config["contentUUID"] as? String

        // Handle legacy DRM in playlist
        if forceLegacyConfig {
            if let playlist = config["playlist"] as? [AnyObject] {
                let item = playlist.first
                if let itemMap = item as? [String: Any] {
                    if itemMap["processSpcUrl"] != nil {
                        processSpcUrl = itemMap["processSpcUrl"] as? String
                    }
                    if itemMap["certificateUrl"] != nil {
                        fairplayCertUrl = itemMap["certificateUrl"] as? String
                    }
                }
            }
        }

        // When actively casting, prefer loadPlaylist over configurePlayer.
        // configurePlayer reinitializes the player and drops the active Cast session;
        // loadPlaylist keeps the session alive and the new content — including its
        // DRM sources and userInfo — flows through to the receiver automatically.
        if isActivelyCasting {
            print("Casting active - using loadPlaylist to preserve cast session")

            let loadItems: ([JWPlayerItem]) -> Void = { [weak self] items in
                guard let self = self, let playerViewController = self.playerViewController else {
                    self?.isRecreatingPlayer = false
                    return
                }
                guard !items.isEmpty else {
                    print("Error: No valid playlist items found in config during cast")
                    self.isRecreatingPlayer = false
                    return
                }
                self.currentConfig = config
                playerViewController.player.loadPlaylist(items: items)
                // loadPlaylist alone queues the items but does not push the new
                // media to an active Cast receiver. loadPlayerItemAt forces the
                // swap to take effect so the receiver picks up the new content.
                playerViewController.player.loadPlayerItemAt(index: 0)
                if playlistItemCallback {
                    self.setupPlaylistItemCallback(on: playerViewController.player)
                }
                print("Playlist loaded during cast session (items: \(items.count))")
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
                    guard let self = self else { return }
                    self.isRecreatingPlayer = false
                    if let queuedConfig = self.pendingPlayerConfig {
                        print("Processing queued config change after cast loadPlaylist")
                        self.pendingPlayerConfig = nil
                        self.recreatePlayerWithConfig(queuedConfig)
                    }
                }
            }

            // Delivery API URL string: use the shared helper so cast reconfigure
            // also harvests FairPlay URLs into bridge state (needed if the session
            // is later disconnected from cast and playback resumes locally).
            if let playlistUrlString = config["playlist"] as? String,
               let playlistUrl = URL(string: playlistUrlString) {
                fetchDeliveryAPIPlaylist(url: playlistUrl) { [weak self] items, _ in
                    guard let items = items, !items.isEmpty else {
                        self?.onPlayerError?(["error": "Failed to load JW Platform playlist URL", "errorCode": -1])
                        self?.isRecreatingPlayer = false
                        return
                    }
                    loadItems(items)
                }
                return
            }

            // Prefer JWJSONParser.playlistItems(from:) — it parses the JW Platform Delivery API
            // playlist format including DRM sources and credentials, which getPlayerItem drops.
            // Fall back to the per-item builder on serialization or parse failure so non-DRM
            // playlists constructed from arbitrary JS dicts still work.
            var playlistArray: [JWPlayerItem] = []
            if let playlist = config["playlist"] as? [[String: Any]],
               let jsonData = try? JSONSerialization.data(withJSONObject: playlist, options: []),
               let parsed = try? JWJSONParser.playlistItems(from: jsonData),
               !parsed.isEmpty {
                playlistArray = parsed
            } else if let playlist = config["playlist"] as? [[String: Any]] {
                playlistArray = buildPlayerItems(from: playlist)
            }

            loadItems(playlistArray)
            return
        }

        // URL-string playlist: fetch the Delivery API response (harvests
        // drm.fairplay URLs into bridge state), build JWPlayerConfiguration
        // directly from the parsed items, then re-enter reconfigure with
        // the pre-built config. We avoid toJSONObject round-tripping since
        // JWJSONParser.config can't re-parse that internal format, and we
        // skip recursion so the harvested DRM URLs don't get wiped by any
        // top-level key reads downstream.
        // forceLegacyConfig expects the legacy builder's wiring (advertising,
        // related, autostart, etc.) which this path doesn't carry. Defer to a
        // full recreation so setNewConfig's URL path + preBuiltConfig can run
        // through setupPlayerViewController with the correct branch.
        if let playlistUrlString = config["playlist"] as? String,
           let playlistUrl = URL(string: playlistUrlString) {
            if forceLegacyConfig {
                completePlayerRecreation(config: config)
                return
            }
            fetchDeliveryAPIPlaylist(url: playlistUrl) { [weak self] items, _ in
                guard let self = self, let items = items, !items.isEmpty,
                      let preBuilt = try? JWPlayerConfigurationBuilder().playlist(items: items).build() else {
                    self?.onPlayerError?(["error": "Failed to load JW Platform playlist URL", "errorCode": -1])
                    self?.isRecreatingPlayer = false
                    return
                }
                guard let playerViewController = self.playerViewController else {
                    self.isRecreatingPlayer = false
                    return
                }
                playerViewController.player.stop()
                self.currentConfig = config
                playerViewController.player.configurePlayer(with: preBuilt)
                if playlistItemCallback {
                    self.setupPlaylistItemCallback(on: playerViewController.player)
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
                    guard let self = self else { return }
                    self.isRecreatingPlayer = false
                    if let queuedConfig = self.pendingPlayerConfig {
                        self.pendingPlayerConfig = nil
                        self.recreatePlayerWithConfig(queuedConfig)
                    }
                }
            }
            return
        }

        // Non-casting path: stop playback and reconfigure the player
        playerViewController.player.stop()

        // Build new configuration
        do {
            let playerConfig: JWPlayerConfiguration

            if forceLegacyConfig {
                playerConfig = try getPlayerConfiguration(config: config)
            } else {
                guard let data = try? JSONSerialization.data(withJSONObject: config, options: .prettyPrinted),
                      let jwConfig = try? JWJSONParser.config(from: data) else {
                    print("Failed to parse config - falling back to recreation")
                    completePlayerRecreation(config: config)
                    return
                }
                playerConfig = jwConfig
            }

            // Update stored config
            currentConfig = config

            // Reconfigure existing player (this is the key optimization!)
            playerViewController.player.configurePlayer(with: playerConfig)

            // Setup playlist item callback if needed
            if playlistItemCallback {
                setupPlaylistItemCallback(on: playerViewController.player)
            }

            // Fullscreen state is automatically preserved by the view controller
            // No need to manually restore it
            print("Player reconfigured successfully (fullscreen: \(wasFullscreen))")

            // Clear the reconfiguration flag after a delay to ensure SDK completes initialization
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
                guard let self = self else { return }
                self.isRecreatingPlayer = false

                // If there's a queued config change, process it now
                if let queuedConfig = self.pendingPlayerConfig {
                    print("Processing queued config change after reconfiguration")
                    self.pendingPlayerConfig = nil
                    self.recreatePlayerWithConfig(queuedConfig)
                }
            }

        } catch {
            print("Error during reconfiguration: \(error) - falling back to recreation")
            isRecreatingPlayer = false  // Clear flag before fallback
            completePlayerRecreation(config: config)
        }
    }
    
    /// Performs full player recreation (destroy + create).
    /// This is the expensive path and should only be used when truly necessary.
    private func completePlayerRecreation(config: [String: Any]) {
        // Ensure we're on the main thread
        guard Thread.isMainThread else {
            DispatchQueue.main.async { [weak self] in
                self?.completePlayerRecreation(config: config)
            }
            return
        }
        
        // Set flag to prevent re-entrant calls
        isRecreatingPlayer = true
        
        // 1. Stop current playback safely
        if let playerView = playerView {
            let state = playerView.player.getState()
            if state == .playing || state == .buffering {
                playerView.player.stop()
            }
        } else if let playerViewController = playerViewController {
            let state = playerViewController.player.getState()
            if state == .playing || state == .buffering {
                playerViewController.player.stop()
            }
        }

        // Track whether we need to re-establish casting after recreation
        let wasCasting = isActivelyCasting

        // 2. Destroy current player
        dismissPlayerViewController()
        removePlayerView()

        // 3. Create new player with new config
        setNewConfig(config: config)

        // 4. Clear the recreation flag after a delay to ensure setup completes
        // The iOS SDK needs time to finish initialization
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
            guard let self = self else { return }
            self.isRecreatingPlayer = false

            #if USE_GOOGLE_CAST
            // If we were casting, the old castController's player reference is stale.
            // Re-create the castController with the new player so casting can resume.
            // Note: full recreation (license/viewOnly change) will interrupt the cast
            // session. The user may need to re-initiate casting.
            if wasCasting {
                self.castController = nil
                if let player = (self.playerView?.player ?? self.playerViewController?.player) as? JWPlayer {
                    self.castController = JWCastController(player: player)
                    self.castController.delegate = self
                    print("Cast controller recreated after full player recreation")
                }
            }
            #endif

            // If there's a queued config change, process it now
            if let queuedConfig = self.pendingPlayerConfig {
                print("Processing queued config change")
                self.pendingPlayerConfig = nil
                self.recreatePlayerWithConfig(queuedConfig)
            }
        }
    }

    func setNewConfig(config: [String : Any]) {
        // URL-string playlist: fetch the JW Platform Delivery API response, harvest
        // drm.fairplay URLs into bridge state, build JWPlayerConfiguration directly
        // from the parsed items (skipping a JSON round-trip that JWJSONParser.config
        // can't digest), and hand it to the synchronous setup path. preBuiltConfig
        // also signals "don't overwrite the harvested DRM URLs from top-level keys".
        if let playlistUrlString = config["playlist"] as? String,
           let playlistUrl = URL(string: playlistUrlString) {
            fetchDeliveryAPIPlaylist(url: playlistUrl) { [weak self] items, _ in
                guard let self = self, let items = items, !items.isEmpty else {
                    self?.onPlayerError?(["error": "Failed to load JW Platform playlist URL", "errorCode": -1])
                    return
                }
                let preBuilt: JWPlayerConfiguration?
                do {
                    preBuilt = try JWPlayerConfigurationBuilder().playlist(items: items).build()
                } catch {
                    self.onPlayerError?(["error": "Failed to build player configuration: \(error.localizedDescription)", "errorCode": -1])
                    return
                }
                self.setNewConfigInternal(config: config, preBuiltConfig: preBuilt)
            }
            return
        }
        setNewConfigInternal(config: config, preBuiltConfig: nil)
    }

    private func setNewConfigInternal(config: [String : Any], preBuiltConfig: JWPlayerConfiguration?) {
        let forceLegacyConfig = config["forceLegacyConfig"] as? Bool?
        let playlistItemCallback = config["playlistItemCallbackEnabled"] as? Bool?
        let jwConfig: JWPlayerConfiguration? = {
            if let preBuiltConfig = preBuiltConfig { return preBuiltConfig }
            let data:Data! = try? JSONSerialization.data(withJSONObject: config, options:.prettyPrinted)
            return try? JWJSONParser.config(from: data)
        }()

        currentConfig = config

        if !settingConfig {
            pendingConfig = false
            settingConfig = true

            let license = config["license"] as? String
            self.setLicense(license: license)

            // Read each key on its own: either may be set without the other.
            let previousBackgroundAudio = backgroundAudioEnabled
            if let bae = config["backgroundAudioEnabled"] as? Bool { backgroundAudioEnabled = bae }
            if let pe = config["pipEnabled"] as? Bool { pipEnabled = pe }

            if backgroundAudioEnabled || pipEnabled {
                let category = config["category"] != nil ? config["category"] as? String : "playback" // default category for playback
                let categoryOptions = config["categoryOptions"] as? [String]
                let mode = config["mode"] as? String

                self.initAudioSession(category: category, categoryOptions: categoryOptions, mode: mode)
            } else {
                self.deinitAudioSession()
            }
            self.applyNotificationButtons(from: config, backgroundAudioChanged: previousBackgroundAudio != backgroundAudioEnabled)

            // Pull out top level iOS DRM values from config if present
            // This is most often used in non-legacy configs using JWP DRM solutions.
            // Skip this on the URL-playlist (preBuiltConfig) path — fetchDeliveryAPIPlaylist
            // already harvested drm.fairplay credentials into these properties and the
            // top-level keys won't be populated in that shape of config.
            if preBuiltConfig == nil {
                processSpcUrl = config["processSpcUrl"] as? String
                fairplayCertUrl = config["certificateUrl"] as? String
                contentUUID = config["contentUUID"] as? String
            }
            
            if forceLegacyConfig == true {
                // Dangerous: check playlist for processSpcUrl / fairplayCertUrl in playlist
                // Only checks first playlist item as multi-item DRM playlists are ill advised
                if let playlist = config["playlist"] as? [AnyObject] {
                    let item = playlist.first
                    if let itemMap = item as? [String: Any] {
                        if itemMap["processSpcUrl"] != nil {
                            processSpcUrl = itemMap["processSpcUrl"] as? String
                        }
                        if itemMap["certificateUrl"] != nil {
                            fairplayCertUrl = itemMap["certificateUrl"] as? String
                        }
                    }
                }
            }

            do {
                let viewOnly = config["viewOnly"] as? Bool
                // Branch on the legacy path first so its setup does not depend on the
                // non-legacy JSON parser succeeding. Only build the resolved config
                // (from a URL-fetch preBuilt or JWJSONParser output) when we actually
                // need it. Mirrors the ordering in reconfigurePlayer.
                if forceLegacyConfig == true && preBuiltConfig == nil {
                    let legacyConfig = try self.getPlayerConfiguration(config: config)
                    if viewOnly == true {
                        self.setupPlayerView(config: config, playerConfig: legacyConfig)
                    } else {
                        self.setupPlayerViewController(config: config, playerConfig: legacyConfig)
                    }
                } else {
                    guard let resolvedConfig = preBuiltConfig ?? jwConfig else {
                        print("Failed to build JWPlayerConfiguration from config")
                        settingConfig = false
                        return
                    }
                    if viewOnly == true {
                        self.setupPlayerView(config: config, playerConfig: resolvedConfig)
                    } else {
                        self.setupPlayerViewController(config: config, playerConfig: resolvedConfig)
                    }
                }

                if playlistItemCallback == true {
                    self.setupPlaylistItemCallback(on: viewOnly == true ? playerView?.player : playerViewController?.player)
                }

            } catch {
                print(error)
            }
        } else {
            pendingConfig = true
        }
    }

    @objc func setControls(_ controls:Bool) {
        if let playerViewControllerView = playerViewController?.view {
            self.toggleUIGroup(view: playerViewControllerView, name: "JWPlayerKit.InterfaceView", ofSubview: nil, show: controls)
        }
    }

    func setupPlaylistItemCallback(on player: JWPlayerProtocol?) {
        hasTriggeredFirstPlaylistItemCallback = false
        player?.setPlaylistItemCallback { [weak self] item, index, completion in
            print("setPlaylistItemCallback called with index \(index)")
            guard let self = self else {
                print("setPlaylistItemCallback: self is nil, resuming normally")
                completion(item)
                return
            }
            
            // Skip only the very first callback after initial setup
            if !self.hasTriggeredFirstPlaylistItemCallback {
                print("Skipping first onBeforeNextPlaylistItem callback for initial video load")
                self.hasTriggeredFirstPlaylistItemCallback = true
                completion(item)
                return
            }

            if let onBeforeNextPlaylistItem = self.onBeforeNextPlaylistItem {
                print("Storing completion handler and triggering onBeforeNextPlaylistItem")
                // Store the completion handler first, before any other operations
                self.onBeforeNextPlaylistItemCompletion = completion
                print("Completion handler stored: \(self.onBeforeNextPlaylistItemCompletion != nil)")

                do {
                    let data = try JSONSerialization.data(withJSONObject: item.toJSONObject(), options: [.prettyPrinted])
                    let jsonString = String(data: data, encoding: .utf8) ?? "{}"

                    print("Triggering onBeforeNextPlaylistItem with index \(index)")
                    print("Completion handler before event: \(self.onBeforeNextPlaylistItemCompletion != nil)")

                    // Pass the playlist item to the React Native side
                    onBeforeNextPlaylistItem([
                        "playlistItem": jsonString,
                        "index": index
                    ])
                    print("Completion handler after event: \(self.onBeforeNextPlaylistItemCompletion != nil)")
                
                } catch {
                    print("Error serializing playlist item: \(error)")
                    self.onBeforeNextPlaylistItemCompletion?(item) // Call completion handler directly on error
                    self.onBeforeNextPlaylistItemCompletion = nil
                    // Apply any deferred config change
                    if let pendingConfig = self.pendingConfigAfterPlaylistItemCallback {
                        self.pendingConfigAfterPlaylistItemCallback = nil
                        self.setConfig(pendingConfig)
                    }
                }
            } else {
                print("No onBeforeNextPlaylistItem handler set, calling completion directly")
                completion(item)
            }
        }
    }

    // MARK: - RNJWPlayer styling

    func colorWithHexString(hex:String!) -> UIColor! {
        var cString = hex.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()

        // String should be 6 or 8 characters
        if cString.count < 6 {
            return UIColor.gray
        }

        // Strip 0X if it appears
        if cString.hasPrefix("0X") {
            cString = String(cString.dropFirst(2))
        }

        if cString.count != 6 {
            return UIColor.gray
        }

        // Separate into r, g, b substrings
        let startIndex = cString.startIndex
        let endIndex = cString.index(startIndex, offsetBy: 2)
        let rString = String(cString[startIndex..<endIndex])

        let startIndexG = cString.index(startIndex, offsetBy: 2)
        let endIndexG = cString.index(startIndexG, offsetBy: 2)
        let gString = String(cString[startIndexG..<endIndexG])

        let startIndexB = cString.index(startIndexG, offsetBy: 2)
        let endIndexB = cString.index(startIndexB, offsetBy: 2)
        let bString = String(cString[startIndexB..<endIndexB])

        // Scan values
        var r: UInt64 = 0, g: UInt64 = 0, b: UInt64 = 0
        Scanner(string: rString).scanHexInt64(&r)
        Scanner(string: gString).scanHexInt64(&g)
        Scanner(string: bString).scanHexInt64(&b)

        return UIColor(
            red: CGFloat(r) / 255.0,
            green: CGFloat(g) / 255.0,
            blue: CGFloat(b) / 255.0,
            alpha: 1.0
        )
    }

    func setStyling(styling: [String: Any]) {
        let skinStylingBuilder = JWPlayerSkinBuilder()

        let colors: AnyObject! = styling["colors"] as AnyObject
        if let colorsDict = colors as? [String: AnyObject] {
            let timeSlider: AnyObject! = colorsDict["timeslider"] as AnyObject
            if let timeSliderDict = timeSlider as? [String: AnyObject] {
                let timeSliderStyleBuilder = JWTimeSliderStyleBuilder()

                if let progress = timeSliderDict["progress"] as? String {
                    timeSliderStyleBuilder.minimumTrackColor(self.colorWithHexString(hex: progress))
                }

                if let rail = timeSliderDict["rail"] as? String {
                    timeSliderStyleBuilder.maximumTrackColor(self.colorWithHexString(hex: rail))
                }

                if let thumb = timeSliderDict["thumb"] as? String {
                    timeSliderStyleBuilder.thumbColor(self.colorWithHexString(hex: thumb))
                }

                // Build the time slider style and set it in the skin styling builder
                do {
                    let timeSliderStyle: JWTimeSliderStyle = try timeSliderStyleBuilder.build()
                    skinStylingBuilder.timeSliderStyle(timeSliderStyle)
                } catch let error {
                    // Handle error when building time slider style
                    print("Error building time slider style: \(error.localizedDescription)")
                }

                let buttons: AnyObject! = colorsDict["buttons"] as AnyObject
                if let buttonsColor = buttons as? String {
                    skinStylingBuilder.buttonsColor(self.colorWithHexString(hex: buttonsColor))
                }

                let backgroundColor: AnyObject! = colorsDict["backgroundColor"] as AnyObject
                if let bgColor = backgroundColor as? String {
                    skinStylingBuilder.backgroundColor(self.colorWithHexString(hex: bgColor))
                }

                let fontColor: AnyObject! = colorsDict["fontColor"] as AnyObject
                if let fontColorValue = fontColor as? String {
                    skinStylingBuilder.fontColor(self.colorWithHexString(hex: fontColorValue))
                }
            }
        }

        let font: AnyObject! = styling["font"] as AnyObject
        if let fontDict = font as? [String: AnyObject] {
            let name: AnyObject! = fontDict["name"] as AnyObject
            let size: AnyObject! = fontDict["size"] as AnyObject

            if let fontName = name as? String, let fontSize = size as? CGFloat {
                skinStylingBuilder.font(UIFont(name: fontName, size: fontSize)!)
            }
        }

        let showTitle: AnyObject! = styling["displayTitle"] as AnyObject
        if let titleVisible = showTitle as? Bool {
            skinStylingBuilder.titleIsVisible(titleVisible)
        }

        let showDesc: AnyObject! = styling["displayDescription"] as AnyObject
        if let descVisible = showDesc as? Bool {
            skinStylingBuilder.descriptionIsVisible(descVisible)
        }

        let capStyle: AnyObject! = styling["captionsStyle"] as AnyObject
        if let capStyleDict = capStyle as? [String: AnyObject] {
            let capStyleBuilder: JWCaptionStyleBuilder! = JWCaptionStyleBuilder()

            let font: AnyObject! = capStyleDict["font"] as AnyObject
            if let fontDict = font as? [String: AnyObject] {
                let name: AnyObject! = fontDict["name"] as AnyObject
                let size: AnyObject! = fontDict["size"] as AnyObject
                if let fontName = name as? String, let fontSize = size as? CGFloat {
                    capStyleBuilder.font(UIFont(name: fontName, size: fontSize)!)
                }
            }

            let fontColor: AnyObject! = capStyleDict["fontColor"] as AnyObject
            if let fontColorString = fontColor as? String {
                capStyleBuilder.fontColor(self.colorWithHexString(hex: fontColorString))
            }

            let backgroundColor: AnyObject! = capStyleDict["backgroundColor"] as AnyObject
            if let bgColorString = backgroundColor as? String {
                capStyleBuilder.backgroundColor(self.colorWithHexString(hex: bgColorString))
            }

            let highlightColor: AnyObject! = capStyleDict["highlightColor"] as AnyObject
            if let highlightColorString = highlightColor as? String {
                capStyleBuilder.highlightColor(self.colorWithHexString(hex: highlightColorString))
            }

            let edgeStyle: AnyObject! = capStyleDict["edgeStyle"] as AnyObject
            if let edgeStyleString = edgeStyle as? String {
                capStyleBuilder.edgeStyle(RCTConvert.JWCaptionEdgeStyle(edgeStyleString))
            }
            
            do {
                let captionStyle = try capStyleBuilder.build()
                skinStylingBuilder.captionStyle(captionStyle)
            } catch let error {
                // Handle error when building time slider style
                print("Error building caption style: \(error.localizedDescription)")
            }
        }

        let menuStyle: AnyObject! = styling["menuStyle"] as AnyObject
        if let menuStyleDict = menuStyle as? [String: AnyObject] {
            let menuStyleBuilder: JWMenuStyleBuilder! = JWMenuStyleBuilder()

            if let font = menuStyleDict["font"] as? [String: AnyObject],
                let name = font["name"] as? String,
                let size = font["size"] as? CGFloat {
                menuStyleBuilder.font(UIFont(name: name, size: size)!)
            }

            if let fontColorString = menuStyleDict["fontColor"] as? String {
                menuStyleBuilder.fontColor(self.colorWithHexString(hex: fontColorString))
            }

            if let backgroundColorString = menuStyleDict["backgroundColor"] as? String {
                menuStyleBuilder.backgroundColor(self.colorWithHexString(hex: backgroundColorString))
            }
            
            do {
                let jwMenuStyle = try menuStyleBuilder.build()
                skinStylingBuilder.menuStyle(jwMenuStyle)
            } catch let error {
                // Handle error when building time slider style
                print("Error building menu style: \(error.localizedDescription)")
            }
        }

        // TODO this was broken when using `.playlist(string)`
        do {
            let skinStyling = try skinStylingBuilder.build()
            DispatchQueue.main.async { [weak self] in
                // The view may have been torn down before this block runs.
                guard let self = self, let pvc = self.playerViewController else { return }
                pvc.styling = skinStyling
            }
        } catch {
            print(error)
        }
    }

    // MARK: - RNJWPlayer config helpers

    /// Builds items from a JS playlist array. An entry that is not an object or fails to build
    /// is dropped, logged, and reported through `onPlayerWarning`.
    func buildPlayerItems(from entries: [Any]) -> [JWPlayerItem] {
        var items = [JWPlayerItem]()
        for (index, entry) in entries.enumerated() {
            guard let itemDict = entry as? [String: Any] else {
                print("Playlist item \(index) skipped: not an object")
                onPlayerWarning?(["warning": "Playlist item \(index) skipped: not an object", "code": 0])
                continue
            }
            do {
                items.append(try getPlayerItem(item: itemDict))
            } catch {
                let detail = (error as NSError).userInfo["description"] as? String ?? error.localizedDescription
                print("Playlist item \(index) skipped: \(error)")
                onPlayerWarning?(["warning": "Playlist item \(index) skipped: \(detail)",
                                  "code": abs((error as NSError).code)])
            }
        }
        return items
    }

    func getPlayerItem(item: [String: Any]) throws -> JWPlayerItem {
        let itemBuilder = JWPlayerItemBuilder()

        if let newFile = item["file"] as? String,
           let url = URL(string: newFile) {

            if url.scheme != nil && url.host != nil {
                itemBuilder.file(url)
            } else {
                if let encodedString = newFile.addingPercentEncoding(withAllowedCharacters: .urlFragmentAllowed),
                   let encodedUrl = URL(string: encodedString) {
                    itemBuilder.file(encodedUrl)
                }
            }
        }

        // Process sources
        if let itemSources = item["sources"] as? [AnyObject], !itemSources.isEmpty {
            var sourcesArray = [JWVideoSource]()
            
            for source in itemSources.compactMap({ $0 as? [String: Any] }) {
                if let file = source["file"] as? String,
                   let fileURL = URL(string: file) {
                    
                    let sourceBuilder = JWVideoSourceBuilder()
                    sourceBuilder.file(fileURL)
                    // The SDK requires a label; JS may omit it.
                    sourceBuilder.label(source["label"] as? String ?? "")
                    sourceBuilder.defaultVideo(source["default"] as? Bool ?? false)
                    
                    if let sourceItem = try? sourceBuilder.build() {
                        sourcesArray.append(sourceItem)
                    }
                }
            }
            
            itemBuilder.videoSources(sourcesArray)
        }

        // Process other properties
        if let mediaId = (item["mediaId"] as? String) ?? (item["mediaid"] as? String) {
             itemBuilder.mediaId(mediaId)
        }

        if let userInfo = item["userInfo"] as? Dictionary<String, Any> {
            itemBuilder.userInfo(userInfo)
        }

        if let title = item["title"] as? String {
            itemBuilder.title(title)
        }

        if let description = item["description"] as? String {
            itemBuilder.description(description)
        }

        // VoiceOver overrides for the title / description shown in the player UI.
        // Only meaningful when the SDK's own UI renders them (not viewOnly).
        if let titleAccessibilityLabel = item["titleAccessibilityLabel"] as? String {
            itemBuilder.titleAccessibilityLabel(titleAccessibilityLabel)
        }

        if let titleAccessibilityHint = item["titleAccessibilityHint"] as? String {
            itemBuilder.titleAccessibilityHint(titleAccessibilityHint)
        }

        if let descriptionAccessibilityLabel = item["descriptionAccessibilityLabel"] as? String {
            itemBuilder.descriptionAccessibilityLabel(descriptionAccessibilityLabel)
        }

        if let descriptionAccessibilityHint = item["descriptionAccessibilityHint"] as? String {
            itemBuilder.descriptionAccessibilityHint(descriptionAccessibilityHint)
        }

        if let image = item["image"] as? String, let imageURL = URL(string: image) {
            itemBuilder.posterImage(imageURL)
        }

        if let startTime = item["startTime"] as? Double {
            itemBuilder.startTime(startTime)
        }

        // "_nativeLiveSyncDuration" is the key the SDK writes when serializing an
        // item back out (e.g. in playlist-item event payloads), so accept both to
        // survive a round-trip through getPlayerItem.
        if let liveSyncDuration = (item["liveSyncDuration"] ?? item["_nativeLiveSyncDuration"]) as? Double {
            itemBuilder.liveSyncDuration(liveSyncDuration)
        }

        if let recommendations = item["recommendations"] as? String, let recURL = URL(string: recommendations) {
            itemBuilder.recommendations(recURL)
        }

        // Process tracks
        if let tracksItem = item["tracks"] as? [AnyObject], !tracksItem.isEmpty {
            var tracksArray = [JWMediaTrack]()
            
            for trackItem in tracksItem.compactMap({ $0 as? [String: Any] }) {
                // Thumbnail and chapter tracks are not captions.
                let kind = (trackItem["kind"] as? String)?.lowercased()
                if kind == "thumbnails" || kind == "chapters" { continue }

                if let file = trackItem["file"] as? String,
                   let fileURL = URL(string: file) {
                    
                    let trackBuilder = JWCaptionTrackBuilder()
                    trackBuilder.file(fileURL)
                    trackBuilder.label(trackItem["label"] as? String ?? "")
                    trackBuilder.defaultTrack(trackItem["default"] as? Bool ?? false)
                    
                    if let track = try? trackBuilder.build() {
                        tracksArray.append(track)
                    }
                }
            }
            
            itemBuilder.mediaTracks(tracksArray)
        }

        // Process adSchedule
        if let adsItem = item["adSchedule"] as? [AnyObject], !adsItem.isEmpty {
            var adsArray = [JWAdBreak]()

            for adItem in adsItem.compactMap({ $0 as? [String: Any] }) {
                if let offsetString = adItem["offset"] as? String,
                   let tag = adItem["tag"] as? String,
                   let tagURL = URL(string: tag) ?? URL(string: tag.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""),
                   let offset = JWAdOffset.from(string: offsetString) {
                    let adBreakBuilder = JWAdBreakBuilder()
                    adBreakBuilder.offset(offset)
                    adBreakBuilder.tags([tagURL])

                    if let adBreak = try? adBreakBuilder.build() {
                        adsArray.append(adBreak)
                    }
                }
            }

            if !adsArray.isEmpty {
                itemBuilder.adSchedule(breaks: adsArray)
            }
        }

        // Process adVmap
        if let adVmap = item["adVmap"] as? String, let adVmapURL = URL(string: adVmap) {
            itemBuilder.adSchedule(vmapURL: adVmapURL)
        }

        let playerItem = try itemBuilder.build()

        return playerItem

    }

    func getPlayerConfiguration(config: [String: Any]) throws -> JWPlayerConfiguration {
        let configBuilder:JWPlayerConfigurationBuilder! = JWPlayerConfigurationBuilder()

        var playlistArray = [JWPlayerItem]()

        if let playlist = config["playlist"] as? [[String: Any]] {
            playlistArray = buildPlayerItems(from: playlist)
            configBuilder.playlist(items: playlistArray)
        }

        if let autostart = config["autostart"] as? Bool {
            configBuilder.autostart(autostart)
        }

        if let repeatContent = config["repeat"] as? Bool, repeatContent {
            configBuilder.repeatContent(repeatContent)
        }

        if let preload = config["preload"] as? String {
            configBuilder.preload(RCTConvert.JWPreload(preload))
        }

        if let related = config["related"] as? [String: Any] {
            let relatedBuilder = JWRelatedContentConfigurationBuilder()

            relatedBuilder.onClick(RCTConvert.JWRelatedOnClick(related["onClick"] as! String))
            relatedBuilder.onComplete(RCTConvert.JWRelatedOnComplete(related["onComplete"] as! String))
            relatedBuilder.heading(related["heading"] as! String)
            relatedBuilder.url(URL(string: related["url"] as? String ?? "")!)
            relatedBuilder.autoplayMessage(related["autoplayMessage"] as! String)
            relatedBuilder.autoplayTimer(related["autoplayTimer"] as? Int ?? 0)

            let relatedContent = relatedBuilder.build()
            configBuilder.related(relatedContent)
        }

        if let ads = config["advertising"] as? [String: Any] {
            var advertisingConfig: JWAdvertisingConfig?

            var jwAdClient = JWAdClient.unknown
            if let adClientString = ads["adClient"] as? String ?? ads["client"] as? String {
                jwAdClient = RCTConvert.JWAdClient(adClientString)
            }

            switch jwAdClient {
            case .JWPlayer:
                advertisingConfig = RNJWPlayerAds.configureVAST(with: ads)
            case .GoogleIMA:
                advertisingConfig = RNJWPlayerAds.configureIMA(with: ads)
            case .GoogleIMADAI:
                advertisingConfig = RNJWPlayerAds.configureIMADAI(with: ads)
            default:
                advertisingConfig = RNJWPlayerAds.configureVAST(with: ads)
                break
            }

            if (advertisingConfig != nil) {
                configBuilder.advertising(advertisingConfig!)
            }

            // OMID only attaches to the JW VAST client, which is also the fallback above.
            let isVAST = jwAdClient != .GoogleIMA && jwAdClient != .GoogleIMADAI
            if isVAST, advertisingConfig != nil, let omidConfig = RNJWPlayerAds.configureOMID(with: ads) {
                configBuilder.adTracker(omidConfig)
            }
        }

        let playerConfig = try configBuilder.build()

        return playerConfig
    }

    // MARK: - JWPlayer View Controller helpers

    func setupPlayerViewController(config: [String: Any], playerConfig: JWPlayerConfiguration) {
        if playerViewController == nil {
            playerViewController = RNJWPlayerViewController()
            playerViewController.parentView = self
            
            DispatchQueue.main.async { [weak self] in
                // The view may have been torn down before this block runs.
                guard let self = self, let pvc = self.playerViewController else { return }
                if self.reactViewController() != nil {
                    self.reactViewController()!.addChild(pvc)
                    pvc.didMove(toParent: self.reactViewController())
                } else {
                    self.reactAddController(toClosestParent: pvc)
                }
            }
            
            playerViewController.view.frame = self.frame
            self.addSubview(playerViewController.view)
            playerViewController.setDelegates()
            // The player only exists once the controller's view has loaded.
            applyFriendlyObstructions(to: playerViewController.player)
        }

        if let ib = config["interfaceBehavior"] as? String {
            interfaceBehavior = RCTConvert.JWInterfaceBehavior(ib)
        }

        if let interfaceFadeDelay = config["interfaceFadeDelay"] as? NSNumber {
            playerViewController.interfaceFadeDelay = interfaceFadeDelay.doubleValue
        }

        if let forceFullScreenOnLandscape = config["fullScreenOnLandscape"] as? Bool {
            playerViewController.forceFullScreenOnLandscape = forceFullScreenOnLandscape
        }

        if let forceLandscapeOnFullScreen = config["landscapeOnFullScreen"] as? Bool {
            playerViewController.forceLandscapeOnFullScreen = forceLandscapeOnFullScreen
        }

        if let enableLockScreenControls = config["enableLockScreenControls"] as? Bool {
            playerViewController.enableLockScreenControls = enableLockScreenControls && backgroundAudioEnabled
        }

        if let allowsPictureInPicturePlayback = config["allowsPictureInPicturePlayback"] as? Bool {
            playerViewController.allowsPictureInPicturePlayback = allowsPictureInPicturePlayback
        }

        if let styling = config["styling"] as? [String: Any] {
            self.setStyling(styling: styling)
        }

        if let nextUpStyle = config["nextUpStyle"] as? [String: Any] {
            let nextUpBuilder = JWNextUpStyleBuilder()

            if let offsetSeconds = nextUpStyle["offsetSeconds"] as? Double {
                nextUpBuilder.timeOffset(seconds: offsetSeconds)
            }

            if let offsetPercentage = nextUpStyle["offsetPercentage"] as? Double {
                nextUpBuilder.timeOffset(seconds: offsetPercentage)
            }

            do {
                playerViewController.nextUpStyle = try nextUpBuilder.build()
            } catch {
                print(error)
            }
        }

    //    playerViewController.adInterfaceStyle
    //    playerViewController.logo
    //    playerView.videoGravity = 0;
    //    playerView.captionStyle

        if let offlineMsg = config["offlineMessage"] as? String {
            playerViewController.offlineMessage = offlineMsg
        }

        if let offlineImg = config["offlineImage"] as? String {
            if let imageUrl = URL(string: offlineImg), imageUrl.isFileURL {
                if let imageData = try? Data(contentsOf: imageUrl),
                   let image = UIImage(data: imageData) {
                    playerViewController.offlinePosterImage = image
                }
            }
        }

        self.presentPlayerViewController(configuration: playerConfig)
    }

    func dismissPlayerViewController() {
        guard playerViewController != nil else { return }
        
        // Ensure UI operations happen on main thread to prevent crashes
        // when deinit is called from a background thread during unmount
        let cleanup = { [self] in
            guard let pvc = self.playerViewController else { return }
            
            pvc.player.pause() // hack for stop not always stopping on unmount
            pvc.player.stop()
            pvc.enableLockScreenControls = false

            // hack for stop not always stopping on unmount
            let configBuilder:JWPlayerConfigurationBuilder! = JWPlayerConfigurationBuilder()
            configBuilder.playlist(items: [])
            
            do {
                let configuration: JWPlayerConfiguration = try configBuilder.build()
                pvc.player.configurePlayer(with: configuration)
            } catch {
                print(error)
            }
            
            pvc.parentView = nil
            pvc.setVisibility(.hidden, for:[.pictureInPictureButton])
            pvc.view.removeFromSuperview()
            pvc.removeFromParent()
            pvc.willMove(toParent: nil)
            pvc.removeDelegates()
            self.playerViewController = nil
        }
        
        if Thread.isMainThread {
            cleanup()
        } else {
            DispatchQueue.main.sync(execute: cleanup)
        }
    }

    func presentPlayerViewController(configuration: JWPlayerConfiguration!) {
        if configuration != nil {
            playerViewController.player.configurePlayer(with: configuration)
            if (interfaceBehavior != nil) {
                playerViewController.interfaceBehavior = interfaceBehavior
            }
        }
    }

    // MARK: - JWPlayer View helpers

    func setupPlayerView(config: [String: Any], playerConfig: JWPlayerConfiguration) {
        playerView = JWPlayerView(frame:self.superview!.frame)

        playerView.delegate = self
        playerView.player.delegate = self
        playerView.player.playbackStateDelegate = self
        playerView.player.adDelegate = self
        playerView.player.avDelegate = self
        playerView.player.contentKeyDataSource = self
        applyFriendlyObstructions(to: playerView.player)

        // Metadata delegates are weak; this view outlives the player so it can own them.
        playerView.player.metadataDelegates.id3MetadataDelegate = self
        playerView.player.metadataDelegates.dateRangeMetadataDelegate = self
        playerView.player.metadataDelegates.externalMetadataDelegate = self
        playerView.player.metadataDelegates.programDateTimeMetadataDelegate = self
        playerView.player.metadataDelegates.mediaMetadataDelegate = self
        playerView.player.metadataDelegates.accessLogMetadataDelegate = self

        playerView.player.configurePlayer(with: playerConfig)

        if pipEnabled {
            let pipController:AVPictureInPictureController! = playerView.pictureInPictureController
            pipController.delegate = self

            pipController.addObserver(self, forKeyPath:"isPictureInPicturePossible", options:[.new, .initial], context:nil)
        }

        self.addSubview(self.playerView)

        if let autostart = config["autostart"] as? Bool, autostart {
            playerView.player.play()
        }

        // Time observers
        weak var weakSelf:RNJWPlayerView! = self
        playerView.player.adTimeObserver = { (time:JWTimeData!) in
            weakSelf.onAdTime?(["position": time.position, "duration": time.duration])
        }

        playerView.player.mediaTimeObserver = { (time:JWTimeData!) in
            weakSelf.onTime?(["position": time.position, "duration": time.duration])
        }
    }

    func removePlayerView() {
        guard playerView != nil else { return }
        
        // Ensure UI operations happen on main thread to prevent crashes
        // when deinit is called from a background thread during unmount
        let cleanup = { [self] in
            guard let pv = self.playerView else { return }
            pv.player.stop()
            pv.removeFromSuperview()
            self.playerView = nil
        }
        
        if Thread.isMainThread {
            cleanup()
        } else {
            DispatchQueue.main.sync(execute: cleanup)
        }
    }

    // MARK: - Friendly obstructions

    /// An app-declared obstruction. JWFriendlyObstruction doesn't expose its view publicly, so
    /// the view is also held here (weakly) to tell when the React view has unmounted.
    struct AppFriendlyObstruction {
        let obstruction: JWFriendlyObstruction
        weak var view: UIView?
    }

    /// App-declared friendly obstructions keyed by React tag. Kept here rather than only on the
    /// player because every new JWPlayer starts with an empty obstruction manager, so they are
    /// re-registered whenever the player is rebuilt.
    var appFriendlyObstructions: [NSNumber: AppFriendlyObstruction] = [:]

    var activePlayer: JWPlayerProtocol? {
        if let playerView = playerView {
            return playerView.player
        }
        return playerViewController?.player
    }

    /// Registers obstructions, replacing any earlier entry for the same React tag so a changed
    /// purpose or reason takes effect (the SDK dedups by view, so it must be deregistered first).
    func registerFriendlyObstructions(_ obstructions: [NSNumber: AppFriendlyObstruction]) {
        pruneStaleFriendlyObstructions()
        let replaced = obstructions.keys.compactMap { appFriendlyObstructions[$0]?.obstruction }
        if !replaced.isEmpty {
            activePlayer?.friendlyObstructions.deregister(replaced)
        }
        appFriendlyObstructions.merge(obstructions) { _, new in new }
        activePlayer?.friendlyObstructions.register(obstructions.values.map { $0.obstruction })
    }

    func deregisterFriendlyObstructions(tags: [NSNumber]) {
        let removed = tags.compactMap { appFriendlyObstructions.removeValue(forKey: $0)?.obstruction }
        if !removed.isEmpty {
            activePlayer?.friendlyObstructions.deregister(removed)
        }
    }

    func deregisterAllFriendlyObstructions() {
        deregisterFriendlyObstructions(tags: Array(appFriendlyObstructions.keys))
    }

    /// Called right after a new player is created, before it is configured.
    func applyFriendlyObstructions(to player: JWPlayerProtocol) {
        pruneStaleFriendlyObstructions()
        if !appFriendlyObstructions.isEmpty {
            player.friendlyObstructions.register(appFriendlyObstructions.values.map { $0.obstruction })
        }
    }

    /// Called on each ad break and ad request. The SDK registers its own controls on `.request`,
    /// after anything registered at player creation. Before JWPlayerKit 4.28.1 (SDK-12675),
    /// OMIDPlugin added the list in order in a throwing loop, so the app's entries are moved
    /// behind the SDK's: an app view that goes bad before the OMID session starts can then only
    /// cost the app entries after it, not the player's controls.
    func refreshFriendlyObstructionsForAd() {
        pruneStaleFriendlyObstructions()
        guard let player = activePlayer, !appFriendlyObstructions.isEmpty else { return }
        let obstructions = appFriendlyObstructions.values.map { $0.obstruction }
        player.friendlyObstructions.deregister(obstructions)
        player.friendlyObstructions.register(obstructions)
    }

    /// Drops entries whose React view unmounted without being deregistered. Before JWPlayerKit
    /// 4.28.1, OMIDPlugin added obstructions in a throwing loop, so a nil view aborted
    /// registration of every obstruction after it (including the player's own controls); 4.28.1
    /// skips the bad entry instead, but a stale entry still measures nothing. On Fabric an
    /// unmounted view is recycled rather than freed: its `tag` is reset to 0 and it may later back
    /// a different component, so identity is checked by tag, not just by liveness. JS is told which
    /// tags were dropped so it can re-register a ref that now points at a new native view.
    func pruneStaleFriendlyObstructions() {
        let stale = appFriendlyObstructions.filter { tag, entry in
            guard let view = entry.view else { return true }
            return view.reactTag != tag && view.tag != tag.intValue
        }
        guard !stale.isEmpty else { return }
        stale.keys.forEach { appFriendlyObstructions.removeValue(forKey: $0) }
        activePlayer?.friendlyObstructions.deregister(stale.values.map { $0.obstruction })
        onFriendlyObstructionsPruned?(["tags": Array(stale.keys)])
    }

    /// OMID rejects a detailed reason that is longer than 50 characters or contains anything
    /// but letters, digits and spaces, which would make the SDK skip the obstruction.
    static func sanitizedObstructionReason(_ reason: String?) -> String? {
        guard let reason = reason else { return nil }
        let allowed = reason.unicodeScalars.filter {
            ($0.isASCII && CharacterSet.alphanumerics.contains($0)) || $0 == " "
        }
        let sanitized = String(String.UnicodeScalarView(allowed)).trimmingCharacters(in: .whitespaces)
        return sanitized.isEmpty ? nil : String(sanitized.prefix(50))
    }

    func toggleUIGroup(view: UIView, name: String, ofSubview: String?, show: Bool) {
        let subviews = view.subviews

        for subview in subviews {
            if NSStringFromClass(subview.classForCoder) == name && (ofSubview == nil || NSStringFromClass(subview.superview!.classForCoder) == name) {
                subview.isHidden = !show
            } else {
                toggleUIGroup(view: subview, name: name, ofSubview: ofSubview, show: show)
            }
        }
    }

    func setVisibility(isVisible:Bool, forControls controls:[String]) {
        var _controls:[JWControlType]! = [JWControlType]()

        for control:String? in controls {
            if (control != nil && !control!.isEmpty) {
                if let type = RCTConvert.JWControlType(control!) {
                    _controls.append(type)
                } else {
                    print("RNJWPlayer: setVisibility ignoring unknown control '\(control!)'")
                }
            }
         }

        if (_controls.count > 0) {
            playerViewController.setVisibility(isVisible ? .visible : .hidden, for: _controls!)
        }
    }

    // MARK: - JWPlayer Delegate

    func jwplayerIsReady(_ player:JWPlayer) {
        settingConfig = false
        self.onPlayerReady?([:])

        if pendingConfig && currentConfig != nil {
            self.setConfig(currentConfig)
        }
    }

    func jwplayer(_ player:JWPlayer, failedWithError code:UInt, message:String) {
        self.onPlayerError?(["error": message, "errorCode": code, "description": message])
        playerFailed = true
    }

    func jwplayer(_ player:JWPlayer, failedWithSetupError code:UInt, message:String) {
        self.onSetupPlayerError?(["errorMessage": message, "errorCode": code])
        playerFailed = true
    }

    func jwplayer(_ player:JWPlayer, encounteredWarning code:UInt, message:String) {
        self.onPlayerWarning?(["warning": message, "code": code])
    }

    func jwplayer(_ player:JWPlayer, encounteredAdError code:UInt, message:String) {
        self.onPlayerAdError?(["error": message, "code": code])
    }


    func jwplayer(_ player:JWPlayer, encounteredAdWarning code:UInt, message:String) {
        self.onPlayerAdWarning?(["warning": message, "code": code])
    }


    // MARK: - JWPlayer View Delegate

    func playerView(_ view:JWPlayerView, sizeChangedFrom oldSize:CGSize, to newSize:CGSize) {
        let oldSizeDict: [String: Any] = [
            "width": oldSize.width,
            "height": oldSize.height
        ]

        let newSizeDict: [String: Any] = [
            "width": newSize.width,
            "height": newSize.height
        ]

        let sizesDict: [String: Any] = [
            "oldSize": oldSizeDict,
            "newSize": newSizeDict
        ]

        do {
            let data = try JSONSerialization.data(withJSONObject: sizesDict, options: .prettyPrinted)
            self.onPlayerSizeChange?(["sizes": data])
        } catch {
            print("Error converting dictionary to JSON data: \(error)")
        }
    }

    // MARK: - JWPlayer View Controller Delegate

    func playerViewController(_ controller:JWPlayerViewController, sizeChangedFrom oldSize:CGSize, to newSize:CGSize) {
        let oldSizeDict: [String: Any] = [
            "width": oldSize.width,
            "height": oldSize.height
        ]

        let newSizeDict: [String: Any] = [
            "width": newSize.width,
            "height": newSize.height
        ]

        let sizesDict: [String: Any] = [
            "oldSize": oldSizeDict,
            "newSize": newSizeDict
        ]

        do {
            let data = try JSONSerialization.data(withJSONObject: sizesDict, options: .prettyPrinted)
            self.onPlayerSizeChange?(["sizes": data])
        } catch {
            print("Error converting dictionary to JSON data: \(error)")
        }
    }

    func playerViewController(_ controller:JWPlayerViewController, screenTappedAt position:CGPoint) {
        self.onScreenTapped?(["x": position.x, "y": position.y])
    }

    func playerViewController(_ controller:JWPlayerViewController, controlBarVisibilityChanged isVisible:Bool, frame:CGRect) {
        self.onControlBarVisible?(["visible": isVisible])
    }

    // Fullscreen present/dismiss delegate methods live on RNJWPlayerViewController,
    // the object actually registered as the SDK's fullScreenDelegate (see
    // RNJWPlayerViewController.setDelegates()) — this view is never assigned that
    // role, so they don't belong here.

    func playerViewController(_ controller:JWPlayerViewController, relatedMenuClosedWithMethod method: JWRelatedInteraction) {

    }

    func playerViewController(_ controller: JWPlayerViewController, relatedMenuOpenedWithItems items: [JWPlayerItem], withMethod method: JWRelatedInteraction) {
        
    }
    
    func playerViewController(_ controller: JWPlayerViewController, relatedItemBeganPlaying item: JWPlayerItem, atIndex index: Int, withMethod method: JWRelatedMethod) {
        
    }
    
    // MARK: Time events

    func onAdTimeEvent(_ time:JWTimeData) {
        self.onAdTime?(["position": time.position, "duration": time.duration])
    }

    func onMediaTimeEvent(_ time:JWTimeData) {
        self.onTime?(["position": time.position, "duration": time.duration])
    }

    // MARK: - DRM Delegate

    /// Fetches a JW Platform Delivery API URL and extracts both the parsed JWPlayerItems
    /// and the FairPlay credentials needed by this class's JWDRMContentKeyDataSource.
    /// Items come from JWJSONParser.playlistItems (preserves the full drm blob on each
    /// source for cast handoff). FairPlay URLs are harvested via plain JSONSerialization
    /// from drm.fairplay on the first source that has them. Without this step the
    /// content-key delegate returns nil for appIdentifierForURL and AVPlayer falls
    /// through to trying to fetch the skd:// URI directly.
    func fetchDeliveryAPIPlaylist(url: URL,
                                  completion: @escaping (_ items: [JWPlayerItem]?, _ error: Error?) -> Void) {
        URLSession.shared.dataTask(with: url) { [weak self] data, _, error in
            DispatchQueue.main.async {
                guard let self = self else { completion(nil, error); return }
                guard let data = data, error == nil else {
                    print("Error fetching JW Platform playlist URL: \(error?.localizedDescription ?? "unknown")")
                    completion(nil, error)
                    return
                }

                // Accept either the full Delivery API envelope ({ "playlist": [...] })
                // or a bare [item, item] array. JWJSONParser.playlistItems requires
                // the latter (it force-casts to Array internally and will crash on
                // a dict), so we unwrap the envelope before handing it off.
                let rawJson = try? JSONSerialization.jsonObject(with: data)
                var playlistArray: [[String: Any]] = []
                if let envelope = rawJson as? [String: Any],
                   let arr = envelope["playlist"] as? [[String: Any]] {
                    playlistArray = arr
                } else if let arr = rawJson as? [[String: Any]] {
                    playlistArray = arr
                }

                // Harvest FairPlay URLs from the first source that declares them.
                if let first = playlistArray.first,
                   let sources = first["sources"] as? [[String: Any]],
                   let fairplay = sources.compactMap({ ($0["drm"] as? [String: Any])?["fairplay"] as? [String: Any] }).first {
                    self.processSpcUrl = fairplay["processSpcUrl"] as? String
                    self.fairplayCertUrl = fairplay["certificateUrl"] as? String
                    self.contentUUID = first["mediaid"] as? String
                }

                var items: [JWPlayerItem]? = nil
                if !playlistArray.isEmpty,
                   let arrayData = try? JSONSerialization.data(withJSONObject: playlistArray) {
                    items = try? JWJSONParser.playlistItems(from: arrayData)
                }
                completion(items, nil)
            }
        }.resume()
    }

    func contentIdentifierForURL(_ url: URL, completionHandler handler: @escaping (Data?) -> Void) {
        let data:Data! = url.host?.data(using: String.Encoding.utf8)
        handler(data)
    }

    func appIdentifierForURL(_ url: URL, completionHandler handler: @escaping (Data?) -> Void) {
        guard let fairplayCertUrlString = fairplayCertUrl, let finalUrl = URL(string: fairplayCertUrlString) else {
            handler(nil)
            return
        }

        let request = URLRequest(url: finalUrl)
        let task = URLSession.shared.dataTask(with: request) { (data, response, error) in
            if let error = error {
                print("Error fetching FairPlay certificate: \(error.localizedDescription)")
                handler(nil)
                return
            }
            handler(data)
        }
        task.resume()
    }

    func contentKeyWithSPCData(_ spcData: Data, completionHandler handler: @escaping (Data?, Date?, String?) -> Void) {
        guard let processSpcUrlString = processSpcUrl else {
            handler(nil, nil, nil)
            return
        }

        guard let processSpcUrl = URL(string: processSpcUrlString) else {
            handler(nil, nil, nil)
            return
        }

        var ckcRequest = URLRequest(url: processSpcUrl)
        ckcRequest.httpMethod = "POST"
        ckcRequest.httpBody = spcData
        ckcRequest.addValue("application/octet-stream", forHTTPHeaderField: "Content-Type")

        URLSession.shared.dataTask(with: ckcRequest) { (data, response, error) in
            if let error = error {
                print("Error fetching FairPlay license: \(error.localizedDescription)")
                handler(nil, nil, nil)
                return
            }

            if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode != 200 {
                handler(nil, nil, nil)
                return
            }

            if let data = data {
                handler(data, nil, "application/octet-stream")
            } else {
                handler(nil, nil, nil)
            }
        }.resume()
    }

    // MARK: - AV Picture In Picture Delegate

    override func observeValue(forKeyPath keyPath: String?, of object: Any?, change: [NSKeyValueChangeKey : Any]?, context: UnsafeMutableRawPointer?) {
//        if let playerView = playerView {
//            if keyPath == "playbackLikelyToKeepUp" {
//                playerView.player.play()
//            }
//        } else if let playerViewController = playerViewController {
//            if keyPath == "playbackLikelyToKeepUp" {
//                playerViewController.player.play()
//            }
//        }
//
        if let keyPath = keyPath, keyPath == "isPictureInPicturePossible", let playerView = playerView, object as? AVPictureInPictureController == playerView.pictureInPictureController {
            // Your code here for handling isPictureInPicturePossible
        }
    }

    func pictureInPictureControllerDidStopPictureInPicture(_ pictureInPictureController:AVPictureInPictureController) {
        // Handle any pending content switch
        if let config = pendingPlayerConfig {
            pendingPlayerConfig = nil
            DispatchQueue.main.async { [weak self] in
                self?.proceedWithConfigChange(config: config)
            }
        }
    }

    func pictureInPictureControllerDidStartPictureInPicture(_ pictureInPictureController:AVPictureInPictureController) {

    }

    func pictureInPictureControllerWillStopPictureInPicture(_ pictureInPictureController:AVPictureInPictureController) {

    }

    func pictureInPictureController(pictureInPictureController:AVPictureInPictureController!, failedToStartPictureInPictureWithError error:NSError!) {

    }

    func pictureInPictureControllerWillStartPictureInPicture(_ pictureInPictureController:AVPictureInPictureController) {

    }

    func pictureInPictureController(_ pictureInPictureController:AVPictureInPictureController, restoreUserInterfaceForPictureInPictureStopWithCompletionHandler completionHandler:@escaping (Bool) -> Void) {

    }
    
    func pictureInPictureController(_ pictureInPictureController: AVPictureInPictureController, failedToStartPictureInPictureWithError error: Error) {
        
    }

    // MARK: - JWPlayer State Delegate

    func jwplayer(_ player:JWPlayer, isBufferingWithReason reason:JWBufferReason) {
        self.onBuffer?([:])
    }

    func jwplayer(_ player:JWPlayer, updatedBuffer percent:Double, position time:JWTimeData) {
        self.onUpdateBuffer?(["percent": percent, "position": time])
    }

    func jwplayer(_ player:JWPlayer, didFinishLoadingWithTime loadTime:TimeInterval) {
        self.onLoaded?(["loadTime":loadTime])
    }

    func jwplayer(_ player:JWPlayer, isAttemptingToPlay playlistItem:JWPlayerItem, reason:JWPlayReason) {
        self.onAttemptPlay?([:])
    }

    func jwplayer(_ player:JWPlayer, isPlayingWithReason reason:JWPlayReason) {
        self.onPlay?([:])
        playIntent = true
        claimNotificationButtons()

        userPaused = false
        wasInterrupted = false
    }

    func jwplayer(_ player:JWPlayer, willPlayWithReason reason:JWPlayReason) {
        self.onBeforePlay?([:])
    }

    func jwplayer(_ player:JWPlayer, didPauseWithReason reason:JWPauseReason) {
        self.onPause?(["reason": pauseReasonString(reason)])
        if isUserPauseReason(reason) { playIntent = false }

        if !wasInterrupted {
            userPaused = true
        }
    }

    /// Pauses the user asked for (player UI, lock screen / Control Center, the related-content
    /// gallery, the settings menu). These clear playIntent. JWPlayerKit reports a lock-screen
    /// pause as `.interaction`; API pauses (`.external`) are cleared by the view manager instead,
    /// and system pauses (`.viewable`, the bridge's own interruption pause) keep the intent.
    func isUserPauseReason(_ reason: JWPauseReason) -> Bool {
        return reason == .interaction || reason == .relatedInteraction || reason == .settingsInteraction
    }

    /// Wire value for `onPause`'s `reason`, matching Android's PauseReason strings.
    func pauseReasonString(_ reason: JWPauseReason) -> String {
        switch reason {
        case .external: return "external"
        case .interaction: return "interaction"
        case .clickthrough: return "clickthrough"
        case .viewable: return "viewable"
        case .settingsInteraction: return "settingsInteraction"
        case .relatedInteraction: return "related-interaction"
        case .autostart: return "autostart"
        case .unknown: return "unknown"
        @unknown default: return "unknown"
        }
    }

    func jwplayer(_ player:JWPlayer, didBecomeIdleWithReason reason:JWIdleReason) {
        self.onIdle?([:])
        playIntent = false
    }

    func jwplayer(_ player:JWPlayer, isVisible:Bool) {
        self.onVisible?(["visible": isVisible])
    }

    func jwplayerContentWillComplete(_ player:JWPlayer) {
        self.onBeforeComplete?([:])
    }

    func jwplayerContentDidComplete(_ player:JWPlayer) {
        self.onComplete?([:])
        playIntent = false
    }

    func jwplayer(_ player:JWPlayer, didLoadPlaylistItem item:JWPlayerItem, at index:UInt) {
//        var sourceDict: [String: Any] = [:]
//        var file: String?
//
//        for source in item.videoSources {
//            sourceDict["file"] = source.file?.absoluteString
//            sourceDict["label"] = source.label
//            sourceDict["default"] = source.defaultVideo
//
//            if source.defaultVideo {
//                file = source.file?.absoluteString
//            }
//        }

//        var schedDict: [String: Any] = [:]
//
//        if let schedules = item.adSchedule {
//            for sched in schedules {
//                schedDict["offset"] = sched.offset
//                schedDict["tags"] = sched.tags
//                schedDict["type"] = sched.type
//            }
//        }
        
//        var trackDict: [String: Any] = [:]

//        if let tracks = item.mediaTracks {
//            for track in tracks {
//                trackDict["file"] = track.file?.absoluteString
//                trackDict["label"] = track.label
//                trackDict["default"] = track.defaultTrack
//            }
//        }

//        let itemDict: [String: Any] = [
//            "file": file ?? "",
//            "mediaId": item.mediaId as Any,
//            "title": item.title as Any,
//            "description": item.description,
//            "image": item.posterImage?.absoluteString ?? "",
//            "startTime": item.startTime,
//            "adVmap": item.vmapURL?.absoluteString ?? "",
//            "recommendations": item.recommendations?.absoluteString ?? "",
//            "sources": sourceDict,
//            "adSchedule": schedDict,
//            "tracks": trackDict
//        ]

        self.currentPlayingIndex = Int(index)

        do {
            let data:Data! = try JSONSerialization.data(withJSONObject: item.toJSONObject(), options:.prettyPrinted)
            self.onPlaylistItem?(["playlistItem": String(data:data, encoding:String.Encoding.utf8) as Any, "index": index])
        } catch {
            print("Error converting dictionary to JSON data: \(error)")
        }

//        item.addObserver(self, forKeyPath:"playbackLikelyToKeepUp", options:.new, context:nil)
    }

    func jwplayer(_ player:JWPlayer, didLoadPlaylist playlist:[JWPlayerItem]) {
        let playlistArray:NSMutableArray! = NSMutableArray()

        for item:JWPlayerItem? in playlist {
//            var file:String!
//
//            var sourceDict: [String: Any] = [:]
//
//            for source in item?.videoSources ?? [] {
//                sourceDict["file"] = source.file?.absoluteString
//                sourceDict["label"] = source.label
//                sourceDict["default"] = source.defaultVideo
//
//                if source.defaultVideo {
//                    file = source.file?.absoluteString ?? ""
//                }
//            }
//
//            var schedDict: [String: Any] = [:]
//            if let adSchedule = item?.adSchedule {
//                for sched in adSchedule {
//                    schedDict["offset"] = sched.offset
//                    schedDict["tags"] = sched.tags
//                    schedDict["type"] = sched.type
//                }
//            }
//
//            var trackDict: [String: Any] = [:]
//
//            if let mediaTracks = item?.mediaTracks {
//                for track in mediaTracks {
//                    trackDict["file"] = track.file?.absoluteString
//                    trackDict["label"] = track.label
//                    trackDict["default"] = track.defaultTrack
//                }
//            }
//
//            let itemDict: [String: Any] = [
//                "file": file ?? "",
//                "mediaId": item?.mediaId ?? "",
//                "title": item?.title ?? "",
//                "description": item?.description ?? "",
//                "image": item?.posterImage?.absoluteString ?? "",
//                "startTime": item?.startTime ?? 0,
//                "adVmap": item?.vmapURL?.absoluteString ?? "",
//                "recommendations": item?.recommendations?.absoluteString ?? "",
//                "sources": sourceDict as Any,
//                "adSchedule": trackDict,
//                "tracks": schedDict
//            ]

            playlistArray.add(item?.toJSONObject() as Any)
         }

        do {
            let data:Data! = try JSONSerialization.data(withJSONObject: playlistArray as Any, options:.prettyPrinted)

            self.onPlaylist?(["playlist": String(data:data as Data, encoding:String.Encoding.utf8) as Any])
        } catch {
            print("Error converting dictionary to JSON data: \(error)")
        }
    }

    func jwplayerPlaylistHasCompleted(_ player:JWPlayer) {
        self.onPlaylistComplete?([:])
    }

    func jwplayer(_ player:JWPlayer, usesMediaType type:JWMediaType) {

    }
    
    func jwplayer(_ player: JWPlayer, playbackRateChangedTo rate: Double, at time: TimeInterval) {
        self.onRateChanged?(["rate": rate, "at": time])
    }

    func jwplayerHasSeeked(_ player:JWPlayer) {
        self.onSeeked?(["position": player.time.position])
    }
    
    func jwplayer(_ player: JWPlayer, seekedFrom oldPosition: TimeInterval, to newPosition: TimeInterval) {
        self.onSeek?(["position": oldPosition, "offset": newPosition])
    }

    func jwplayer(_ player:JWPlayer, updatedCues cues:[JWCue]) {

    }

    // MARK: - JWPlayer Ad Delegate

    func jwplayer(_ player:JWPlayer, adEvent event:JWAdEvent) {
        if event.type == .adBreakStart || event.type == .request {
            refreshFriendlyObstructionsForAd()
        }
        self.onAdEvent?(["client": event.client.rawValue, "type": event.type.rawValue])
    }

    // MARK: - JWPlayer AV Delegate

    func jwplayer(_ player:JWPlayer, audioTracksUpdated levels:[JWMediaSelectionOption]) {
        self.onAudioTracks?([:])
    }

    func jwplayer(_ player:JWPlayer, audioTrackChanged currentLevel:Int) {

    }
    
    func jwplayer(_ player: JWPlayer, captionPresented caption: [String], at time: JWTimeData) {
        
    }

    func jwplayer(_ player:JWPlayer, captionTrackChanged index:Int) {
        self.onCaptionsChanged?(["index": index])
    }

    func jwplayer(_ player: JWPlayer, visualQualityChanged currentVisualQuality: JWVisualQuality) {
        
    }
    
    func jwplayer(_ player:JWPlayer, qualityLevelChanged currentLevel:Int) {

    }
    
    func jwplayer(_ player:JWPlayer, qualityLevelsUpdated levels:[JWVideoSource]) {

    }

    func jwplayer(_ player:JWPlayer, updatedCaptionList options:[JWMediaSelectionOption]) {
        var tracks: [[String: Any]] = []
        for track in player.captionsTracks {
            var dict: [String: Any] = [:]
            dict["label"] = track.name
            dict["default"] = track.defaultOption  
            tracks.append(dict)
        }
        let currentIndex = player.currentCaptionsTrack
        self.onCaptionsList?(["index": currentIndex, "tracks": tracks])
    }

    // MARK: - JWPlayer Metadata Delegates (viewOnly / JWPlayerView path)
    //
    // The default JWPlayerViewController path forwards these from
    // RNJWPlayerViewController instead. Payloads are built by RNJWPlayerMetadata
    // so both paths emit the same shape.

    func jwplayer(_ player: JWPlayer, id3Metadata metadata: JWID3Metadata) {
        self.onMeta?(RNJWPlayerMetadata.id3(metadata))
    }

    func jwplayer(_ player: JWPlayer, dateRangeMetadataCueParsed metadata: JWDateRangeMetadata) {
        self.onMetadataCueParsed?(RNJWPlayerMetadata.dateRange(metadata))
    }

    func jwplayer(_ player: JWPlayer, dateRangeMetadata metadata: JWDateRangeMetadata) {
        self.onMeta?(RNJWPlayerMetadata.dateRange(metadata))
    }

    func jwplayer(_ player: JWPlayer, externalMetadataCueParsed metadata: JWExternalMetadata) {
        if let payload = RNJWPlayerMetadata.external(metadata) {
            self.onMetadataCueParsed?(payload)
        }
    }

    func jwplayer(_ player: JWPlayer, externalMetadata metadata: JWExternalMetadata) {
        if let payload = RNJWPlayerMetadata.external(metadata) {
            self.onMeta?(payload)
        }
    }

    func jwplayer(_ player: JWPlayer, programDateTimeMetadataCueParsed metadata: JWProgramDateTimeMetadata) {
        self.onMetadataCueParsed?(RNJWPlayerMetadata.programDateTime(metadata))
    }

    func jwplayer(_ player: JWPlayer, programDateTimeMetadata metadata: JWProgramDateTimeMetadata) {
        self.onMeta?(RNJWPlayerMetadata.programDateTime(metadata))
    }

    func jwplayer(_ player: JWPlayer, didReceiveMediaMetadata metadata: JWMediaMetadata) {
        self.onMeta?(RNJWPlayerMetadata.media(metadata))
    }

    func jwplayer(_ player: JWPlayer, didReceiveAccessLogMetadata metadata: JWAccessLogMetadata) {
        self.onMeta?(RNJWPlayerMetadata.accessLog(metadata))
    }

    // MARK: - Notification buttons (lock screen feedback commands)

    /// `notificationButtons` in a config replaces the buttons; omitting it keeps them (as on Android).
    /// Re-applies the stored buttons only when backgroundAudioEnabled changed, so an unrelated
    /// config on this player does not take lock-screen ownership from another player.
    func applyNotificationButtons(from config: [String: Any], backgroundAudioChanged: Bool) {
        if let buttons = config["notificationButtons"] as? [[String: Any]] {
            setNotificationButtons(buttons)
        } else if backgroundAudioChanged {
            setNotificationButtons(notificationButtons)
        }
    }

    /// `claim` is set by claimNotificationButtons() on play, so taking ownership does not depend
    /// on getState() already reporting .playing inside the play delegate.
    func setNotificationButtons(_ newButtons: [[String: Any]], claim: Bool = false) {
        let apply = { [weak self] in
            guard let self = self, !self.isTornDown else { return }
            self.notificationButtons = newButtons
            // Like Android, the buttons need background audio.
            let buttons = self.backgroundAudioEnabled ? newButtons : []
            // An idle player does not take the lock screen from another player; it keeps the
            // buttons and claims them when it starts playing (claimNotificationButtons).
            if !claim, !buttons.isEmpty, !self.isPlayingOrBuffering,
               RNJWPlayerRemoteCommands.hasOwner, !(self.remoteCommands?.isOwner ?? false) {
                return
            }
            if self.remoteCommands == nil {
                if buttons.isEmpty { return }
                self.remoteCommands = RNJWPlayerRemoteCommands { [weak self] id in
                    self?.onNotificationButtonClick?(["id": id])
                }
            }
            self.remoteCommands?.apply(buttons)
        }
        if Thread.isMainThread { apply() } else { DispatchQueue.main.async(execute: apply) }
    }

    private var isPlayingOrBuffering: Bool {
        let state = playerView?.player.getState() ?? playerViewController?.player.getState()
        return state == .playing || state == .buffering
    }

    /// The playing player owns the lock-screen buttons, so a tap reaches the player the user
    /// hears. Re-applies this player's buttons if another player took ownership since.
    func claimNotificationButtons() {
        guard backgroundAudioEnabled, !notificationButtons.isEmpty,
              !(remoteCommands?.isOwner ?? false) else { return }
        setNotificationButtons(notificationButtons, claim: true)
    }

    // MARK: - JWPlayer audio session && interruption handling

    func initAudioSession(category:String?, categoryOptions:[String]?, mode:String?) {
        self.setObservers()

        var somethingChanged:Bool = false

        if !(category == audioCategory) || (categoryOptions != nil && !categoryOptions!.elementsEqual(audioCategoryOptions)) {
            somethingChanged = true
            audioCategory = category
            audioCategoryOptions = categoryOptions
            self.setCategory(categoryName: category, categoryOptions:categoryOptions)
        }

        if !(mode == audioMode) {
            somethingChanged = true
            audioMode = mode
            self.setMode(modeName: mode)
        }

        if somethingChanged {
            do {
                try audioSession.setActive(true)
                print("setActive - success")
            } catch {
                print("setActive - error: @%@", error)
            }
        }
    }

    func deinitAudioSession() {
        do {
            try audioSession?.setActive(false, options: .notifyOthersOnDeactivation)
            print("setUnactive - success")
        } catch {
            print("setUnactive - error: @%@", error)
        }
        // Drop the observers setObservers() added; it re-adds them when audioSession is nil, so
        // keeping them would register a second set after a background-audio toggle.
        if audioSession != nil {
            NotificationCenter.default.removeObserver(self, name: AVAudioSession.mediaServicesWereResetNotification, object: audioSession)
            NotificationCenter.default.removeObserver(self, name: AVAudioSession.interruptionNotification, object: audioSession)
            NotificationCenter.default.removeObserver(self, name: UIApplication.willResignActiveNotification, object: nil)
            NotificationCenter.default.removeObserver(self, name: UIApplication.didEnterBackgroundNotification, object: nil)
            NotificationCenter.default.removeObserver(self, name: UIApplication.willEnterForegroundNotification, object: nil)
            NotificationCenter.default.removeObserver(self, name: AVAudioSession.routeChangeNotification, object: nil)
        }
        audioSession = nil
        MPNowPlayingInfoCenter.default().nowPlayingInfo = [:]
        UIApplication.shared.endReceivingRemoteControlEvents()
    }

    func setObservers() {
        if audioSession == nil {
            audioSession = AVAudioSession.sharedInstance()

            NotificationCenter.default.addObserver(self,
                                                   selector:#selector(handleMediaServicesReset),
                                                   name:AVAudioSession.mediaServicesWereResetNotification,
                                                       object:audioSession)

            NotificationCenter.default.addObserver(self,
                                                   selector: #selector(audioSessionInterrupted(_:)),
                                                   name: AVAudioSession.interruptionNotification,
                                                       object: audioSession)

            NotificationCenter.default.addObserver(self,
                                                   selector:#selector(applicationWillResignActive(_:)),
                                                   name:UIApplication.willResignActiveNotification, object:nil)

            NotificationCenter.default.addObserver(self,
                                                   selector:#selector(applicationDidEnterBackground(_:)),
                                                   name:UIApplication.didEnterBackgroundNotification,
                                                           object:nil)

            NotificationCenter.default.addObserver(self,
                                                   selector:#selector(applicationWillEnterForeground(_:)),
                                                   name:UIApplication.willEnterForegroundNotification, object:nil)

            NotificationCenter.default.addObserver(self,
                                                   selector: #selector(audioRouteChanged(_:)),
                                                   name: AVAudioSession.routeChangeNotification,
                                                   object: nil)
        }
    }

    func setCategory(categoryName:String!, categoryOptions:[String]!) {
        if (audioSession == nil) {
            audioSession = AVAudioSession.sharedInstance()
        }

        var category:AVAudioSession.Category! = nil
        if categoryName.isEqual("Ambient") {
            category = .ambient
        } else if categoryName.isEqual("SoloAmbient") {
            category = .soloAmbient
        } else if categoryName.isEqual("Playback") {
            category = .playback
        } else if categoryName.isEqual("Record") {
            category = .record
        } else if categoryName.isEqual("PlayAndRecord") {
            category = .playAndRecord
        } else if categoryName.isEqual("MultiRoute") {
            category = .multiRoute
        } else {
            category = .playback
        }

        var options: AVAudioSession.CategoryOptions = []
        // If the user doesn't specify any options
        if categoryOptions != nil {
            if categoryOptions.contains("MixWithOthers") {
                options.insert(.mixWithOthers)
            }
            if categoryOptions.contains("DuckOthers") {
                options.insert(.duckOthers)
            }
            if categoryOptions.contains("AllowBluetooth") {
                options.insert(.allowBluetooth)
            }
            if categoryOptions.contains("InterruptSpokenAudioAndMix") {
                options.insert(.interruptSpokenAudioAndMixWithOthers)
            }
            if categoryOptions.contains("AllowBluetoothA2DP") {
                options.insert(.allowBluetoothA2DP)
            }
            if categoryOptions.contains("AllowAirPlay") {
                options.insert(.allowAirPlay)
            }
            if categoryOptions.contains("OverrideMutedMicrophone") {
                if #available(iOS 14.5, *) {
                    options.insert(.overrideMutedMicrophoneInterruption)
                } else {
                    // Handle the case for earlier versions if needed
                }
            }
        }
        
        do {
            try audioSession.setCategory(category, options: options)
            print("setCategory - success")
        } catch {
            print("setCategory - error: @%@", error)
        }
    }

    func setMode(modeName:String!) {
        if (audioSession == nil) {
            audioSession = AVAudioSession.sharedInstance()
        }

        var mode:AVAudioSession.Mode! = nil

        if modeName.isEqual("Default") {
            mode = .default
        } else if modeName.isEqual("VoiceChat") {
            mode = .voiceChat
        } else if modeName.isEqual("VideoChat") {
            mode = .videoChat
        } else if modeName.isEqual("GameChat") {
            mode = .gameChat
        } else if modeName.isEqual("VideoRecording") {
            mode = .videoRecording
        } else if modeName.isEqual("Measurement") {
            mode = .measurement
        } else if modeName.isEqual("MoviePlayback") {
            mode = .moviePlayback
        } else if modeName.isEqual("SpokenAudio") {
            mode = .spokenAudio
        } else if modeName.isEqual("VoicePrompt") {
            if #available(iOS 12.0, *) {
                mode = .voicePrompt
            } else {
                // Fallback on earlier versions
            }
        }

        if (mode != nil) {
            do {
                try audioSession.setMode(mode)
                print("setMode - success")
            } catch {
                print("setMode - error: @%@", error)
            }
        }
    }
    
    @objc func audioSessionInterrupted(_ notification: Notification) {
        guard let userInfo = notification.userInfo,
            let typeValue = userInfo[AVAudioSessionInterruptionTypeKey] as? UInt,
            let type = AVAudioSession.InterruptionType(rawValue: typeValue) else {
                return
        }
        
        // iOS has no audio focus; interruptions are the closest equivalent. Reported whenever the
        // bridge observes interruptions (backgroundAudioEnabled or pipEnabled), regardless of the
        // Android-only audioFocusHandling setting.
        // A .began flagged wasSuspended is iOS reporting, late, that the app was suspended; no
        // matching .ended follows, so it isn't reported. `gained` carries shouldResume: iOS's
        // hint on whether resuming is appropriate (the bridge's own resume honours it).
        // Checked via the reason (raw 1 = appWasSuspended) and the older key by name, both
        // deprecated symbols, to avoid warnings on the iOS 15.6 deployment target.
        let reasonRaw = userInfo[AVAudioSessionInterruptionReasonKey] as? UInt
        let wasSuspended = reasonRaw == 1
            || ((userInfo["AVAudioSessionInterruptionWasSuspendedKey"] as? Bool) ?? false)
        // The session is app-wide, so every player observes it; like Android, only a player that
        // means to be playing (playIntent) reports it, and `gained` only follows a reported
        // `lostTransient`. playIntent survives system pauses, so the order of this notification
        // and a viewability pause does not matter.
        if type == .began && !wasSuspended {
            DispatchQueue.main.async { [weak self] in
                guard let self = self, self.playIntent else { return }
                self.reportedFocusLoss = true
                self.onAudioFocusChange?(["change": "lostTransient"])
            }
        } else if type == .ended {
            let optionsValue = userInfo[AVAudioSessionInterruptionOptionKey] as? UInt ?? 0
            let shouldResume = AVAudioSession.InterruptionOptions(rawValue: optionsValue).contains(.shouldResume)
            DispatchQueue.main.async { [weak self] in
                guard let self = self, self.reportedFocusLoss else { return }
                self.reportedFocusLoss = false
                self.onAudioFocusChange?(["change": "gained", "shouldResume": shouldResume])
            }
        }

        switch type {
        case .began:
            DispatchQueue.main.async { [self] in
                wasInterrupted = true

                if (playerView != nil) {
                    playerView.player.pause()
                } else if (playerViewController != nil) {
                    playerViewController.player.pause()
                }
                print("handleInterruption :- Pause")
            }
        case .ended:
            guard let optionsValue = userInfo[AVAudioSessionInterruptionOptionKey] as? UInt else { return }
            let options = AVAudioSession.InterruptionOptions(rawValue: optionsValue)
            // Decided on main, where playIntent and backgroundAudioEnabled are written.
            DispatchQueue.main.async { [self] in
                // Only a player that means to be playing resumes: an idle or user-paused one stays put.
                if options.contains(.shouldResume) && playIntent && backgroundAudioEnabled {
                    // Interruption ended. Playback should resume.
                    if (playerView != nil) {
                        playerView.player.play()
                    } else if (playerViewController != nil) {
                        playerViewController.player.play()
                    }
                    print("handleInterruption :- Play")
                } else {
                    // Interruption ended. Playback should not resume.
                    wasInterrupted = true

                    if (playerView != nil) {
                        playerView.player.pause()
                    } else if (playerViewController != nil) {
                        playerViewController.player.pause()
                    }
                    print("handleInterruption :- Pause")
                }
            }
        @unknown default:
            break
        }
    }

    // Service reset
    @objc func handleMediaServicesReset() {
        // • Handle this notification by fully reconfiguring audio
    }

    // Inactive
    // Hack for ios 14 stopping audio when going to background
    @objc func applicationWillResignActive(_ notification: Notification) {
        if !userPaused && backgroundAudioEnabled {
            if (playerView != nil) && playerView.player.getState() == .playing {
                playerView.player.play()
            } else if (playerViewController != nil) && playerViewController.player.getState() == .playing {
                playerViewController.player.play()
            }
        }
    }

    // Background
    @objc func applicationDidEnterBackground(_ notification: Notification) {

    }

    // Active
    @objc func applicationWillEnterForeground(_ notification: Notification) {
        if !userPaused && backgroundAudioEnabled {
            if (playerView != nil) && playerView.player.getState() == .playing {
                playerView.player.play()
            } else if (playerViewController != nil) && playerViewController.player.getState() == .playing {
                playerViewController.player.play()
            }
        }
    }

    // Route change
    @objc func audioRouteChanged(_ notification: Notification) {
        guard let userInfo = notification.userInfo else { return }
        guard let reason = userInfo[AVAudioSessionRouteChangeReasonKey] as? Int else { return }

        if reason == AVAudioSession.RouteChangeReason.oldDeviceUnavailable.hashValue {
            if (playerView != nil) {
                playerView.player.pause()
            } else if (playerViewController != nil) {
                playerViewController.player.pause()
            }
        }
    }

}

#if USE_GOOGLE_CAST
extension RNJWPlayerView: JWCastDelegate {
    // pragma Mark - Casting methods
    func setUpCastController() {
        guard castController == nil else {
            self.scanForDevices()
            return
        }

        if let player = (playerView?.player ?? playerViewController?.player) as? JWPlayer {
            castController = JWCastController(player: player)
            castController.delegate = self
        }

        self.scanForDevices()
    }

    func scanForDevices() {
       if castController != nil {
           castController.startDiscovery()
       }
    }

    func stopScanForDevices() {
       if castController != nil {
           castController.stopDiscovery()
       }
    }

    func presentCastDialog() {
        GCKCastContext.sharedInstance().presentCastDialog()
    }

    func startDiscovery() {
        GCKCastContext.sharedInstance().discoveryManager.startDiscovery()
    }

    func stopDiscovery() {
        GCKCastContext.sharedInstance().discoveryManager.stopDiscovery()
    }

    func discoveryActive() -> Bool {
        return GCKCastContext.sharedInstance().discoveryManager.discoveryActive
    }

    func hasDiscoveredDevices() -> Bool {
        return GCKCastContext.sharedInstance().discoveryManager.hasDiscoveredDevices
    }

    func discoveryState() -> GCKDiscoveryState {
        return GCKCastContext.sharedInstance().discoveryManager.discoveryState
    }

    func setPassiveScan(passive:Bool) {
        GCKCastContext.sharedInstance().discoveryManager.passiveScan = passive
    }

    func castState() -> GCKCastState {
        return GCKCastContext.sharedInstance().castState
    }

    func deviceCount() -> UInt {
        return GCKCastContext.sharedInstance().discoveryManager.deviceCount
    }

    func getAvailableDevices() -> [JWCastingDevice]! {
        return castController.availableDevices
    }

    func connectedDevice() -> JWCastingDevice! {
        return castController.connectedDevice
    }

    func connectToDevice(device:JWCastingDevice!) {
        return castController.connectToDevice(device)
    }

    func cast() {
        return castController.cast()
    }

    func stopCasting() {
        return castController.stopCasting()
    }

    // MARK: - JWPlayer Cast Delegate
    
    func castController(_ controller: JWCastController, castingBeganWithDevice device: JWCastingDevice) {
        isCasting = true
        self.onCasting?(["device": device.name, "active": true, "available": true])
    }

    func castController(_ controller:JWCastController, castingEndedWithError error: Error?) {
        isCasting = false
        self.onCastingEnded?(["error": error as Any])
    }

    func castController(_ controller:JWCastController, castingFailedWithError error: Error) {
        self.onCastingFailed?(["error": error as Any])
    }

    func castController(_ controller:JWCastController, connectedTo device: JWCastingDevice) {
        let dict:NSMutableDictionary! = NSMutableDictionary()

        dict.setObject(device.name, forKey:"name" as NSCopying)
        dict.setObject(device.identifier, forKey:"identifier" as NSCopying)
        
        do {
            let data:Data! = try JSONSerialization.data(withJSONObject: dict as Any, options:.prettyPrinted)

            self.onConnectedToCastingDevice?(["device": String(data:data as Data, encoding:String.Encoding.utf8) as Any])
        } catch {
            print("Error converting dictionary to JSON data: \(error)")
        }
    }
    
    func castController(_ controller:JWCastController, connectionFailedWithError error: Error) {
        self.onConnectionFailed?(["error": error as Any])
    }

    func castController(_ controller: JWCastController, connectionRecoveredWithDevice device:JWCastingDevice) {
        self.onConnectionRecovered?([:])
    }

    func castController(_ controller: JWCastController, connectionSuspendedWithDevice device: JWCastingDevice) {
        self.onConnectionTemporarilySuspended?([:])
    }

    func castController(_ controller: JWCastController, devicesAvailable devices:[JWCastingDevice]) {
        self.availableDevices = devices

        var devicesInfo: [[String: Any]] = []
        for device in devices {
            var dict: [String: Any] = [:]

            dict["name"] = device.name
            dict["identifier"] = device.identifier

            devicesInfo.append(dict)
        }

        do {
            let data:Data! = try JSONSerialization.data(withJSONObject: devicesInfo as Any, options:.prettyPrinted)

            self.onCastingDevicesAvailable?(["devices": String(data:data as Data, encoding:String.Encoding.utf8) as Any])
        } catch {
            print("Error converting dictionary to JSON data: \(error)")
        }
    }
    
    func castController(_ controller: JWCastController, disconnectedWithError error: (Error)?) {
        isCasting = false
        self.onDisconnectedFromCastingDevice?(["error": error as Any])
    }
}
#endif
