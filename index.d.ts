declare module "@jwplayer/jwplayer-react-native" {
  import React from "react";
  import { ViewStyle } from "react-native";

  // ============================================================================
  // UNIFIED CONFIGURATION TYPES
  // ============================================================================
  // For detailed type definitions, see types/ directory
  // Types are also available by importing from '@jwplayer/jwplayer-react-native/types'
  
  // Main configuration interface - see types/unified-config.d.ts for full documentation
  export interface JWPlayerConfig {
    license: string;
    file?: string;
    sources?: any[];
    playlist?: any[] | string;
    playlistIndex?: number;
    autostart?: boolean;
    mute?: boolean;
    repeat?: boolean;
    preload?: 'auto' | 'none' | boolean;
    stretching?: 'uniform' | 'fill' | 'exactfit' | 'none';
    playbackRates?: number[];
    playbackRateControls?: boolean;
    bitrateUpperBound?: number;
    advertising?: any;
    related?: any;
    pid?: string;
    playerId?: string;
    styling?: any;
    uiConfig?: any;
    backgroundAudioEnabled?: boolean;
    /**
     * Extra buttons for the background-audio notification and lock-screen controls. Not shown when
     * `backgroundAudioEnabled` is `false` (iOS: on unless set to `false`; Android: must be `true`).
     * Taps arrive on the `onNotificationButtonClick` prop. Change them later with
     * `setNotificationButtons`. Omitting this in a later config keeps the current buttons; pass
     * `[]` to clear them.
     *
     * **Android:** one player holds the notification at a time, normally the first player with
     * `backgroundAudioEnabled: true` to start playing. Other players' buttons are not shown, their
     * `onNotificationButtonClick` never fires, and `setNotificationButtons` on them has no visible
     * effect (the buttons are stored and applied if that player later holds the notification). The
     * owner releases the notification only when it is unmounted or starts casting; a new `config`,
     * `recreatePlayerWithConfig` or `backgroundAudioEnabled: false` does not release it. Another
     * player then takes over at its next first frame (a new item or load, not a resume from pause).
     * To hand over, unmount the owner; prefer `backgroundAudioEnabled: true` on one player at a
     * time. With Google Cast enabled, a player can take the notification earlier (when it finishes
     * setup) and again when its cast session ends.
     *
     * **iOS:** only buttons with an `iosCommand` are used, as the lock-screen / Control Center
     * like, dislike and bookmark commands (system icons; iOS decides whether and where to display
     * them). In testing on iOS 27 only `like` is displayed; `bookmark` and `dislike` are accepted
     * but not shown. With several players, the player that is playing has the commands: a player
     * that is not playing does not take the commands from the one that has them; its buttons are
     * applied when it starts playing, or straight away if no player has them. The `iosActive` state
     * (e.g. a filled star) changes only when you set it.
     */
    notificationButtons?: NotificationButtonConfig[];
    /**
     * **Android only.** Who handles audio focus.
     * - `"bridge"` (default): this library's own handling, as before. It requests focus only
     *   when `backgroundAudioEnabled` is `true`.
     * - `"sdk"`: the JW Android SDK requests focus whenever content or an ad plays, pauses on
     *   a permanent loss, pauses and resumes on a transient loss (assistant prompt, call), and
     *   lets the system duck the volume for navigation prompts (below Android 8.0 a `duck` request
     *   pauses and resumes like a transient loss instead). Changes are reported on
     *   `onAudioFocusChange`; pauses it makes have `reason: "audio-interruption"`. The bridge's
     *   own handling is switched off, so the two never react to the same change.
     *
     * Omitting this in a later config resets it to `"bridge"`.
     *
     * Independent of this setting, the Android player always pauses when headphones or a
     * Bluetooth audio device disconnect.
     */
    audioFocusHandling?: "bridge" | "sdk";
    category?: string;
    categoryOptions?: string[];
    mode?: string;
    forceLegacyConfig?: boolean;
    playlistItemCallbackEnabled?: boolean;
    playerInModal?: boolean;
    fullScreenOnLandscape?: boolean;
    landscapeOnFullScreen?: boolean;
    portraitOnExitFullScreen?: boolean;
    exitFullScreenOnPortrait?: boolean;
    enableLockScreenControls?: boolean;
    pipEnabled?: boolean;
    useTextureView?: boolean;
    allowCrossProtocolRedirectsSupport?: boolean;
    displaytitle?: boolean;
    displayTitle?: boolean;
    displaydescription?: boolean;
    displayDescription?: boolean;
    nextupoffset?: string | number;
    thumbnailPreview?: number;
    logoView?: any;
    title?: string;
    description?: string;
    image?: string;
    tracks?: any[];
    starttime?: number;
    mediaid?: string;
    mediaId?: string;
    [key: string]: any;
  }
  
  // Main configuration type alias
  export type Config = JWPlayerConfig;
  
  // Re-export common types with proper names
  export type JWAdvertisingConfig = any;
  export type JWPlaylistItem = any;
  export type JWSource = any;
  export type JWTrack = any;
  export type JWImaDaiSettings = any;
  export type JWImaSdkSettings = any;
  export type JWAdBreak = any;
  export type JWAdRules = any;
  export type JWUiConfig = any;
  export type JWLogoView = any;
  export type JWRelatedConfig = any;
  export type JWStyling = any;
  export type ThumbnailPreview = 101 | 102 | 103;
  export type Stretching = 'uniform' | 'fill' | 'exactfit' | 'none';

  // ============================================================================
  // BACKWARD COMPATIBILITY
  // ============================================================================
  
  /**
   * @deprecated Use JWPlayerConfig or Config instead
   * Maintained for backward compatibility
   */
  interface JwConfig {
    pid?: string;
    mute?: boolean;
    forceLegacyConfig?: boolean;
    playlistItemCallbackEnabled?: boolean;
    useTextureView?: boolean;
    autostart?: boolean;
    nextupoffset?: string | number;
    repeat?: boolean;
    allowCrossProtocolRedirectsSupport?: boolean;
    displaytitle?: boolean;
    displaydescription?: boolean;
    stretching?: string;
    thumbnailPreview?: number;
    preload?: boolean;
    playlist?: any[] | string;
    sources?: any[];
    file?: string;
    playlistIndex?: number;
    related?: any;
    uiConfig?: any;
    logoView?: any;
    advertising?: any;
    playbackRates?: number[];
    playbackRateControls?: boolean;
    license: string;
    playerInModal?: boolean;
    fullScreenOnLandscape?: boolean;
    landscapeOnFullScreen?: boolean;
    portraitOnExitFullScreen?: boolean;
    exitFullScreenOnPortrait?: boolean;
    enableLockScreenControls?: boolean;
    pipEnabled?: boolean;
    [key: string]: any;
  }

  // ============================================================================
  // TYPE ALIASES FOR BACKWARD COMPATIBILITY
  // ============================================================================

  /**
   * @deprecated Use Stretching from unified types
   */
  type JwStretching = Stretching;

  /**
   * @deprecated Use ThumbnailPreview from unified types
   */
  type JwThumbnailPreview = ThumbnailPreview;

  // Re-export advertising types with legacy names for backward compatibility
  /**
   * @deprecated Advertising types are now imported from unified types
   * Use JWAdvertisingConfig instead
   */
  type VmapAdvertisingConfig = import('./types').VmapAdvertisingConfig;
  type VastAdvertisingConfig = import('./types').VastAdvertisingConfig;
  type ImaVmapAdvertisingConfig = import('./types').ImaAdvertisingConfig;
  type ImaAdvertisingConfig = import('./types').ImaAdvertisingConfig;
  type ImaDaiAdvertisingConfig = import('./types').ImaDaiAdvertisingConfig;

  /**
   * @deprecated Use JWAdRules from unified types
   */
  type JwStartOnSeek = "pre" | "none";
  
  /**
   * @deprecated Use JWAdBreak from unified types
   */
  type JwAdType = "LINEAR" | "NONLINEAR";
  
  /**
   * @deprecated Use OmidSupport from unified types
   */
  type JwOmidSupport = "auto" | "enabled" | "disabled";
  
  /**
   * @deprecated Use LogoPosition from unified types
   */
  type JwLogoPosition = "topLeft" | "topRight" | "bottomLeft" | "bottomRight";

  // Re-export playlist and media types for backward compatibility
  /**
   * @deprecated These types are now imported from unified types
   * Direct usage is discouraged - import from './types' instead
   */
  type JwRelatedOnComplete = "hide" | "show" | "none" | "autoplay";
  type JwOnRelatedClick = "play" | "link";

  // ============================================================================
  // LEGACY TYPE DEFINITIONS
  // ============================================================================
  // The following types are maintained for backward compatibility with existing code.
  // New code should use the unified types imported from './types' above.
  // These legacy definitions may be removed in a future major version.
  
  /**
   * @deprecated Use types from './types' instead
   */
  interface AudioTrack {
    autoSelect: boolean;
    defaultTrack: boolean;
    groupId: string;
    language: string;
    name: string;
  }

  export interface QualityLevel {
    playListPosition: number;
    bitRate: number;
    label: string;
    height: number;
    width: number;
    index: number;
  }

  interface CastingDevice {
    name?: string;
    identifier?: string;
  }
  interface Source {
    file: string;
    label?: string;
    default?: boolean;
  }

  type TrackKind = "captions" | "chapters" | "thumbnails";

  interface Track {
    file: string;
    label?: string;
    kind: TrackKind;
    default?: boolean;
  }
  interface JWAdSettings {
    allowsBackgroundPlayback?: boolean;
    // Add other ad settings properties as needed
  }
  interface IMASettings {
    locale?: string;
    ppid?: string;
    maxRedirects?: number;
    sessionID?: string;
    debugMode?: boolean;
  }
  interface AdSchedule {
    tag: string;
    offset: string;
  }
  // interface CompanionAdSlot {
  //   viewId: string; // Reference to a UIView in the application
  //   size?: { width: number; height: number };
  // }
  interface GoogleDAIStream {
    videoID?: string;
    cmsID?: string;
    assetKey?: string;
    apiKey?: string;
    adTagParameters?: { [key: string]: string };
  }
  interface AdRule {
    startOn: number;
    frequency: number;
    timeBetweenAds: number;
    startOnSeek: 'none' | 'pre'; // Mapped from JWAdShownOnSeek
  }
  /** Mapped to JWFriendlyObstructionPurpose on iOS. */
  type FriendlyObstructionPurpose = 'mediaControls' | 'closeAd' | 'notVisible' | 'other';
  /** A ref to a mounted view, the component instance itself, or its node handle. */
  type FriendlyObstructionTarget = React.RefObject<any> | React.Component<any, any> | number;
  interface FriendlyObstruction {
    /**
     * The overlay view. A layout-only `<View>` is flattened away by the New Architecture and
     * has no native view to register, so give it `collapsable={false}`.
     */
    ref: FriendlyObstructionTarget;
    /**
     * Only use `notVisible` for a view that is really hidden while the ad plays; a visible
     * view declared `notVisible` fails with `visible`.
     */
    purpose: FriendlyObstructionPurpose;
    /**
     * Shown to the measurement vendor. OMID accepts up to 50 letters, digits and spaces;
     * anything else is stripped.
     */
    reason?: string;
  }
  interface FriendlyObstructionsResult {
    registered: number;
    /**
     * `index` points into the array passed in. `noRef`: the ref was not attached yet.
     * `notFound`: no native view (usually flattened). `containsPlayer`: the view contains the
     * player, which would hide real obstructions from the vendor. `visible`: `notVisible` was
     * used for a view that is on screen. `duplicate`: the same view appears again later in the
     * array, and the later entry was used. `noPlayer`: the native player view was not available
     * (for example, the player unmounted). Other native errors reject the promise.
     */
    failed: {
      index: number;
      reason: 'noRef' | 'notFound' | 'containsPlayer' | 'visible' | 'duplicate' | 'noPlayer';
    }[];
  }
  type ClientTypes = "vast" | "ima" | "ima_dai";
  interface VASTAdvertising {
    adSchedule?: AdSchedule[];
    adVmap?: string;
    tag?: string; // Vast xml url
    openBrowserOnAdClick?: boolean;
    adClient: "vast";
    adRules?: AdRule;
    adSettings?: JWAdSettings;
    /** See `omidSupport` in the unified advertising types. @platform ios */
    omidSupport?: JwOmidSupport;
    /** @platform ios */
    allowedOmidVendors?: string[];
  }
  interface IMAAdvertising {
    adSchedule?: AdSchedule[];
    adVmap?: string;
    tag?: string; // Vast xml url
    adClient: "ima";
    adRules?: AdRule;
    imaSettings?: IMASettings;
    // companionAdSlots?: CompanionAdSlot[];
    // friendlyObstructions?: FriendlyObstruction[];
  }
  interface IMA_DAIAdvertising {
    adClient: "ima_dai";
    imaSettings?: IMASettings;
    // friendlyObstructions?: FriendlyObstruction[];
    googleDAIStream?: GoogleDAIStream;
  }
  type Advertising = VASTAdvertising | IMAAdvertising | IMA_DAIAdvertising;
  interface PlaylistItem {
    file: string;
    sources?: Source[];
    image?: string;
    title?: string;
    description?: string;
    mediaId?: string;
    adSchedule?: AdSchedule[];
    adVmap?: string;
    tracks?: Track[];
    recommendations?: string;
    startTime?: number;
    /**
     * Target offset from the live edge in seconds for live streams. A target, not a
     * guarantee: the native SDKs clamp values to 5-45s, and the stream's own hold-back
     * may constrain the result further. Gives captions more time to process before
     * playback reaches them. Ignored for VOD.
     *
     * Must be set on a playlist item; a root-level value is not applied on all platforms.
     */
    liveSyncDuration?: number;
    /**
     * Text VoiceOver reads for the title in the player UI, instead of the title itself.
     * Requires iOS SDK 4.28.0+.
     * @platform ios
     */
    titleAccessibilityLabel?: string;
    /**
     * VoiceOver hint for the title in the player UI. Requires iOS SDK 4.28.0+.
     * @platform ios
     */
    titleAccessibilityHint?: string;
    /**
     * Text VoiceOver reads for the description in the player UI, instead of the
     * description itself. Requires iOS SDK 4.28.0+.
     * @platform ios
     */
    descriptionAccessibilityLabel?: string;
    /**
     * VoiceOver hint for the description in the player UI. Requires iOS SDK 4.28.0+.
     * @platform ios
     */
    descriptionAccessibilityHint?: string;
    autostart?: boolean;
    /**
     * Data to be passed to Chromecast receiver (optional and typically used for DRM implementations)
     * 
     * Only made available in legacy objects as there is no way to pass this otherwise
     */
    userInfo?: { [key: string]: any };
  }
  type RelatedOnClicks = "play" | "link";
  type RelatedOnCompletes = "show" | "hide" | "autoplay";
  interface Related {
    onClick?: RelatedOnClicks;
    onComplete?: RelatedOnCompletes;
    heading?: string;
    url?: string;
    autoplayMessage?: string;
    autoplayTimer?: number;
  }
  interface Font {
    name?: string;
    size?: number;
  }
  type EdgeStyles = "none" | "dropshadow" | "raised" | "depressed" | "uniform";

  // All `Styling` is only intended to be used with iOS. Android requires overloading
  // of the JWP IDs seen here: https://docs.jwplayer.com/players/docs/android-styling-guide
  interface Styling {
    colors?: {
      buttons?: string;
      backgroundColor?: string;
      fontColor?: string;
      timeslider?: { 
        thumb?: string;
        rail?: string;
        slider?: string;
      };
    };
    font?: Font;
    showTitle?: boolean;
    showDesc?: boolean;
    captionsStyle?: {
      font?: Font;
      fontColor?: string;
      backgroundColor?: string;
      highlightColor?: string;
      edgeStyle?: EdgeStyles;
    };
    menuStyle?: {
      font?: Font;
      fontColor?: string;
      backgroundColor?: string;
    };
  }
  type Preloads = "auto" | "none";
  type InterfaceBehaviors = "normal" | "hidden" | "onscreen";
  type UIGroups =
    | "overlay"
    | "control_bar"
    | "center_controls"
    | "next_up"
    | "error"
    | "playlist"
    | "controls_container"
    | "settings_menu"
    | "quality_submenu"
    | "captions_submenu"
    | "playback_submenu"
    | "audiotracks_submenu"
    | "casting_menu";
  type AudioSessionCategory =
    | "Ambient"
    | "SoloAmbient"
    | "Playback"
    | "Record"
    | "PlayAndRecord"
    | "MultiRoute";
  type AudioSessionCategoryOptions =
    | "MixWithOthers"
    | "DuckOthers"
    | "AllowBluetooth"
    | "DefaultToSpeaker"
    | "InterruptSpokenAudioAndMix"
    | "AllowBluetoothA2DP"
    | "AllowAirPlay"
    | "OverrideMutedMicrophone";
  type AudioSessionMode =
    | "Default"
    | "VoiceChat"
    | "VideoChat"
    | "GameChat"
    | "VideoRecording"
    | "Measurement"
    | "MoviePlayback"
    | "SpokenAudio"
    | "VoicePrompt";
  type JWControlType =
    | "forward"
    | "rewind"
    | "pip"
    | "airplay"
    | "chromecast"
    | "next"
    | "previous"
    | "settings"
    | "languages"
    | "fullscreen";
  /**
   * @deprecated Legacy iOS config interface - use JWPlayerConfig instead
   */
  interface LegacyIOSConfig {
    license: string;
    advertising?: Advertising;
    autostart?: boolean;
    controls?: boolean;
    repeat?: boolean;
    nextUpStyle?: { offsetSeconds: number; offsetPercentage: number };
    styling?: Styling;
    backgroundAudioEnabled?: boolean;
    /**
     * Extra buttons for the background-audio notification and lock-screen controls. Not shown when
     * `backgroundAudioEnabled` is `false` (iOS: on unless set to `false`; Android: must be `true`).
     * Taps arrive on the `onNotificationButtonClick` prop. Change them later with
     * `setNotificationButtons`. Omitting this in a later config keeps the current buttons; pass
     * `[]` to clear them.
     *
     * **Android:** one player holds the notification at a time, normally the first player with
     * `backgroundAudioEnabled: true` to start playing. Other players' buttons are not shown, their
     * `onNotificationButtonClick` never fires, and `setNotificationButtons` on them has no visible
     * effect (the buttons are stored and applied if that player later holds the notification). The
     * owner releases the notification only when it is unmounted or starts casting; a new `config`,
     * `recreatePlayerWithConfig` or `backgroundAudioEnabled: false` does not release it. Another
     * player then takes over at its next first frame (a new item or load, not a resume from pause).
     * To hand over, unmount the owner; prefer `backgroundAudioEnabled: true` on one player at a
     * time. With Google Cast enabled, a player can take the notification earlier (when it finishes
     * setup) and again when its cast session ends.
     *
     * **iOS:** only buttons with an `iosCommand` are used, as the lock-screen / Control Center
     * like, dislike and bookmark commands (system icons; iOS decides whether and where to display
     * them). In testing on iOS 27 only `like` is displayed; `bookmark` and `dislike` are accepted
     * but not shown. With several players, the player that is playing has the commands: a player
     * that is not playing does not take the commands from the one that has them; its buttons are
     * applied when it starts playing, or straight away if no player has them. The `iosActive` state
     * (e.g. a filled star) changes only when you set it.
     */
    notificationButtons?: NotificationButtonConfig[];
    /**
     * **Android only.** Who handles audio focus.
     * - `"bridge"` (default): this library's own handling, as before. It requests focus only
     *   when `backgroundAudioEnabled` is `true`.
     * - `"sdk"`: the JW Android SDK requests focus whenever content or an ad plays, pauses on
     *   a permanent loss, pauses and resumes on a transient loss (assistant prompt, call), and
     *   lets the system duck the volume for navigation prompts (below Android 8.0 a `duck` request
     *   pauses and resumes like a transient loss instead). Changes are reported on
     *   `onAudioFocusChange`; pauses it makes have `reason: "audio-interruption"`. The bridge's
     *   own handling is switched off, so the two never react to the same change.
     *
     * Omitting this in a later config resets it to `"bridge"`.
     *
     * Independent of this setting, the Android player always pauses when headphones or a
     * Bluetooth audio device disconnect.
     */
    audioFocusHandling?: "bridge" | "sdk";
    category?: AudioSessionCategory;
    categoryOptions?: Array<AudioSessionCategoryOptions>;
    mode?: AudioSessionMode;
    fullScreenOnLandscape?: boolean;
    landscapeOnFullScreen?: boolean;
    portraitOnExitFullScreen?: boolean;
    exitFullScreenOnPortrait?: boolean;
    playerInModal?: boolean;
    playlist?: PlaylistItem[];
    stretching?: string;
    related?: Related;
    preload?: Preloads;
    interfaceBehavior?: InterfaceBehaviors;
    interfaceFadeDelay?: number;
    hideUIGroups?: UIGroups[];
    processSpcUrl?: string;
    fairplayCertUrl?: string;
    contentUUID?: string;
    viewOnly?: boolean;
    enableLockScreenControls?: boolean;
    pipEnabled?: boolean;
    offlineMessage?: string;
    offlineImage?: string;
    forceFullScreenOnLandscape?: boolean;
    forceLandscapeOnFullScreen?: boolean;
  }
  /**
   * The argument of every `on*` handler. Use only `nativeEvent`.
   *
   * **Android (from 1.10.0):** this is a plain `{ nativeEvent }` object, not a React synthetic
   * event: `target`, `currentTarget`, `timeStamp` and `nativeEvent.target` are `undefined`,
   * `persist()` and `stopPropagation()` do not exist (calling them throws), and events do not
   * bubble to parent views. Events are delivered as they occur while the app process is running,
   * including in the background (e.g. during background audio).
   *
   * **iOS:** a React synthetic event; not changed in 1.10.0.
   */
  interface BaseEvent<T> {
    nativeEvent: T;
  }
  interface SeekEventProps {
    position: number;
    offset: number;
  }
  interface SeekedEventProps {
    position: number;
  }
  interface RateChangedEventProps {
    rate: number;
    at: number;
  }
  interface PlayerSetupErrorProps {
    errorMessage?: string;
    errorCode?: number;
  }
  interface PlayerErrorProps {
    error?: string;
    errorCode?: number;
    description?: string;
  }
  interface TimeEventProps {
    position: number;
    duration: number;
  }
  /**
   * Why the player left fullscreen (iOS wire format). Mirrors JWPlayerKit's
   * `JWFullScreenExitReason`. The bridge forwards whatever value the SDK reports,
   * unfiltered — as of JWPlayerKit 4.28.0, the SDK itself only ever emits
   * `userTappedDismissButton` (the dedicated 'x' / close button),
   * `userTappedToggleButton` (the shrink icon in the control bar), `external`
   * (a `setFullscreen(false)` call or other request from outside the player UI),
   * and `unknown` (fallback for an unrecognized reason). The remaining values are
   * declared by the SDK for future use; if the SDK starts reporting one, it
   * arrives here as-is with no bridge changes needed.
   * @platform ios
   */
  type FullScreenExitReasonIOS =
    | "unknown"
    | "userTappedDismissButton"
    | "userTappedToggleButton"
    | "userSwipedDown"
    | "orientationChange"
    | "appBackgrounded"
    | "pictureInPictureInitiated"
    | "contentComplete"
    | "adBreakEnd"
    | "playbackError"
    | "external";
  /**
   * Why the player left fullscreen (Android wire format). Mirrors the Android
   * SDK's `FullscreenExitReason`. As of the Android SDK version this bridge
   * currently depends on, the SDK itself only ever reports
   * `user-tapped-dismiss-button`, `user-tapped-toggle-button`,
   * `orientation-change`, `external`, and `unknown`; the remaining values are
   * reserved for future use.
   *
   * Note this uses hyphenated names, not the camelCase iOS uses for the same
   * semantic reasons (e.g. Android's `orientation-change` vs. iOS's
   * `orientationChange`) — the two platforms are not wire-compatible, so branch
   * on `Platform.OS` rather than comparing `reason` directly across platforms.
   * @platform android
   */
  type FullScreenExitReasonAndroid =
    | "unknown"
    | "user-tapped-dismiss-button"
    | "user-tapped-toggle-button"
    | "user-swiped-down"
    | "orientation-change"
    | "app-backgrounded"
    | "pip-initiated"
    | "content-complete"
    | "ad-break-end"
    | "playback-error"
    | "external";
  /** @deprecated Use {@link FullScreenExitReasonIOS} or {@link FullScreenExitReasonAndroid} directly. This alias now covers both platforms' wire formats — it widened when Android started reporting a reason too, so existing code typed against the old iOS-only union should narrow by platform rather than relying on this alias remaining iOS-only. */
  type FullScreenExitReason = FullScreenExitReasonIOS | FullScreenExitReasonAndroid;
  /**
   * Why playback paused (`onPause` event `reason`). Both platforms use these values.
   * `audio-interruption` is Android-only: headphones or a Bluetooth audio device disconnected,
   * or (when the SDK manages audio focus) another app took audio focus. iOS reports such
   * pauses as `external` or `unknown`. Unrecognized values may be added by future SDKs.
   */
  type PauseReason =
    | "external"
    | "interaction"
    | "clickthrough"
    | "viewable"
    | "settingsInteraction"
    | "related-interaction"
    | "autostart"
    | "audio-interruption"
    | "unknown";
  interface PauseEventProps {
    reason?: PauseReason;
  }
  /**
   * A custom button in the background-audio notification (Android) or a lock-screen feedback
   * command (iOS, only when `iosCommand` is set).
   *
   * The system decides how many buttons it shows: usually 3 to 5 in total, including the
   * built-in play/pause and skip controls; extra buttons may not appear. Android 12 and below
   * show at most 5 actions in the expanded notification. Android 13+ lays the buttons out
   * itself, ignores `inCompactView`, and hides disabled buttons.
   */
  interface NotificationButtonConfig {
    /** Unique id, reported back in `onNotificationButtonClick`. Keep it stable across updates. */
    id: string;
    /**
     * Name of a drawable (or mipmap) resource in your Android app, e.g. `"ic_like"` for
     * `res/drawable/ic_like.xml`. Buttons whose icon cannot be found are skipped with a warning.
     */
    icon: string;
    /** Accessibility label and text shown where the system shows text. */
    title: string;
    /**
     * Default `true`. A disabled button keeps its place in the notification but does nothing when
     * tapped. Android 13+ system media controls don't show it.
     */
    enabled?: boolean;
    /** Show in the collapsed notification (Android 12 and below). Default `false`. */
    inCompactView?: boolean;
    /** Placement hint for the system media controls. Default `"overflow"`. */
    placement?: "overflow" | "back" | "forward";
    /**
     * **iOS only.** Registers this button as the given `MPRemoteCommandCenter` feedback command,
     * with the system's icon and `title` as its label (iOS decides whether to display it). In
     * testing on iOS 27 only `like` is displayed; `bookmark` and `dislike` are accepted but not
     * shown. Taps report this button's `id`. Buttons without it are not used on iOS; each command
     * is used by at most one button (the first). Ignored on Android.
     */
    iosCommand?: "like" | "dislike" | "bookmark";
    /**
     * **iOS only.** The command's selected state (e.g. a filled heart for "liked"), where the
     * system shows one. Default `false`.
     */
    iosActive?: boolean;
  }
  interface AudioFocusChangeEventProps {
    /**
     * `lostTransient`: e.g. an assistant prompt or a call. `duck` is only reported below
     * Android 8.0, where the player pauses and resumes as for `lostTransient`.
     *
     * iOS reports only `lostTransient` (an audio session interruption began) and `gained`
     * (it ended). The audio session is app-wide, so every player observing it gets the event.
     */
    change: "gained" | "lost" | "lostTransient" | "duck";
    /**
     * iOS only, on `gained`: whether the system suggests resuming playback. Resume only when
     * this is `true` (the bridge's own resume already follows it).
     */
    shouldResume?: boolean;
  }
  interface NotificationButtonClickEventProps {
    id: string;
  }
  interface FullScreenExitEventProps {
    /**
     * Reason fullscreen was exited. Present on iOS (SDK 4.28.0+) and Android;
     * the two platforms use different, non-interchangeable wire formats — see
     * {@link FullScreenExitReasonIOS} and {@link FullScreenExitReasonAndroid}.
     */
    reason?: FullScreenExitReasonIOS | FullScreenExitReasonAndroid;
  }
  interface ControlBarVisibleEventProps {
    visible: boolean;
  }
  interface PlaylistEventProps {
    playlist: PlaylistItem[]
  }
  interface LoadEventProps {
    loadTime: number;
  }
  interface PlaylistItemEventProps {
    playlistItem: PlaylistItem;
    index?: number;
  }
  interface PlayerErrorEventProps {
    code: string;
    error: string;
  }
  interface PlayerWarningEventProps {
    /**
     * Native SDK warning code. Notable ad-warning codes on iOS:
     * - `70013` (JWPlayerKit 4.28.0+): an IMA ad break was skipped because a
     *   Chromecast session is active. Informational; there is no opt-out.
     * - `70014` (JWPlayerKit 4.28.2+): an IMA ad stopped responding (iOS before
     *   26.6 can terminate the ad's WebKit process), so the player ended the ad
     *   and resumed content. Informational.
     */
    code?: number;
    warning?: string;
    adErrorCode?: number; // Android only
  }
  interface AdEventProps {
    client: number;
    reason?: string;
    type: number;
  }
  // Overloaded type to be used in multiple error events
  interface CaptionsChangedEventProps {
    index?: number;
  }
  interface CaptionTrack {
    /** @platform android */
    file?: string;
    label: string;
    default: boolean;
  }
  interface CaptionsListEventProps {
    index: number;
    tracks?: CaptionTrack[];
    /** @deprecated Use tracks array instead */
    file?: string;
    /** @deprecated Use tracks array instead */
    label?: string;
    /** @deprecated Use tracks array instead */
    default?: boolean;
  }
  /**
   * Discriminator for `onMeta` / `onMetadataCueParsed` payloads. Mirrors the web
   * player's `metadataType` values where the native SDKs expose the same data;
   * `external` and `access-log` are native-only additions. See docs/METADATA-EVENTS.md.
   */
  type MetadataType =
    | 'id3'
    | 'emsg'
    | 'date-range'
    | 'program-date-time'
    | 'external'
    | 'media'
    | 'access-log'
    | 'unknown';

  interface MetadataEventBase {
    metadataType: MetadataType;
    /**
     * Cue start in seconds, relative to the stream. Omitted when the SDK does not
     * report it (Android ID3 and emsg) or reports a negative value; the raw value
     * is still available as `metadata.start` where the type carries one.
     */
    metadataTime?: number;
  }

  /**
   * ID3 frame id (`TIT2`, `TXXX`, `PRIV`, ...) → value. Frames that carry a
   * description / owner nest as `{ [description]: value }`. Binary payloads are base64.
   */
  interface Id3MetadataFrames {
    [frameId: string]: string | number | string[] | { [description: string]: any } | null | undefined;
  }
  interface Id3MetadataEventProps extends MetadataEventBase {
    metadataType: 'id3';
    metadata: Id3MetadataFrames & {
      /**
       * Friendly aliases the web player also exposes, when the matching frame is present.
       * Always a string: when a text frame carries several values (ID3v2.4, Android only)
       * the frame entry is a `string[]` and the alias is its first value.
       */
      title?: string;
      artist?: string;
      album?: string;
      url?: string;
    };
  }

  interface DateRangeAttribute {
    name: string;
    /**
     * Strings from the manifest; iOS reports numeric attributes as numbers and binary ones as `0x…` hex.
     * From JWPlayerKit 4.28.1 iOS formats `START-DATE` / `END-DATE` strings in UTC to the second; prefer
     * `metadata.startDate` / `endDate` for full precision.
     */
    value: string | number | null;
  }
  interface DateRangeMetadataEventProps extends MetadataEventBase {
    metadataType: 'date-range';
    metadata: {
      tag: 'EXT-X-DATERANGE';
      /** The `ID` attribute, when present. */
      id?: string;
      start: number | null;
      end: number | null;
      duration: number | null;
      /** ISO 8601 */
      startDate?: string;
      /** ISO 8601 */
      endDate?: string;
      /**
       * Every attribute on the tag, including SCTE-35 payloads (`SCTE35-OUT` / `SCTE35-IN` / `SCTE35-CMD`).
       * Manifest order on iOS; sorted by name on Android.
       */
      attributes: DateRangeAttribute[];
      /** Raw tag text. @platform android */
      content?: string;
    };
  }

  interface ProgramDateTimeMetadataEventProps extends MetadataEventBase {
    metadataType: 'program-date-time';
    /** ISO 8601. Hoisted to the top level like the web player's `meta` event. */
    programDateTime: string | null;
    metadata: {
      programDateTime: string | null;
      start: number | null;
      end: number | null;
      /** Raw tag text. @platform android */
      content?: string;
    };
  }

  /** DASH `emsg` boxes. One event per message. @platform android */
  interface EmsgMetadataEventProps extends MetadataEventBase {
    metadataType: 'emsg';
    metadata: {
      id: number;
      schemeIdUri: string;
      value: string;
      /** Seconds; `null` when the box has no duration. */
      duration: number | null;
      /** base64-encoded message payload. */
      messageData: string | null;
    };
  }

  /**
   * Cue points supplied through `externalMetadata` on the playlist item (or config on iOS).
   * Delivered through `onMeta` when playback enters the cue on both platforms (iOS needs JWPlayerKit
   * 4.28.1+; 4.28.0 did not dispatch it, SDK 12315), and on iOS also through `onMetadataCueParsed` once per item.
   */
  interface ExternalMetadataEventProps extends MetadataEventBase {
    metadataType: 'external';
    metadata: {
      /** The configured `identifier` (derived from `id` when only that was supplied). */
      identifier: string;
      /** Present when the identifier is an integer (always on Android). */
      id?: number;
      start: number | null;
      end: number | null;
    };
  }

  /**
   * Media information, flat like the web player's `media` event. iOS fires it once
   * media metadata is known; Android fires it when the selected video / audio track
   * format is reported and adds track details under `metadata`.
   */
  interface MediaMetadataEventProps {
    metadataType: 'media';
    /** `null` for a non-finite (live) duration. @platform ios */
    duration?: number | null;
    height?: number | null;
    width?: number | null;
    frameRate?: number | null;
    /** @platform ios */
    seekRange?: { start: number | null; end: number | null };
    /** @platform ios */
    drm?: 'fairplay' | null;
    /** Track-format details. Unknown fields are omitted. @platform android */
    metadata?: {
      videoBitrate?: number;
      videoId?: string;
      videoMimeType?: string;
      droppedFrames?: number;
      audioBitrate?: number;
      audioChannels?: number;
      audioSamplingRate?: number;
      audioId?: string;
      audioMimeType?: string;
      language?: string;
    };
  }

  /** `AVPlayerItemAccessLog` sample. Fires frequently during playback. @platform ios */
  interface AccessLogMetadataEventProps {
    metadataType: 'access-log';
    metadata: {
      observedBitrate?: number;
      indicatedBitrate?: number;
      droppedFrames?: number;
    };
  }

  /**
   * Forward-compatibility fallback for in-playlist cue types a future Android SDK may
   * report that this wrapper does not classify yet. Does not fire with the currently
   * pinned SDK. @platform android
   */
  interface UnknownMetadataEventProps extends MetadataEventBase {
    metadataType: 'unknown';
    metadata: { content?: string; [key: string]: any };
  }

  /** Payload of `onMeta`. Narrow on `metadataType`. */
  type MetaEventProps =
    | Id3MetadataEventProps
    | EmsgMetadataEventProps
    | DateRangeMetadataEventProps
    | ProgramDateTimeMetadataEventProps
    | ExternalMetadataEventProps
    | MediaMetadataEventProps
    | AccessLogMetadataEventProps
    | UnknownMetadataEventProps;

  /** Payload of `onMetadataCueParsed`. `media` and `access-log` never fire at parse time. */
  type MetadataCueParsedEventProps =
    | Id3MetadataEventProps
    | EmsgMetadataEventProps
    | DateRangeMetadataEventProps
    | ProgramDateTimeMetadataEventProps
    | ExternalMetadataEventProps
    | UnknownMetadataEventProps;
  interface CastingEventProps {
    device?: string;
    active?: boolean;
    available?: boolean;
  }
  interface CastingDeviceEventProps {
    device?: string;
  }
  interface CastingErrorEventProps {
    error?: string;
  }
  interface CastingDevice {
    name: string;
    identifier: string;
  }
  interface CastingDevicesAvailableEventProps {
    /**
     * JSON-encoded `CastingDevice[]`. Parse with `JSON.parse()` before use.
     * @platform ios
     */
    devices?: string;
  }
  interface VisibleEventProps {
    visible: boolean;
  }
  interface ScreenTappedEventProps {
    x: number;
    y: number;
  }
  interface UpdateBufferEventProps {
    percent: number;
    position: number;
  }
  interface PlayerSize {
    width: number;
    height: number;
  }
  interface PlayerSizeChangeEventProps {
    /**
     * JSON-encoded `{ oldSize: PlayerSize; newSize: PlayerSize }`.
     * Parse with `JSON.parse()` before use.
     * @platform ios
     */
    sizes?: string;
  }
  type NativeError = (event: BaseEvent<PlayerErrorEventProps> | BaseEvent<PlayerSetupErrorProps> | BaseEvent<PlayerErrorProps>) => void;
  type NativeWarning = (event: BaseEvent<PlayerWarningEventProps>) => void;
  interface PropsType {
    config: JWPlayerConfig | JwConfig | LegacyIOSConfig;
    style?: ViewStyle;
    controls?: boolean;
    forceLegacyConfig?: boolean;
    onPlayerReady?: () => void;
    onPlaylist?: (event: BaseEvent<PlaylistEventProps>) => void;
    onLoaded? : (event: BaseEvent<LoadEventProps>) => void;
    onBeforePlay?: () => void;
    onBeforeComplete?: () => void;
    onComplete?: () => void;
    onPlay?: () => void;
    onPause?: (event?: BaseEvent<PauseEventProps>) => void;
    /**
     * A custom background-audio notification button was tapped. On iOS, a lock-screen feedback
     * command from a button with `iosCommand` was tapped.
     */
    onNotificationButtonClick?: (event: BaseEvent<NotificationButtonClickEventProps>) => void;
    /**
     * The player's audio focus changed.
     * - Android: only with `audioFocusHandling: "sdk"`.
     * - iOS: audio session interruptions (`lostTransient` / `gained`), whenever
     *   `backgroundAudioEnabled` or `pipEnabled` is `true` (the bridge only observes the audio
     *   session then), and only on a player that is playing, or was paused by the system rather
     *   than by `pause()`/`stop()` or the user; that player then gets `gained` when it ends. An
     *   idle or user-paused player gets neither, and the bridge does not resume it. Known issue
     *   (JWPlayerKit 4.28.2): when an interruption ends, JWPlayerKit itself resumes every player,
     *   idle or paused ones included. This has been reported to the iOS SDK team; this release
     *   does not work around it. `audioFocusHandling` has no effect on iOS.
     */
    onAudioFocusChange?: (event: BaseEvent<AudioFocusChangeEventProps>) => void;
    onSeek?: (event: BaseEvent<SeekEventProps>) => void;
    onSeeked?: (event?: BaseEvent<SeekedEventProps>) => void;
    onRateChanged?: (event?: BaseEvent<RateChangedEventProps>) => void;
    onSetupPlayerError?: NativeError;
    onPlayerError?: NativeError;
    onPlayerWarning?: NativeWarning; 
    onPlayerAdError?: NativeError; 
    onPlayerAdWarning?: NativeWarning; 
    onAdEvent?: (event: BaseEvent<AdEventProps>) => void;
    onAdTime?: (event: BaseEvent<TimeEventProps>) => void;
    onBuffer?: () => void;
    onTime?: (event: BaseEvent<TimeEventProps>) => void;
    onFullScreenRequested?: () => void;
    onFullScreen?: () => void;
    onFullScreenExitRequested?: (event?: BaseEvent<FullScreenExitEventProps>) => void;
    onFullScreenExit?: (event?: BaseEvent<FullScreenExitEventProps>) => void;
    onControlBarVisible?: (event: BaseEvent<ControlBarVisibleEventProps>) => void;
    onPlaylistComplete?: () => void;
    onPlaylistItem?: (event: BaseEvent<PlaylistItemEventProps>) => void;
    onPlaylistItemMetadataChanged?: (event: BaseEvent<PlaylistItemEventProps>) => void;
    onCaptionsChanged?: (event: BaseEvent<CaptionsChangedEventProps>) => void;
    onCaptionsList?: (event: BaseEvent<CaptionsListEventProps>) => void;
    /**
     * Timed metadata reached during playback (ID3, EXT-X-DATERANGE incl. SCTE-35,
     * EXT-X-PROGRAM-DATE-TIME, DASH emsg, `externalMetadata` cue points) plus media /
     * access-log metadata. Mirrors the web player's `meta` event. See docs/METADATA-EVENTS.md.
     */
    onMeta?: (event: BaseEvent<MetaEventProps>) => void;
    /**
     * A metadata cue was parsed from the manifest / segment ahead of playback reaching it.
     * Mirrors the web player's `metadataCueParsed` event. See docs/METADATA-EVENTS.md.
     */
    onMetadataCueParsed?: (event: BaseEvent<MetadataCueParsedEventProps>) => void;
    onAudioTracks?: () => void;
    /** @platform ios */
    onIdle?: () => void;
    /** @platform ios */
    onVisible?: (event: BaseEvent<VisibleEventProps>) => void;
    /** @platform ios */
    onAttemptPlay?: () => void;
    /** @platform ios */
    onUpdateBuffer?: (event: BaseEvent<UpdateBufferEventProps>) => void;
    /** @platform ios */
    onScreenTapped?: (event: BaseEvent<ScreenTappedEventProps>) => void;
    /** @platform ios */
    onPlayerSizeChange?: (event: BaseEvent<PlayerSizeChangeEventProps>) => void;
    onCasting?: (event: BaseEvent<CastingEventProps>) => void;
    /** @platform ios */
    onCastingDevicesAvailable?: (event: BaseEvent<CastingDevicesAvailableEventProps>) => void;
    /** @platform ios */
    onConnectedToCastingDevice?: (event: BaseEvent<CastingDeviceEventProps>) => void;
    /** @platform ios */
    onDisconnectedFromCastingDevice?: (event: BaseEvent<CastingErrorEventProps>) => void;
    /** @platform ios */
    onConnectionTemporarilySuspended?: () => void;
    /** @platform ios */
    onConnectionRecovered?: () => void;
    /** @platform ios */
    onConnectionFailed?: (event: BaseEvent<CastingErrorEventProps>) => void;
    /** @platform ios */
    onCastingEnded?: (event: BaseEvent<CastingErrorEventProps>) => void;
    /** @platform ios */
    onCastingFailed?: (event: BaseEvent<CastingErrorEventProps>) => void;
    shouldComponentUpdate?: (nextProps: any, nextState: any) => boolean;
    onBeforeNextPlaylistItem?: (event: BaseEvent<PlaylistItemEventProps>) => void;
  }

  export const JWPlayerAdEvents: {
    /// This event is reported when the ad break has come to an end.
    JWAdEventTypeAdBreakEnd: 0;
    /// This event is reported when the ad break has begun.
    JWAdEventTypeAdBreakStart: 1;
    /// This event is reported when the user taps the ad.
    JWAdEventTypeClicked: 2;
    /// This event is reported when the ad is done playing.
    JWAdEventTypeComplete: 3;
    /// This event is used to report the ad impression, supplying additional detailed information about the ad.
    JWAdEventTypeImpression: 4;
    /// This event reports meta data information associated with the ad.
    JWAdEventTypeMeta: 5;
    /// The event is reported when the ad pauses.
    JWAdEventTypePause: 6;
    /// This event is reported when the ad begins playing, even in the middle of the stream after it was paused.
    JWAdEventTypePlay: 7;
    /// The event reports data about the ad request, when the ad is about to be loaded.
    JWAdEventTypeRequest: 8;
    /// This event reports the schedule of ads across the currently playing content.
    JWAdEventTypeSchedule: 9;
    /// This event is reported when the user skips the ad.
    JWAdEventTypeSkipped: 10;
    /// This event is reported when the ad begins.
    JWAdEventTypeStarted: 11;
    /// This event relays information about ad companions.
    JWAdEventTypeCompanion: 12;
    /// This event is reported when the ad has loaded. (Android only)
    JWAdEventTypeLoaded: 13;
    /// This event is reported when the ad VAST XML has loaded. (Android only)
    JWAdEventTypeLoadedXml: 14;
    /// This event is reported when an ad break was ignored (e.g. because another is playing). (Android only)
    JWAdEventTypeAdBreakIgnored: 15;
  };

  export const JWPlayerState: {
    JWPlayerStateUnknown?: number;
    JWPlayerStateIdle: number;
    JWPlayerStateBuffering: number;
    JWPlayerStatePlaying: number;
    JWPlayerStatePaused: number;
    JWPlayerStateComplete: number;
    JWPlayerStateError: number | null;
  };

  export const JWPlayerAdClients: {
    JWAdClientJWPlayer: 0;
    JWAdClientGoogleIMA: 1;
    JWAdClientGoogleIMADAI: 2;
    JWAdClientUnknown: 3;
  };

  export default class JWPlayer extends React.Component<PropsType> {
    quite(): void;
    /**
     * Pauses playback.
     *
     * **iOS, known limitation (observed with JWPlayerKit 4.28.2):** pausing any player pauses every
     * player. Unmounting a `<JWPlayer>` calls `pause()`, so it does too. Design for one playing
     * player at a time on iOS.
     */
    pause(): void;
    play(): void;
    stop(): void;
    toggleSpeed(): void;
    setSpeed(speed: number): void;
    setCurrentQuality(index: number): void;
    currentQuality(): number;
    getQualityLevels(): Promise<QualityLevel[] | null>;
    setVolume(volume: number): void;
    setPlaylistIndex(index: number): void;
    setControls(show: boolean): void;
    setLockScreenControls(show: boolean): void;
    seekTo(time: number): void;
    changePlaylist(fileUrl: string): void;
    /**
     * Side load playlist items into an already setup player
     * @param playlistItems `PlaylistItem` or `JWPlaylistItem`
     */
    loadPlaylist(playlistItems: PlaylistItem[] | JWPlaylistItem[]): void;
    /**
     * Side load playlist via URL into an already setup player
     * @param playlistUrl URL for playlist to load (format for response: json)
     */
    loadPlaylistWithUrl(playlistUrl: string): void;
    /**
     * Updates the currently playing playlist item's metadata without reloading.
     * Only non-null fields are applied; omitted fields leave existing values unchanged.
     * Fires `onPlaylistItemMetadataChanged` with the updated item on both platforms.
     *
     * On Android the background-audio notification and lock-screen controls pick up the new
     * metadata automatically (JW Android SDK 4.28.0 and later).
     *
     * @param metadata.refreshNotification **Deprecated, ignored,** and slated for removal. Was an Android-only workaround
     *   that restarted the background-audio service so the notification showed new metadata.
     *   The SDK now refreshes the notification itself. Safe to remove from call sites.
     */
    setPlaylistItemMetadata(metadata: {
        title?: string | null;
        description?: string | null;
        image?: string | null;
        /** @deprecated Ignored and slated for removal. The notification refreshes automatically on Android. */
        refreshNotification?: boolean;
    }): void;
    /**
     * Replaces the custom background-audio notification buttons (see `notificationButtons` in the
     * config). Pass `[]` to remove them.
     *
     * - Android: updates the notification immediately only if this player holds it. On any other
     *   player the buttons are stored and applied if it later holds the notification.
     * - iOS: updates the lock-screen feedback commands (the buttons with an `iosCommand`),
     *   including their `iosActive` state. A player that is not playing does not take the commands
     *   from the one that has them; its buttons are applied when it starts playing, or straight
     *   away if no player has them.
     *
     * The buttons are not shown when `backgroundAudioEnabled` is `false` (iOS: on unless set to
     * `false`; Android: must be `true`).
     *
     * On Android each call rebuilds the notification, so call it when the buttons actually change
     * (e.g. in a click handler), not on every render; if you derive the array in render, memoize it
     * with `useMemo` and only pass a new array when its contents change.
     */
    setNotificationButtons(buttons: NotificationButtonConfig[]): void;
    setFullscreen(fullScreen: boolean): void;
    /**
     * Declares app views drawn over the player as OMID friendly obstructions so they don't
     * lower ad viewability. Registering a ref again replaces its purpose and reason. The
     * obstructions survive player re-creation, and a ref whose view is re-created is
     * registered again automatically. Deregister a view when it unmounts.
     * @platform ios (no-op on Android, resolves `{ registered: 0, failed: [] }`)
     */
    registerFriendlyObstructions(obstructions: FriendlyObstruction[]): Promise<FriendlyObstructionsResult>;
    /** @platform ios */
    deregisterFriendlyObstructions(refs: FriendlyObstructionTarget[]): void;
    /** @platform ios */
    deregisterAllFriendlyObstructions(): void;
    time(): Promise<number | null>;
    position(): Promise<number | null>;
    togglePIP(): void;
    setUpCastController(): void;
    presentCastDialog(): void;
    connectedDevice(): Promise<CastingDevice | null>;
    availableDevices(): Promise<CastingDevice[] | null>;
    castState(): Promise<number | null>;
    playerState(): Promise<number | null>;
    getAudioTracks(): Promise<AudioTrack[] | null>;
    getCurrentAudioTrack(): Promise<number | null>;
    setCurrentAudioTrack(index: number): void;
    setCurrentCaptions(index: number): void;
    getCurrentCaptions(): Promise<number | null>; 
    /**
     * Shows or hides individual control buttons. Unrecognised control names are ignored.
     * @platform ios
     */
    setVisibility(visibility: boolean, controls: JWControlType[]): void;
    /**
     * Reconfigures or recreates the player with a new configuration.
     * 
     * IMPORTANT: This method should only be called after the player has been properly
     * initialized and is ready (i.e., after onPlayerReady has fired). Calling this
     * method before the player is ready may lead to undefined behavior.
     * 
     * **Platform Behavior:**
     * 
     * - **iOS**: Always performs a complete player recreation by:
     *   1. Safely handling PiP state if active (waits for PiP to close)
     *   2. Performing complete cleanup of the current player instance
     *   3. Creating a new player instance with the provided config
     * 
     * - **Android**: Intelligently determines whether to recreate or reconfigure:
     *   - ~90% of cases: Reconfigures existing player (preserves player instance, faster)
     *   - ~10% of cases: Recreates player (only when necessary, e.g., license changes)
     *   - Automatically handles state preservation (fullscreen, PiP)
     * 
     * **Use this method when you need to:**
     * - Switch to a new playlist or video programmatically
     * - Update player configuration dynamically (e.g., from user settings)
     * - Handle content changes during PiP mode
     * - Write cross-platform code (same API works on both platforms)
     * 
     * **Do NOT use this method:**
     * - Before the player is ready (wait for onPlayerReady)
     * - When the player is not properly initialized
     * 
     * **For simple playlist updates, consider using `loadPlaylist()` instead.**
     * 
     * @example
     * ```typescript
     * // Cross-platform example - works the same on both iOS and Android
     * const switchVideo = () => {
     *   playerRef.current?.recreatePlayerWithConfig({
     *     license: 'YOUR_LICENSE_KEY',
     *     playlist: [{
     *       file: 'https://example.com/video.mp4',
     *       title: 'New Video'
     *     }],
     *     autostart: true
     *   });
     * };
     * 
     * // Use inside onPlayerReady
     * <JWPlayer
     *   ref={playerRef}
     *   config={initialConfig}
     *   onPlayerReady={() => {
     *     // Now safe to use recreatePlayerWithConfig
     *     console.log('Player ready, can switch content if needed');
     *   }}
     * />
     * ```
     * 
     * @param config The new configuration to apply
     * @throws May throw if called before player is ready or with invalid config
     */
    recreatePlayerWithConfig(config: JWPlayerConfig | JwConfig | LegacyIOSConfig): void;
    /**
     * Only called inside `onBeforeNextPlaylistItem` callback, and once per callback
     * @param playlistItem  `PlaylistItem` or  `JWPlaylistItem`
     */
    resolveNextPlaylistItem(playlistItem: PlaylistItem | JWPlaylistItem): void;
  }
}
