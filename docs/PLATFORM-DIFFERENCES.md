# Platform Differences Guide

This guide documents the differences between iOS and Android platforms when using JWPlayer React Native.

## Table of Contents

- [Overview](#overview)
- [Configuration Naming Differences](#configuration-naming-differences)
- [iOS-Specific Features](#ios-specific-features)
- [Android-Specific Features](#android-specific-features)
- [Cross-Platform Best Practices](#cross-platform-best-practices)
- [Common Gotchas](#common-gotchas)

---

## Overview

The JWPlayer React Native wrapper provides a **unified configuration interface** that works across both platforms. However, some features are platform-specific due to native SDK differences.

### Platform Detection

```typescript
import { Platform } from 'react-native';

const config: JWPlayerConfig = {
  license: Platform.OS === 'ios' ? 'IOS_LICENSE' : 'ANDROID_LICENSE',
  file: 'https://example.com/video.m3u8',
  
  // Platform-specific feature
  ...(Platform.OS === 'ios' && {
    styling: {
      colors: { buttons: '#FF0000' }
    }
  }),
  
  ...(Platform.OS === 'android' && {
    uiConfig: {
      hasControlbar: true,
      hasOverlay: true
    }
  })
};
```

---

## Configuration Naming Differences

### IMA DAI Settings

**Field Name Differences:**

| Feature | iOS Parser | Android Parser | **Recommended** |
|---------|-----------|----------------|-----------------|
| DAI Settings Object | `googimadai` | `imaDaiSettings` | `imaDaiSettings` ✅ |
| DAI Settings (alternate) | `googleimadaisettings` | `imaDaiSettings` | `imaDaiSettings` ✅ |
| IMA Settings Object | `imaSettings` | `imaSdkSettings` | `imaSdkSettings` ✅ |
| Video ID | `videoID` | `videoId` | `videoId` ✅ |
| CMS ID | `cmsID` | `cmsId` | `cmsId` ✅ |

**✅ Recommended Cross-Platform Config:**

```typescript
const config: JWPlayerConfig = {
  license: 'YOUR_LICENSE_KEY',
  file: 'https://example.com/video.m3u8',
  advertising: {
    client: 'dai',  // Works on both platforms
    imaDaiSettings: {  // Preferred naming
      videoId: 'tears-of-steel',  // camelCase
      cmsId: '2528370',           // camelCase
      streamType: 'hls'
    },
    imaSdkSettings: {  // Preferred naming
      language: 'en'
    }
  }
};
```

**iOS-Specific Naming (also supported):**

```typescript
// iOS can also use these alternate names
const iosConfig = {
  advertising: {
    client: 'GoogleIMADAI',  // iOS naming
    googimadai: {            // iOS naming
      videoID: '...',        // Uppercase ID
      cmsID: '...'           // Uppercase ID
    },
    imaSettings: {           // iOS uses "imaSettings"
      locale: 'en'
    }
  }
};
```

### Ad Client Values

| Ad Type | iOS Values | Android Values | **Recommended** |
|---------|-----------|----------------|-----------------|
| VAST | `'vast'`, `'VAST'` | `'vast'`, `'VAST'` | `'vast'` ✅ |
| Google IMA | `'googima'` | `'googima'`, `'IMA'`, `'GOOGIMA'` | `'googima'` ✅ |
| Google DAI | `'dai'`, `'GoogleIMADAI'` | `'IMA_DAI'` | `'dai'` ✅ |

**Example:**

```typescript
// ✅ Cross-platform
advertising: { client: 'dai' }

// ❌ Platform-specific
advertising: { client: 'GoogleIMADAI' }  // iOS only
advertising: { client: 'IMA_DAI' }       // Android only
```

### Playlist Item Fields

| Field | iOS | Android | **Recommended** |
|-------|-----|---------|-----------------|
| Media ID | `mediaid` | `mediaid` | `mediaId` ✅ |
| Ad Schedule | `adschedule` | `adschedule` | `adSchedule` ✅ |
| Feed ID | `feedid` | `feedid` | `feedId` ✅ |
| DAI Settings | `daiSetting` | `imaDaiSettings` | `imaDaiSettings` ✅ |
| Start Time | `starttime` | `starttime` | `startTime` ✅ |

---

## iOS-Specific Features

### 1. Styling Configuration

**iOS Only** - Android uses XML styling

```typescript
const config: JWPlayerConfig = {
  license: 'YOUR_LICENSE_KEY',
  file: 'https://example.com/video.m3u8',
  styling: {  // ⚠️ iOS ONLY
    colors: {
      buttons: '#FF0000',
      backgroundColor: '#000000',
      fontColor: '#FFFFFF',
      timeslider: {
        thumb: '#FF0000',
        rail: '#808080',
        slider: '#FF0000'
      }
    },
    font: {
      name: 'Helvetica',
      size: 14
    },
    showTitle: true,
    showDesc: true
  }
};
```

**Android Alternative:**

Use XML styling instead. See [Android Styling Guide](https://docs.jwplayer.com/players/docs/android-styling-guide).

### 2. Audio Session Configuration

**iOS Only** - Controls the audio session. `backgroundAudioEnabled` itself works on both platforms; on Android see [Background Audio Notification Buttons](#8-background-audio-notification-buttons) and [Audio Focus](#9-audio-focus).

```typescript
const config: JWPlayerConfig = {
  license: 'YOUR_LICENSE_KEY',
  file: 'https://example.com/video.m3u8',
  backgroundAudioEnabled: true,  // iOS and Android
  category: 'Playback',          // ⚠️ iOS ONLY
  categoryOptions: [             // ⚠️ iOS ONLY
    'MixWithOthers',
    'DuckOthers'
  ],
  mode: 'MoviePlayback'          // ⚠️ iOS ONLY
};
```

**Audio Session Categories:**
- `Ambient`: Mix with other audio, silence when locked
- `SoloAmbient`: Default, silences other audio
- `Playback`: For media playback
- `Record`: For recording
- `PlayAndRecord`: For VoIP
- `MultiRoute`: Multiple audio routes

**Category Options:**
- `MixWithOthers`: Mix with other audio
- `DuckOthers`: Lower volume of other audio
- `AllowBluetooth`: Allow Bluetooth A2DP
- `DefaultToSpeaker`: Route to speaker by default
- `InterruptSpokenAudioAndMix`: Interrupt spoken audio
- `AllowAirPlay`: Allow AirPlay

### 3. Caption Styling

**iOS Only** - Customize caption appearance

```typescript
const config: JWPlayerConfig = {
  license: 'YOUR_LICENSE_KEY',
  file: 'https://example.com/video.m3u8',
  styling: {  // ⚠️ iOS ONLY
    captionsStyle: {
      fontColor: '#FFFF00',
      fontSize: 16,
      backgroundColor: '#000000',
      backgroundOpacity: 75,
      windowColor: '#000000',
      windowOpacity: 0,
      edgeStyle: 'dropshadow',  // 'none' | 'dropshadow' | 'raised' | 'depressed' | 'uniform'
      fontFamily: 'Helvetica'
    }
  }
};
```

**Android:** Uses system accessibility settings for captions.

### 4. Interface Control

**iOS Only** - Control UI behavior

```typescript
const config: JWPlayerConfig = {
  license: 'YOUR_LICENSE_KEY',
  file: 'https://example.com/video.m3u8',
  interfaceBehavior: 'normal',  // ⚠️ iOS ONLY: 'normal' | 'hidden' | 'onscreen'
  interfaceFadeDelay: 3,         // ⚠️ iOS ONLY: Seconds before UI fades
  hideUIGroups: [                // ⚠️ iOS ONLY
    'settings_menu',
    'casting_menu',
    'quality_submenu'
  ]
};
```

### 5. FairPlay DRM

**iOS Only** - FairPlay DRM

```typescript
const config: JWPlayerConfig = {
  license: 'YOUR_LICENSE_KEY',
  sources: [{
    file: 'https://example.com/video.m3u8',
    drm: {
      fairplay: {  // ⚠️ iOS ONLY
        processSpcUrl: 'https://drm-server.com/spc',
        certificateUrl: 'https://drm-server.com/cert'
      }
    }
  }],
  // Global FairPlay settings (iOS only)
  processSpcUrl: 'https://drm-server.com/spc',
  fairplayCertUrl: 'https://drm-server.com/cert',
  contentUUID: 'unique-content-id'
};
```

### 6. External Playback (AirPlay)

**iOS Only**

```typescript
const config: JWPlayerConfig = {
  license: 'YOUR_LICENSE_KEY',
  file: 'https://example.com/video.m3u8',
  externalPlaybackSettings: {  // ⚠️ iOS ONLY
    playbackEnabled: true,
    usesExternalPlaybackWhileExternalScreenIsActive: true,
    videoGravity: 'resizeAspect'
  }
};
```

### 7. VoiceOver Overrides for Title/Description

**iOS Only · Requires iOS SDK 4.28.0+**

Per-playlist-item overrides for what VoiceOver reads for the title and description, instead of reading the text itself. Useful for correcting misreadings (e.g. "3m" read as "meters" rather than "minutes"). Ignored on Android.

```typescript
const playlistItem: JWPlaylistItem = {
  file: 'https://example.com/video.m3u8',
  title: '3m Highlights',
  titleAccessibilityLabel: 'Three minute highlights',   // ⚠️ iOS ONLY
  titleAccessibilityHint: 'Recorded live from Sunday\'s game',   // ⚠️ iOS ONLY
  description: 'Best plays',
  descriptionAccessibilityLabel: 'Best plays from Sunday',   // ⚠️ iOS ONLY
  descriptionAccessibilityHint: 'Includes the game-winning goal'   // ⚠️ iOS ONLY
};
```

### 8. Fullscreen Exit Reason

Both platforms can report a `reason` field on `onFullScreenExit` describing why fullscreen was exited, but the two wire formats are **not interchangeable** — see `FullScreenExitReasonIOS` and `FullScreenExitReasonAndroid` in `index.d.ts`.

- **iOS** (requires iOS SDK 4.28.0+): camelCase names, e.g. `userTappedDismissButton`. The SDK currently only ever reports `userTappedDismissButton`, `userTappedToggleButton`, `external`, or `unknown`; the type declares the remaining values for future SDK use.
- **Android**: hyphenated names, e.g. `user-tapped-dismiss-button`. The SDK currently only ever reports `user-tapped-dismiss-button`, `user-tapped-toggle-button`, `orientation-change`, `external`, or `unknown`; the remaining values are declared for future SDK use.
- **`onFullScreenExitRequested`** (fired before fullscreen teardown, not after) only carries `reason` on iOS — Android does not yet report a reason on this earlier event, only on `onFullScreenExit`.

```typescript
<JWPlayer
  onFullScreenExit={({ nativeEvent }) => {
    // nativeEvent.reason is set on both platforms, in each platform's own wire
    // format — branch on Platform.OS if you need to compare against a specific
    // reason rather than just logging/displaying it.
    console.log(nativeEvent.reason);
  }}
/>
```

### 9. Metadata Events

`onMeta` and `onMetadataCueParsed` share one payload shape on both platforms (`{ metadataType, metadataTime?, metadata?, ... }`, mirroring the web player), but the native SDKs do not expose the same sources. See [Metadata Events](./METADATA-EVENTS.md) for payloads.

| `metadataType` | iOS | Android | Notes |
|----------------|:---:|:-------:|-------|
| `id3` | `onMeta` | `onMeta`, `onMetadataCueParsed` | iOS reports `metadataTime`; Android does not know the cue time for ID3. |
| `date-range` | both | both | SCTE-35 markers arrive as attributes. iOS re-encodes binary attributes as `0x…` hex and, from JWPlayerKit 4.28.1, formats date attribute strings in UTC to the second (prefer `startDate` / `endDate` for millisecond precision); Android passes manifest strings, sorted by name, and adds `content`. |
| `program-date-time` | both | both | Android adds `content` (raw tag). |
| `emsg` | ❌ | both | The iOS SDK does not expose DASH event messages. |
| `external` | both | `onMeta` only | iOS reads `identifier`, Android reads the integer `id`; the wrapper derives each from the other, so an integer-string `identifier` is enough. The playback-time event on iOS needs JWPlayerKit 4.28.1+ (4.28.0 did not dispatch it, SDK 12315). |
| `media` | `onMeta` | `onMeta` | iOS: `duration`, `seekRange`, `drm`. Android: track-format details under `metadata`, fires on every format change. |
| `access-log` | `onMeta` | ❌ | Periodic bitrate / dropped-frame samples from `AVPlayer`. |
| `unknown` | ❌ | both | Reserved fallback for future Android cue types; does not fire with the current SDK. |

```typescript
<JWPlayer
  onMeta={({ nativeEvent }) => {
    // Narrow on metadataType; the TS union gives you the right `metadata` shape.
    if (nativeEvent.metadataType === 'date-range') {
      const scte = nativeEvent.metadata.attributes.find(a => a.name.startsWith('SCTE35'));
      // iOS: '0xFC30…' hex string; Android: the manifest's attribute string.
    }
  }}
/>
```

### 10. OMID Friendly Obstructions

`registerFriendlyObstructions`, `deregisterFriendlyObstructions` and `deregisterAllFriendlyObstructions` declare app views drawn over the player so OMID doesn't count them as covering the ad. They are iOS only for now; on Android they do nothing. `omidSupport` / `allowedOmidVendors` also work with `forceLegacyConfig` on iOS only. See [OMID Viewability](./OMID-VIEWABILITY.md).

---

## Android-Specific Features

### 1. UI Configuration

**Android Only** - Granular UI control

```typescript
const config: JWPlayerConfig = {
  license: 'YOUR_LICENSE_KEY',
  file: 'https://example.com/video.m3u8',
  uiConfig: {  // ⚠️ ANDROID ONLY
    hasOverlay: true,
    hasControlbar: true,
    hasCenterControls: true,
    hasNextUp: true,
    hasQualitySubMenu: true,
    hasCaptionsSubMenu: true,
    hasPlaybackRatesSubMenu: true,
    hasMenu: true,
    hasAds: true
  }
};
```

**⚠️ Important:** When using `uiConfig`, ALL unspecified elements default to `false`. You must explicitly enable each element you want visible.

**iOS Alternative:** Use `hideUIGroups` or `interfaceBehavior`.

### 2. TextureView

**Android Only**

```typescript
const config: JWPlayerConfig = {
  license: 'YOUR_LICENSE_KEY',
  file: 'https://example.com/video.m3u8',
  useTextureView: true  // ⚠️ ANDROID ONLY
};
```

**Use Case:** Required for applying transformations (rotation, scaling) to the video view.

### 3. Ad Rules

**Android Primary** (iOS has limited support)

```typescript
const config: JWPlayerConfig = {
  license: 'YOUR_LICENSE_KEY',
  playlist: [...],
  advertising: {
    client: 'vast',
    schedule: [...],
    rules: {
      startOn: 2,           // ✅ Both platforms
      frequency: 2,         // ✅ Both platforms
      timeBetweenAds: 300,  // ⚠️ ANDROID ONLY
      startOnSeek: 'pre'    // ⚠️ ANDROID ONLY
    }
  }
};
```

**Platform Support:**
- `startOn`: ✅ iOS, ✅ Android
- `frequency`: ✅ iOS, ✅ Android
- `timeBetweenAds`: ❌ iOS, ✅ Android
- `startOnSeek`: ❌ iOS, ✅ Android

### 4. Widevine DRM

**Android Only** - Widevine DRM

```typescript
const config: JWPlayerConfig = {
  license: 'YOUR_LICENSE_KEY',
  sources: [{
    file: 'https://example.com/video.mpd',
    drm: {
      widevine: {  // ⚠️ ANDROID ONLY
        url: 'https://license-server.com/license',
        keySetId: 'optional-key-id'
      }
    }
  }]
};
```

### 5. HTTP Headers

**Android Only**

```typescript
const playlistItem: JWPlaylistItem = {
  file: 'https://example.com/video.m3u8',
  httpheaders: {  // ⚠️ ANDROID ONLY
    'Authorization': 'Bearer token',
    'Custom-Header': 'value'
  }
};
```

### 6. Cross-Protocol Redirects

**Android Only**

```typescript
const config: JWPlayerConfig = {
  license: 'YOUR_LICENSE_KEY',
  file: 'https://example.com/video.m3u8',
  allowCrossProtocolRedirectsSupport: true  // ⚠️ ANDROID ONLY
};
```

### 7. Display Title/Description

**Android Only** (iOS always shows based on `showTitle`/`showDesc` in styling)

```typescript
const config: JWPlayerConfig = {
  license: 'YOUR_LICENSE_KEY',
  file: 'https://example.com/video.m3u8',
  displaytitle: true,        // ⚠️ ANDROID ONLY
  displaydescription: true   // ⚠️ ANDROID ONLY
};
```

### 8. Background Audio Notification Buttons

**Both platforms, different capabilities** - custom buttons in the background-audio notification and lock-screen controls.

```typescript
const config: JWPlayerConfig = {
  license: 'YOUR_LICENSE_KEY',
  file: 'https://example.com/video.m3u8',
  backgroundAudioEnabled: true,
  notificationButtons: [
    { id: 'like', icon: 'ic_like', title: 'Like', iosCommand: 'like' },
    { id: 'share', icon: 'ic_share', title: 'Share' }   // Android only: no iosCommand
  ]
};
// <JWPlayer onNotificationButtonClick={({ nativeEvent }) => ...} />   // both platforms
// playerRef.current.setNotificationButtons([...])                     // both platforms
```

| | Android | iOS |
|---|---|---|
| Which buttons | Any, with your own drawable `icon` | Only buttons with `iosCommand`: `like`, `dislike`, `bookmark` (one button each). In testing on iOS 27 only `like` is displayed, so put your primary action on `like` |
| Icon | `icon` (drawable name) | System icon; `icon` ignored |
| Label | `title` | `title` (where the system shows text) |
| `enabled` | Yes | Yes |
| Selected state | Change `title`/`icon` | `iosActive` |
| `inCompactView`, `placement` | Yes | Ignored |
| Several players | One player holds the notification at a time, normally the first with `backgroundAudioEnabled: true` to start playing. Other players: buttons not shown, no `onNotificationButtonClick`. The owner releases it only when unmounted or casting (not on a new `config`); another player takes over at its next first frame. See the [Configuration Reference](./CONFIG-REFERENCE.md#background-audio-notification-buttons) | The player that is playing: a player that is not playing does not take the commands from the one that has them; its buttons are applied when it starts playing, or straight away if no player has them. Known limitation (observed with JWPlayerKit 4.28.2): pausing any player pauses every player |

**iOS:** iOS offers only fixed `MPRemoteCommandCenter` commands, and the system decides whether and where feedback commands appear. In testing on iOS 27 only `like` is displayed (lock screen, Control Center and Dynamic Island); `bookmark` and `dislike` are accepted but not shown, so put your primary action on `like`. JWPlayerKit owns play/pause, next/previous, skip and the scrubber, but not like/dislike/bookmark, so the bridge can use those without conflicting with the SDK.

### 9. Audio Focus

**Android Only** - `audioFocusHandling: 'bridge' | 'sdk'`. See the [Configuration Reference](./CONFIG-REFERENCE.md#audio-focus).

**Both platforms** - the `onAudioFocusChange` event.

| | Android | iOS |
|---|---|---|
| When it fires | Only with `audioFocusHandling: 'sdk'` | Whenever `backgroundAudioEnabled` or `pipEnabled` is `true` |
| Values | `gained`, `lost`, `lostTransient`, `duck` | `lostTransient` (interruption began), `gained` (interruption ended) |

**iOS:** there is no audio focus; audio session interruptions (call, alarm, Siri) are the closest equivalent, and iOS ducks other apps' audio itself. Interruptions are handled through the audio session (`category`, `categoryOptions`, `mode`) and this library's interruption handling, which pauses on `lostTransient` and resumes after `gained` when the system allows it and `backgroundAudioEnabled` is `true`. The bridge resumes only a player that was playing (or paused by the system), not an idle player or one paused with `pause()`/`stop()` or by the user.

**Known issue (JWPlayerKit 4.28.2):** when an interruption ends, JWPlayerKit itself resumes every player, idle or paused ones included. This has been reported to the iOS SDK team; this release does not work around it. Because those players start playing, lock-screen buttons can also move to whichever of them starts last.

**Known limitation (observed with JWPlayerKit 4.28.2):** pausing any player pauses every player (`pause()`, the player UI, the lock screen, or unmounting a `<JWPlayer>`, which calls `pause()`). Design for one playing player at a time on iOS.

### 10. Pause Reason `audio-interruption`

`onPause` reports `nativeEvent.reason` on both platforms with the same values, except `audio-interruption`, which only Android reports (headphones or Bluetooth disconnected, or audio focus taken with `audioFocusHandling: 'sdk'`). iOS reports such pauses as `external` or `unknown`. Compare against both if you need to detect interruptions on each platform.

### 11. Captions Config

**Android Only** - the `captions` config object (appearance and `position`) is read by the Android SDK. On iOS use `styling.captionsStyle`. See the [Configuration Reference](./CONFIG-REFERENCE.md#captions-appearance-and-position).

### 12. Event Delivery

**Android, changed in 1.10.0** - player events are delivered to JavaScript as they occur while the app process is running (for example during background audio), and handlers receive a plain `{ nativeEvent }` object. (The bridge now sends every player event as a device event instead of a view event.) iOS is not changed in 1.10.0.

Use only `event.nativeEvent` in handlers shared by both platforms.

| | Android | iOS |
|---|---|---|
| While the app is in the background | Events are delivered as they occur while the app process is running. Before 1.10.0, on the New Architecture, they were held until the app returned to the foreground | Not changed in 1.10.0 |
| Handler argument | A plain `{ nativeEvent }` object | React synthetic event |
| `nativeEvent.target`, `target`, `currentTarget`, `timeStamp` | `undefined` | Present |
| `persist()`, `stopPropagation()` | Not present; calling them throws a `TypeError` | Present |
| Bubbling to parent views | No (before 1.10.0 the events bubbled) | No (direct events) |
| Handler prop added after mount | Called straight away | Registered at the next re-render (`config` or `controls` change) |

On Android, `nativeEvent.target === findNodeHandle(ref.current)` is now always `false`. Identify the player from the closure or a ref instead.

In handlers that now run in the background:

- Keep updating state (`setState` is safe in the background). Do not drop `onPlay`, `onPause`, `onComplete`, `onPlaylistItem` or `onTime` state: those events are not replayed when the app returns to the foreground.
- Guard only work that needs a visible UI (animations, navigation, alerts, visibility analytics) with `AppState.currentState === 'background'`. On Android, `AppState` is `'background'` whenever the activity is paused, Picture-in-Picture included.
- If a handler does skip events in the background, resync through the player ref when `AppState` changes to `'active'`.

```typescript
import { AppState } from 'react-native';

// playerId comes from the closure, not from event.nativeEvent.target.
<JWPlayer
  ref={playerRef}
  onTime={({ nativeEvent }) => {
    setPosition(playerId, nativeEvent.position);           // state: always
    if (AppState.currentState === 'background') return;    // visible-UI work only below
    animateProgressBar(playerId, nativeEvent.position);
  }}
/>

// Only needed if a handler skips events in the background.
useEffect(() => {
  const sub = AppState.addEventListener('change', async (next) => {
    if (next !== 'active' || !playerRef.current) return;
    setPlayerState(playerId, await playerRef.current.playerState());
    setPosition(playerId, await playerRef.current.position());
  });
  return () => sub.remove();
}, []);
```

---

## Cross-Platform Best Practices

### 1. Use Conditional Configuration

```typescript
import { Platform } from 'react-native';

const config: JWPlayerConfig = {
  license: Platform.OS === 'ios' ? IOS_LICENSE : ANDROID_LICENSE,
  file: 'https://example.com/video.m3u8',
  autostart: true,
  
  // iOS-specific features
  ...(Platform.OS === 'ios' && {
    styling: {
      colors: { buttons: '#FF0000' }
    },
    backgroundAudioEnabled: true
  }),
  
  // Android-specific features
  ...(Platform.OS === 'android' && {
    uiConfig: {
      hasControlbar: true,
      hasOverlay: true
    },
    useTextureView: true
  })
};
```

### 2. Unified Naming Convention

Always use the **recommended** cross-platform naming:

```typescript
// ✅ GOOD - Cross-platform
const config: JWPlayerConfig = {
  advertising: {
    client: 'dai',
    imaDaiSettings: {
      videoId: 'tears-of-steel',
      cmsId: '2528370'
    },
    imaSdkSettings: {
      language: 'en'
    }
  }
};

// ❌ AVOID - Platform-specific naming
const config: JWPlayerConfig = {
  advertising: {
    client: 'GoogleIMADAI',  // iOS-specific
    googimadai: {             // iOS-specific
      videoID: '...',         // Uppercase (iOS)
      cmsID: '...'            // Uppercase (iOS)
    }
  }
};
```

### 3. Handle DRM Properly

```typescript
import { Platform } from 'react-native';

const getDrmConfig = () => {
  if (Platform.OS === 'ios') {
    return {
      fairplay: {
        processSpcUrl: 'https://drm.example.com/fps',
        certificateUrl: 'https://drm.example.com/cert'
      }
    };
  } else {
    return {
      widevine: {
        url: 'https://drm.example.com/widevine'
      }
    };
  }
};

const config: JWPlayerConfig = {
  license: Platform.OS === 'ios' ? IOS_LICENSE : ANDROID_LICENSE,
  sources: [{
    file: Platform.OS === 'ios' 
      ? 'https://example.com/fairplay.m3u8'
      : 'https://example.com/widevine.mpd',
    label: '1080p',
    drm: getDrmConfig()
  }]
};
```

### 4. Test on Both Platforms

Always test configurations on both iOS and Android devices:

```typescript
// Helper function for testing
export const validateConfig = (config: JWPlayerConfig): string[] => {
  const warnings: string[] = [];
  
  if (Platform.OS === 'android' && config.styling) {
    warnings.push('`styling` is iOS-only. Use XML styling on Android.');
  }
  
  if (Platform.OS === 'ios' && config.uiConfig) {
    warnings.push('`uiConfig` is Android-only. iOS uses native UI.');
  }
  
  if (Platform.OS === 'ios' && config.useTextureView) {
    warnings.push('`useTextureView` is Android-only.');
  }
  
  return warnings;
};
```

---

## Common Gotchas

### 1. IMA DAI Naming Confusion

❌ **Wrong:**
```typescript
// Mixing iOS and Android naming
advertising: {
  client: 'GoogleIMADAI',  // iOS naming
  imaDaiSettings: {        // Android naming
    videoID: '...',        // iOS casing
    cmsId: '...'           // Android casing
  }
}
```

✅ **Correct:**
```typescript
advertising: {
  client: 'dai',        // Cross-platform
  imaDaiSettings: {     // Preferred
    videoId: '...',     // camelCase
    cmsId: '...'        // camelCase
  }
}
```

### 2. UI Configuration Defaults

❌ **Wrong (Android):**
```typescript
// Only specifying some UI elements
uiConfig: {
  hasControlbar: true
  // Oops! All other elements are now hidden
}
```

✅ **Correct (Android):**
```typescript
// Specify ALL elements you want visible
uiConfig: {
  hasOverlay: true,
  hasControlbar: true,
  hasCenterControls: true,
  hasNextUp: true,
  hasQualitySubMenu: true,
  hasCaptionsSubMenu: true,
  hasMenu: true,
  hasAds: true
}
```

### 3. License Keys

❌ **Wrong:**
```typescript
// Using same license for both platforms
const config = {
  license: 'SINGLE_LICENSE_KEY'  // Won't work!
};
```

✅ **Correct:**
```typescript
import { Platform } from 'react-native';

const config = {
  license: Platform.OS === 'ios' 
    ? process.env.IOS_LICENSE_KEY
    : process.env.ANDROID_LICENSE_KEY
};
```

### 4. Styling vs UI Config

❌ **Wrong:**
```typescript
// Trying to use both
const config = {
  styling: { ... },   // iOS
  uiConfig: { ... }   // Android
  // Will be ignored on wrong platform
};
```

✅ **Correct:**
```typescript
const config = {
  ...(Platform.OS === 'ios' && {
    styling: { ... }
  }),
  ...(Platform.OS === 'android' && {
    uiConfig: { ... }
  })
};
```

### 5. Ad Rules Assumptions

❌ **Wrong:**
```typescript
// Assuming full ad rules support on iOS
advertising: {
  client: 'vast',
  rules: {
    startOn: 2,
    timeBetweenAds: 300  // iOS doesn't support this!
  }
}
```

✅ **Correct:**
```typescript
advertising: {
  client: 'vast',
  rules: {
    startOn: 2,
    frequency: 2,
    ...(Platform.OS === 'android' && {
      timeBetweenAds: 300,
      startOnSeek: 'pre'
    })
  }
}
```

### 6. IMA Ad Breaks Are Skipped While Casting (iOS)

Starting with JWPlayerKit 4.28.0, iOS drops IMA ad breaks while a Chromecast
session is active. Previously the break played on the sending phone while the
content was on the TV, so nobody saw the ad. There is no opt-out. Each skipped
break is reported through `onPlayerAdWarning` with `code: 70013`, so handle that
code as informational rather than as a failed ad request:

```typescript
<JWPlayer
  onPlayerAdWarning={({ nativeEvent }) => {
    if (nativeEvent.code === 70013) {
      // Ad break dropped because a cast session is active; nothing to fix.
      return;
    }
    reportAdWarning(nativeEvent);
  }}
/>
```

### 7. Stalled IMA Ads End and Content Resumes (iOS)

On iOS before 26.6, WebKit can terminate the web content process running an IMA
ad session, which used to leave the player stuck on the ad. Starting with
JWPlayerKit 4.28.2 the player ends that ad, resumes content, and reports
`onPlayerAdWarning` with `code: 70014`. Like `70013`, treat it as informational:
the ad did not complete, but playback recovered on its own.

---

## Summary Table

| Feature | iOS | Android | Recommendation |
|---------|-----|---------|----------------|
| **Styling** | ✅ Full | ❌ Use XML | Platform-specific |
| **UI Config** | ❌ Use hideUIGroups | ✅ Full | Platform-specific |
| **Background Audio** (`backgroundAudioEnabled`) | ✅ | ✅ | Cross-platform |
| **Notification / lock-screen buttons** (`notificationButtons`) | ⚠️ `like` / `dislike` / `bookmark` commands only | ✅ | Platform-aware, see [Background Audio Notification Buttons](#8-background-audio-notification-buttons) |
| **`audioFocusHandling`** | ❌ | ✅ | Android only; `onAudioFocusChange` fires on both, see [Audio Focus](#9-audio-focus) |
| **Events delivered while in the background** | Not changed in 1.10.0 | ✅ From 1.10.0 | Use only `event.nativeEvent`, see [Event Delivery](#12-event-delivery) |
| **`setVisibility`** (individual control buttons) | ✅ | ❌ No-op, group-level only via `uiConfig` | iOS only, see [README](../README.md#control-button-visibility) |
| **Caption Styling** | ✅ Full | ❌ System settings | iOS only |
| **FairPlay DRM** | ✅ | ❌ | iOS only |
| **Widevine DRM** | ❌ | ✅ | Android only |
| **Ad Rules (full)** | ⚠️ Limited | ✅ Full | Platform-aware |
| **HTTP Headers** | ❌ | ✅ | Android only |
| **TextureView** | ❌ | ✅ | Android only |
| **AirPlay** | ✅ | ❌ | iOS only |
| **Title/description VoiceOver overrides** (`titleAccessibilityLabel` etc.) | ✅ | ❌ | iOS only |
| **Fullscreen exit `reason`** on `onFullScreenExit` | ✅ | ✅ | Different wire format per platform, see §8 |
| **Fullscreen exit `reason`** on `onFullScreenExitRequested` | ✅ | ❌ | iOS only |
| **`onMeta` / `onMetadataCueParsed`**: `date-range` (incl. SCTE-35), `program-date-time` | ✅ | ✅ | Cross-platform, see §9 |
| **`onMeta`** `id3` | ✅ | ✅ | Cross-platform; `metadataTime` iOS only, see §9 |
| **`onMetadataCueParsed`** `id3` | ❌ | ✅ | Android only |
| **`onMeta`** `emsg` (DASH event messages) | ❌ | ✅ | Android only |
| **`onMeta`** `external` (`externalMetadata` cue points) | ✅ | ✅ | An integer-string `identifier` covers both platforms, see §9 |
| **`onMeta`** `access-log` (bitrate / dropped frames) | ✅ | ❌ | iOS only |
| **IMA DAI** | ✅ | ✅ | Use `imaDaiSettings` |
| **VAST/IMA** | ✅ | ✅ | Fully cross-platform |

---

## See Also

- [Configuration Reference](./CONFIG-REFERENCE.md) - Complete config documentation
- [Migration Guide](./MIGRATION-GUIDE.md) - Upgrading from legacy configs
- [TypeScript Example](../Example/app/jsx/screens/TypeScriptExample.tsx) - Example with platform-specific configurations

---

*Last Updated: October 2025*  
*SDK Version: JWPlayer React Native*

