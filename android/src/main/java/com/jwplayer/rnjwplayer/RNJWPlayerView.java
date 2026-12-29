package com.jwplayer.rnjwplayer;


import android.annotation.SuppressLint;
import android.app.Activity;
import android.app.ActivityManager;
import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.DialogInterface;
import android.content.Intent;
import android.content.IntentFilter;
import android.content.pm.ActivityInfo;
import android.graphics.Color;
import android.graphics.PorterDuff;
import android.graphics.drawable.Drawable;
import android.graphics.drawable.LayerDrawable;
import android.media.AudioAttributes;
import android.media.AudioFocusRequest;
import android.media.AudioManager;
import android.os.Build;
import android.os.Handler;
import android.os.Looper;
import android.util.Log;
import android.view.KeyEvent;
import android.view.View;
import android.view.View.MeasureSpec;
import android.view.ViewGroup;
import android.view.ViewParent;
import android.view.Window;
import android.view.WindowManager;
import android.widget.LinearLayout;
import android.widget.RelativeLayout;

import androidx.activity.OnBackPressedCallback;
import androidx.annotation.NonNull;
import androidx.appcompat.app.AppCompatActivity;
import androidx.lifecycle.Lifecycle;
import androidx.lifecycle.LifecycleEventObserver;
import androidx.lifecycle.LifecycleObserver;
import androidx.lifecycle.LifecycleOwner;
import androidx.lifecycle.LifecycleRegistry;

import com.facebook.react.ReactActivity;
import com.facebook.react.bridge.Arguments;
import com.facebook.react.bridge.LifecycleEventListener;
import com.facebook.react.bridge.ReactApplicationContext;
import androidx.annotation.Nullable;
import com.jwplayer.pub.api.AudioFocusChange;
import com.jwplayer.pub.api.ExoPlayerSettings;
import com.facebook.react.bridge.ReadableArray;
import com.facebook.react.bridge.ReadableMap;
import com.facebook.react.bridge.ReadableType;
import com.facebook.react.bridge.WritableArray;
import com.facebook.react.bridge.WritableMap;
import com.facebook.react.common.MapBuilder;
import com.facebook.react.uimanager.ThemedReactContext;
import com.google.common.collect.ImmutableMap;
import com.google.gson.Gson;
import com.jwplayer.pub.api.JWPlayer;
import com.jwplayer.pub.api.JsonHelper;
import com.jwplayer.pub.api.UiGroup;
import com.jwplayer.pub.api.background.MediaService;
import com.jwplayer.pub.api.background.MediaServiceController;
import com.jwplayer.pub.api.configuration.PlayerConfig;
import com.jwplayer.pub.api.configuration.UiConfig;
import com.jwplayer.pub.api.configuration.ads.AdvertisingConfig;
import com.jwplayer.pub.api.events.AdBreakEndEvent;
import com.jwplayer.pub.api.events.AdBreakIgnoredEvent;
import com.jwplayer.pub.api.events.AdBreakStartEvent;
import com.jwplayer.pub.api.events.AdClickEvent;
import com.jwplayer.pub.api.events.AdCompanionsEvent;
import com.jwplayer.pub.api.events.AdCompleteEvent;
import com.jwplayer.pub.api.events.AdErrorEvent;
import com.jwplayer.pub.api.events.AdImpressionEvent;
import com.jwplayer.pub.api.events.AdLoadedEvent;
import com.jwplayer.pub.api.events.AdLoadedXmlEvent;
import com.jwplayer.pub.api.events.AdMetaEvent;
import com.jwplayer.pub.api.events.AdPauseEvent;
import com.jwplayer.pub.api.events.AdPlayEvent;
import com.jwplayer.pub.api.events.AdRequestEvent;
import com.jwplayer.pub.api.events.AdScheduleEvent;
import com.jwplayer.pub.api.events.AdSkippedEvent;
import com.jwplayer.pub.api.events.AdStartedEvent;
import com.jwplayer.pub.api.events.AdTimeEvent;
import com.jwplayer.pub.api.events.AdViewableImpressionEvent;
import com.jwplayer.pub.api.events.AdWarningEvent;
import com.jwplayer.pub.api.events.AudioTrackChangedEvent;
import com.jwplayer.pub.api.events.AudioTracksEvent;
import com.jwplayer.pub.api.events.BeforeCompleteEvent;
import com.jwplayer.pub.api.events.BeforePlayEvent;
import com.jwplayer.pub.api.events.BufferEvent;
import com.jwplayer.pub.api.events.CaptionsChangedEvent;
import com.jwplayer.pub.api.events.CaptionsListEvent;
import com.jwplayer.pub.api.events.CastEvent;
import com.jwplayer.pub.api.events.CompleteEvent;
import com.jwplayer.pub.api.events.ControlBarVisibilityEvent;
import com.jwplayer.pub.api.events.ControlsEvent;
import com.jwplayer.pub.api.events.DisplayClickEvent;
import com.jwplayer.pub.api.events.ErrorEvent;
import com.jwplayer.pub.api.events.EventType;
import com.jwplayer.pub.api.events.FirstFrameEvent;
import com.jwplayer.pub.api.events.FullscreenEvent;
import com.jwplayer.pub.api.events.FullscreenExitReasonEvent;
import com.jwplayer.pub.api.events.IdleEvent;
import com.jwplayer.pub.api.events.MetaEvent;
import com.jwplayer.pub.api.events.MetadataCueParsedEvent;
import com.jwplayer.pub.api.events.InPlaylistTimedMetadataEvent;
import com.jwplayer.pub.api.events.EventMessageMetadataEvent;
import com.jwplayer.pub.api.events.ExternalMetadataEvent;
import com.jwplayer.pub.api.events.PauseEvent;
import com.jwplayer.pub.api.events.PipCloseEvent;
import com.jwplayer.pub.api.events.PipOpenEvent;
import com.jwplayer.pub.api.events.PlayEvent;
import com.jwplayer.pub.api.events.PlaybackRateChangedEvent;
import com.jwplayer.pub.api.events.PlaylistCompleteEvent;
import com.jwplayer.pub.api.events.PlaylistEvent;
import com.jwplayer.pub.api.events.PlaylistItemEvent;
import com.jwplayer.pub.api.events.ReadyEvent;
import com.jwplayer.pub.api.events.SeekEvent;
import com.jwplayer.pub.api.events.SeekedEvent;
import com.jwplayer.pub.api.events.PlaylistItemMetadataChangedEvent;
import com.jwplayer.pub.api.events.SetupErrorEvent;
import com.jwplayer.pub.api.events.TimeEvent;
import com.jwplayer.pub.api.events.listeners.AdvertisingEvents;
import com.jwplayer.pub.api.events.listeners.CastingEvents;
import com.jwplayer.pub.api.events.listeners.PipPluginEvents;
import com.jwplayer.pub.api.events.listeners.VideoPlayerEvents;
import com.jwplayer.pub.api.fullscreen.ExtensibleFullscreenHandler;
import com.jwplayer.pub.api.fullscreen.FullscreenDialog;
import com.jwplayer.pub.api.fullscreen.FullscreenHandler;
import com.jwplayer.pub.api.fullscreen.delegates.DeviceOrientationDelegate;
import com.jwplayer.pub.api.fullscreen.delegates.DialogLayoutDelegate;
import com.jwplayer.pub.api.fullscreen.delegates.SystemUiDelegate;
import com.jwplayer.pub.api.license.LicenseUtil;
import com.jwplayer.pub.api.media.captions.Caption;
import com.jwplayer.pub.api.media.playlists.PlaylistItem;
import com.jwplayer.ui.views.CueMarkerSeekbar;

import org.json.JSONObject;

import java.util.ArrayList;
import java.util.Arrays;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Objects;

public class RNJWPlayerView extends RelativeLayout implements
        VideoPlayerEvents.OnFullscreenListener,
        VideoPlayerEvents.OnFullscreenDidDismissListener,
        VideoPlayerEvents.OnReadyListener,
        VideoPlayerEvents.OnPlayListener,
        VideoPlayerEvents.OnPauseListener,
        VideoPlayerEvents.OnCompleteListener,
        VideoPlayerEvents.OnIdleListener,
        VideoPlayerEvents.OnErrorListener,
        VideoPlayerEvents.OnSetupErrorListener,
        VideoPlayerEvents.OnBufferListener,
        VideoPlayerEvents.OnTimeListener,
        VideoPlayerEvents.OnPlaylistListener,
        VideoPlayerEvents.OnPlaylistItemListener,
        VideoPlayerEvents.OnPlaylistItemMetadataChangedListener,
        VideoPlayerEvents.OnPlaylistCompleteListener,
        VideoPlayerEvents.OnAudioTracksListener,
        VideoPlayerEvents.OnAudioTrackChangedListener,
        VideoPlayerEvents.OnControlsListener,
        VideoPlayerEvents.OnControlBarVisibilityListener,
        VideoPlayerEvents.OnDisplayClickListener,
        VideoPlayerEvents.OnFirstFrameListener,
        VideoPlayerEvents.OnSeekListener,
        VideoPlayerEvents.OnSeekedListener,
        VideoPlayerEvents.OnPlaybackRateChangedListener,
        VideoPlayerEvents.OnCaptionsListListener,
        VideoPlayerEvents.OnCaptionsChangedListener,
        VideoPlayerEvents.OnMetaListener,
        VideoPlayerEvents.OnMetaDataCueParsedListener,
        VideoPlayerEvents.OnInPlaylistTimedMetadataListener,
        VideoPlayerEvents.OnEventMessageMetadataListener,
        VideoPlayerEvents.OnExternalMetadataListener,
        VideoPlayerEvents.PlaylistItemCallbackListener,

        CastingEvents.OnCastListener,

        PipPluginEvents.OnPipCloseListener,
        PipPluginEvents.OnPipOpenListener,

        AdvertisingEvents.OnBeforePlayListener,
        AdvertisingEvents.OnBeforeCompleteListener,
        AdvertisingEvents.OnAdPauseListener,
        AdvertisingEvents.OnAdPlayListener,
        AdvertisingEvents.OnAdRequestListener,
        AdvertisingEvents.OnAdScheduleListener,
        AdvertisingEvents.OnAdStartedListener,
        AdvertisingEvents.OnAdBreakStartListener,
        AdvertisingEvents.OnAdBreakEndListener,
        AdvertisingEvents.OnAdClickListener,
        AdvertisingEvents.OnAdCompleteListener,
        AdvertisingEvents.OnAdCompanionsListener,
        AdvertisingEvents.OnAdErrorListener,
        AdvertisingEvents.OnAdImpressionListener,
        AdvertisingEvents.OnAdMetaListener,
        AdvertisingEvents.OnAdSkippedListener,
        AdvertisingEvents.OnAdTimeListener,
        AdvertisingEvents.OnAdViewableImpressionListener,
        AdvertisingEvents.OnAdBreakIgnoredListener,
        AdvertisingEvents.OnAdWarningListener,
        AdvertisingEvents.OnAdLoadedListener,
        AdvertisingEvents.OnAdLoadedXmlListener,

        AudioManager.OnAudioFocusChangeListener,

        LifecycleEventListener, LifecycleOwner {
    public RNJWPlayer mPlayerView = null;
    public JWPlayer mPlayer = null;

    private ViewGroup mRootView;
    private boolean mIsFullscreen = false;
    // The SDK posts its calls to this handler, so one can still arrive after the player was destroyed
    // or recreated. The handlers ignore calls once they are no longer the current one.
    private FullscreenHandler mFullscreenHandler;

    // An app that targets SDK 36 no longer gets Back as a key event on Android 16 and later, so the
    // player view cannot catch it. Without this callback Back reaches the app's navigator, which
    // pops the screen under the fullscreen player.
    private final OnBackPressedCallback mFullscreenBackCallback = new OnBackPressedCallback(true) {
        @Override
        public void handleOnBackPressed() {
            exitFullscreenOnBack();
        }
    };

    // Props
    ReadableMap mConfig = null;
    ReadableArray mPlaylistProp = null;
    ReadableMap mColors = null;

    Boolean backgroundAudioEnabled = false;

    Boolean landscapeOnFullScreen = false;
    Boolean fullScreenOnLandscape = false;
    Boolean portraitOnExitFullScreen = false;
    Boolean exitFullScreenOnPortrait = false;
    Boolean playerInModal = false;

    Number currentPlayingIndex;

    private static final String TAG = "RNJWPlayerView";

    static ReactActivity mActivity;

    Window mWindow;

    public static AudioManager audioManager;

    final Object focusLock = new Object();

    AudioFocusRequest focusRequest;

    boolean hasAudioFocus = false;
    /**
     * True when the config asks the JW SDK to manage audio focus (audioFocusHandling: "sdk").
     * The bridge's own focus handling below is then off, so the two never react to the same
     * focus change.
     */
    private boolean sdkAudioFocusHandling = false;
    boolean playbackDelayed = false;
    boolean playbackNowAuthorized = false;
    boolean userPaused = false;
    boolean wasInterrupted = false;

    private static int sessionDepth = 0;
    boolean isInBackground = false;

    private final ReactApplicationContext mAppContext;

    private ThemedReactContext mThemedReactContext;

    private MediaServiceController mMediaServiceController;
    /** Custom background-audio notification buttons from the config / setNotificationButtons. */
    private java.util.List<RNServiceMediaApi.ButtonSpec> mNotificationButtons = java.util.Collections.emptyList();
    @Nullable
    private RNServiceMediaApi mServiceMediaApi;
    private PipHandlerReceiver mReceiver = null;

    // Add completion handler field
    PlaylistItemDecision itemUpdatePromise = null;

    // Flag to prevent race conditions during player destruction
    private volatile boolean isDestroying = false;

    private void doBindService() {
        if (mMediaServiceController != null) {
            if (!isBackgroundAudioServiceRunning()) {
                // This may not be your expected behavior, but is necessary to avoid crashing
                // Do not use multiple player instances with background audio enabled

                // don't rebind me if the service is already active with a player.
                mMediaServiceController.bindService();
            }
        }
    }

    /**
     * Builds the background-audio controller with the bridge's ServiceMediaApi, so custom
     * notification buttons (if any) are shown and their taps reach JS.
     */
    private MediaServiceController newMediaServiceController() {
        mServiceMediaApi = new RNServiceMediaApi(mPlayer, mNotificationButtons, this::emitNotificationButtonClick);
        return new MediaServiceController.Builder((AppCompatActivity) mActivity, mPlayer)
                .serviceMediaApi(mServiceMediaApi)
                .build();
    }

    /** Replaces the custom notification buttons; applied straight away if background audio is running. */
    public void setNotificationButtons(@Nullable ReadableArray buttons) {
        mNotificationButtons = RNServiceMediaApi.parse(buttons);
        if (mServiceMediaApi != null) {
            mServiceMediaApi.setButtons(mNotificationButtons);
        }
    }

    private void emitNotificationButtonClick(String id) {
        WritableMap event = Arguments.createMap();
        event.putString("id", id);
        emitImmediateEvent("onNotificationButtonClick", event);
    }

    /**
     * Name of the module-level device event that carries every player event to JS. The JS
     * component subscribes to it and calls the matching {@code on*} prop.
     */
    static final String IMMEDIATE_EVENT = "RNJWPlayerImmediateEvent";

    /**
     * Sends a view event as a device event instead of a view (RCTEventEmitter) event.
     *
     * <p>View events go through the event dispatcher, which flushes on Choreographer frames. While
     * the app is in the background no frames are drawn, so a tap on a notification button (or an
     * audio-focus change) would sit in the queue until the app comes back to the foreground. Device
     * events are posted straight to the JS thread, so they arrive while backgrounded. Each event is
     * sent exactly once, on this path only, so the prop is never called twice.
     */
    /**
     * Sends a player event by its view-event name ({@code topX}) on the device-event path, calling
     * the JS prop registered for it in {@link RNJWPlayerViewManager} ({@code onX}, except the two
     * names below that don't follow the pattern).
     */
    private void emitViewEvent(String topName, WritableMap payload) {
        String handlerName;
        if ("topOnPlayerReady".equals(topName)) {
            handlerName = "onPlayerReady";
        } else if ("topFirstFrame".equals(topName)) {
            handlerName = "onLoaded";
        } else {
            handlerName = "on" + topName.substring(3);
        }
        emitImmediateEvent(handlerName, payload);
    }

    private void emitImmediateEvent(String handlerName, WritableMap payload) {
        WritableMap event = Arguments.createMap();
        event.putInt("reactTag", getId());
        event.putString("handler", handlerName);
        event.putMap("payload", payload);
        ThemedReactContext themed = getReactContext();
        ReactApplicationContext context = themed != null ? themed.getReactApplicationContext() : null;
        if (context != null && context.hasActiveReactInstance()) {
            context.emitDeviceEvent(IMMEDIATE_EVENT, event);
        }
    }

    private void doUnbindService() {
        if (mMediaServiceController != null) {
            mMediaServiceController.unbindService();
            mMediaServiceController = null;
        }
        // The ServiceMediaApi belongs to the unbound controller; drop it so setNotificationButtons
        // doesn't poke a dead service and the old player isn't retained.
        mServiceMediaApi = null;
    }

    private static boolean contextHasBug(Context context) {
        return context == null ||
                context.getResources() == null ||
                context.getResources().getConfiguration() == null;
    }

    private static Context getNonBuggyContext(ThemedReactContext reactContext,
                                              ReactApplicationContext appContext) {
        Context superContext = reactContext;
        if (!contextHasBug(appContext.getCurrentActivity())) {
            superContext = appContext.getCurrentActivity();
        } else if (contextHasBug(superContext)) {
            // we have the bug! let's try to find a better context to use
            if (!contextHasBug(reactContext.getCurrentActivity())) {
                superContext = reactContext.getCurrentActivity();
            } else if (!contextHasBug(reactContext.getApplicationContext())) {
                superContext = reactContext.getApplicationContext();
            } else {
                // ¯\_(ツ)_/¯
            }
        }
        return superContext;
    }

    private boolean isBackgroundAudioServiceRunning() {
        ActivityManager manager = (ActivityManager) mAppContext.getSystemService(Context.ACTIVITY_SERVICE);
        for (ActivityManager.RunningServiceInfo service : manager.getRunningServices(Integer.MAX_VALUE)) {
            if (MediaService.class.getName().equals(service.service.getClassName())) {
                Log.w(TAG, "MediaService is already running with another player loaded. To avoid crashing, this player (React tag "
                        + getId() + ") will not be loaded into the background service.");
                return true;
            }
        }
        return false;
    }

    public RNJWPlayerView(ThemedReactContext reactContext, ReactApplicationContext appContext) {
        super(getNonBuggyContext(reactContext, appContext));
        mAppContext = appContext;

        registry.setCurrentState(Lifecycle.State.CREATED);
        mThemedReactContext = reactContext;

        mActivity = (ReactActivity) getActivity();
        if (mActivity != null) {
            mWindow = mActivity.getWindow();
        }

        if (mActivity != null) {
            mActivity.getLifecycle().addObserver(lifecycleObserver);
        }

        mRootView = mActivity.findViewById(android.R.id.content);

        getReactContext().addLifecycleEventListener(this);
    }

    @Override
    protected void onLayout(boolean changed, int l, int t, int r, int b) {
        super.onLayout(changed, l, t, r, b);
        
        // Standard React Native layout handling
        // Since we're no longer constantly swapping views, this is simpler
        // In fullscreen and PiP the player view is laid out by the window it was moved to
        if (mPlayerView != null && mPlayerView.getParent() == this) {
            mPlayerView.layout(0, 0, r - l, b - t);
        }
    }

    private LifecycleObserver lifecycleObserver = new LifecycleEventObserver() {
        @Override
        public void onStateChanged(@NonNull LifecycleOwner source, @NonNull Lifecycle.Event event) {
            if (event.getTargetState() == Lifecycle.State.DESTROYED) {
                return; // no op: handled elsewhere
            }
            registry.setCurrentState(event.getTargetState());
        }
    };

    public ReactApplicationContext getAppContext() {
        return mAppContext;
    }

    public ThemedReactContext getReactContext() {
        return mThemedReactContext;
    }

    public Activity getActivity() {
        if (!contextHasBug(mAppContext.getCurrentActivity())) {
            return mAppContext.getCurrentActivity();
        } else if (contextHasBug(mThemedReactContext)) {
            if (!contextHasBug(mThemedReactContext.getCurrentActivity())) {
                return mThemedReactContext.getCurrentActivity();
            } else if (!contextHasBug(mThemedReactContext.getApplicationContext())) {
                return (Activity) mThemedReactContext.getApplicationContext();
            }
        }

        return mThemedReactContext.getReactApplicationContext().getCurrentActivity();
    }

    // The registry for lifecycle events. Required by player object. Main use case if for garbage collection / teardown
    private final LifecycleRegistry registry = new LifecycleRegistry(this);

    @NonNull
    @Override
    public Lifecycle getLifecycle() {
        return registry;
    }

    // // closest to `ondestroy` for a view without listening to the activity event
    // // The activity event can be deceptive in React-Native
    // @Override
    // protected void onDetachedFromWindow() {
    //     super.onDetachedFromWindow();
    //     registry.setCurrentState(Lifecycle.State.DESTROYED);
    // }

    public void destroyPlayer() {
        if (mPlayer != null && !isDestroying) {
            isDestroying = true;
            
            // Disable touch events immediately to prevent race conditions
            if (mPlayerView != null) {
                Handler mainHandler = new Handler(Looper.getMainLooper());
                mainHandler.post(() -> {
                    if (mPlayerView != null) {
                        mPlayerView.setClickable(false);
                        mPlayerView.setFocusable(false);
                        mPlayerView.setEnabled(false);
                        mPlayerView.setOnTouchListener(null);
                    }
                });
            }
            
            unRegisterReceiver();

            // If we are casting we need to break the cast session as there is no simple
            // way to reconnect to an existing session if the player that created it is dead

            // If this doesn't match your use case, using a single player object and load content
            // into it rather than creating a new player for every piece of content.
            mPlayer.stop();

            // send signal to JW SDK player is destroyed
            registry.setCurrentState(Lifecycle.State.DESTROYED);

            // Stop listening to activities lifecycle
            mActivity.getLifecycle().removeObserver(lifecycleObserver);
            mPlayer.deregisterActivityForPip();

            // Remove playlist item callback listener
            mPlayer.removePlaylistItemCallbackListener();

            // Detach the SDK audio-focus listener so the destroyed player can't call back into this view.
            try {
                mPlayer.getExoPlayerSettings().setAudioFocusListener(null);
            } catch (Exception e) {
                Log.w(TAG, "Couldn't clear the SDK audio-focus listener", e);
            }

            mPlayer.removeListeners(this,
                    // VideoPlayerEvents
                    EventType.READY,
                    EventType.PLAY,
                    EventType.PAUSE,
                    EventType.COMPLETE,
                    EventType.IDLE,
                    EventType.ERROR,
                    EventType.SETUP_ERROR,
                    EventType.BUFFER,
                    EventType.TIME,
                    EventType.PLAYLIST,
                    EventType.PLAYLIST_ITEM,
                    EventType.PLAYLIST_ITEM_METADATA_CHANGED,
                    EventType.PLAYLIST_COMPLETE,
                    EventType.FIRST_FRAME,
                    EventType.CONTROLS,
                    EventType.FULLSCREEN_DID_DISMISS,
                    EventType.CONTROLBAR_VISIBILITY,
                    EventType.DISPLAY_CLICK,
                    EventType.FULLSCREEN,
                    EventType.SEEK,
                    EventType.SEEKED,
                    EventType.PLAYBACK_RATE_CHANGED,
                    EventType.CAPTIONS_LIST,
                    EventType.CAPTIONS_CHANGED,
                    EventType.META,
                    EventType.METADATA_CUE_PARSED,
                    EventType.IN_PLAYLIST_TIMED_METADATA,
                    EventType.EVENT_MESSAGE_METADATA,
                    EventType.EXTERNAL_METADATA,

                    // Ad events
                    EventType.BEFORE_PLAY,
                    EventType.BEFORE_COMPLETE,
                    EventType.AD_BREAK_START,
                    EventType.AD_BREAK_END,
                    EventType.AD_BREAK_IGNORED,
                    EventType.AD_CLICK,
                    EventType.AD_COMPANIONS,
                    EventType.AD_COMPLETE,
                    EventType.AD_ERROR,
                    EventType.AD_IMPRESSION,
                    EventType.AD_WARNING,
                    EventType.AD_LOADED,
                    EventType.AD_LOADED_XML,
                    EventType.AD_META,
                    EventType.AD_PAUSE,
                    EventType.AD_PLAY,
                    EventType.AD_REQUEST,
                    EventType.AD_SCHEDULE,
                    EventType.AD_SKIPPED,
                    EventType.AD_STARTED,
                    EventType.AD_TIME,
                    EventType.AD_VIEWABLE_IMPRESSION,
                    // Cast event
                    EventType.CAST,
                    // Pip events
                    EventType.PIP_CLOSE,
                    EventType.PIP_OPEN
            );

            mPlayer = null;

            showViewsHiddenForPip();

            // Undo fullscreen through the handler, which closes the fullscreen dialog or restores the
            // window right away. Asking the player would only take effect once the web player answers.
            if (mIsFullscreen && mFullscreenHandler != null) {
                mFullscreenHandler.onFullscreenExitRequested();
            }
            mFullscreenHandler = null;
            setFullscreenState(false);

            // Remove the old player view from the view hierarchy to prevent
            // the old UI controls from receiving touch events (fixes GitHub issue #188 crash)
            if (mPlayerView != null) {
                detachPlayerView();
                mPlayerView = null;
            }

            getReactContext().removeLifecycleEventListener(this);

            abandonBridgeAudioFocus();

            audioManager = null;

            doUnbindService();
            
            isDestroying = false; // Reset flag for potential reuse
        }
    }

    private void detachPlayerView() {
        // In fullscreen and PiP the player view sits under the activity's content root, not under this view.
        ViewParent parent = mPlayerView.getParent();
        if (parent instanceof ViewGroup) {
            ((ViewGroup) parent).removeView(mPlayerView);
        }
    }

    public void setupPlayerView(Boolean backgroundAudioEnabled, Boolean playlistItemCallbackEnabled) {
        if (mPlayer != null) {

            mPlayer.addListeners(this,
                    // VideoPlayerEvents
                    EventType.READY,
                    EventType.PLAY,
                    EventType.PAUSE,
                    EventType.COMPLETE,
                    EventType.IDLE,
                    EventType.ERROR,
                    EventType.SETUP_ERROR,
                    EventType.BUFFER,
                    EventType.TIME,
                    EventType.AUDIO_TRACKS,
                    EventType.AUDIO_TRACK_CHANGED,
                    EventType.PLAYLIST,
                    EventType.PLAYLIST_ITEM,
                    EventType.PLAYLIST_ITEM_METADATA_CHANGED,
                    EventType.PLAYLIST_COMPLETE,
                    EventType.FIRST_FRAME,
                    EventType.CONTROLS,
                    EventType.FULLSCREEN_DID_DISMISS,
                    EventType.CONTROLBAR_VISIBILITY,
                    EventType.DISPLAY_CLICK,
                    EventType.FULLSCREEN,
                    EventType.SEEK,
                    EventType.SEEKED,
                    EventType.PLAYBACK_RATE_CHANGED,
                    EventType.CAPTIONS_LIST,
                    EventType.CAPTIONS_CHANGED,
                    EventType.META,
                    EventType.METADATA_CUE_PARSED,
                    EventType.IN_PLAYLIST_TIMED_METADATA,
                    EventType.EVENT_MESSAGE_METADATA,
                    EventType.EXTERNAL_METADATA,
                    // Ad events
                    EventType.BEFORE_PLAY,
                    EventType.BEFORE_COMPLETE,
                    EventType.AD_BREAK_START,
                    EventType.AD_BREAK_END,
                    EventType.AD_BREAK_IGNORED,
                    EventType.AD_CLICK,
                    EventType.AD_COMPANIONS,
                    EventType.AD_COMPLETE,
                    EventType.AD_ERROR,
                    EventType.AD_IMPRESSION,
                    EventType.AD_WARNING,
                    EventType.AD_LOADED,
                    EventType.AD_LOADED_XML,
                    EventType.AD_META,
                    EventType.AD_PAUSE,
                    EventType.AD_PLAY,
                    EventType.AD_REQUEST,
                    EventType.AD_SCHEDULE,
                    EventType.AD_SKIPPED,
                    EventType.AD_STARTED,
                    EventType.AD_TIME,
                    EventType.AD_VIEWABLE_IMPRESSION,
                    // Cast event
                    EventType.CAST,
                    // Pip events
                    EventType.PIP_CLOSE,
                    EventType.PIP_OPEN
            );

            mFullscreenHandler = playerInModal ? createModalFullscreenHandler() : new fullscreenHandler();
            mPlayer.setFullscreenHandler(mFullscreenHandler);
            mPlayer.allowBackgroundAudio(backgroundAudioEnabled);

            if (playlistItemCallbackEnabled) {
                mPlayer.setPlaylistItemCallbackListener(this);
            }
        }
    }

    public void resolveNextPlaylistItem(ReadableMap playlistItem) {
        if (itemUpdatePromise == null) {
            return;
        }

        if (playlistItem == null) {
            itemUpdatePromise.continuePlayback();
            itemUpdatePromise = null;
            return;
        }

        try {
            PlaylistItem updatedPlaylistItem = Util.getPlaylistItem(playlistItem);
            itemUpdatePromise.modify(updatedPlaylistItem);
        } catch (Exception exception) {
            itemUpdatePromise.continuePlayback();
        }

        itemUpdatePromise = null;
    }

    /**
     * Helper to build the a generic `ExtensibleFullscreenHandler` with small tweaks to play nice with Modals
     *
     * @return {@link ExtensibleFullscreenHandler}
     */
    private ExtensibleFullscreenHandler createModalFullscreenHandler() {
        DeviceOrientationDelegate delegate = getDeviceOrientationDelegate();
        FullscreenDialog dialog = new FullscreenDialog(
                mActivity,
                mActivity,
                android.R.style.Theme_Black_NoTitleBar_Fullscreen
        ) {
            @Override
            public boolean onKey(DialogInterface dialogInterface, int keyCode, KeyEvent event) {
                // Back stays with this dialog: forwarded to the activity it navigates the screen underneath.
                return keyCode != KeyEvent.KEYCODE_BACK && super.onKey(dialogInterface, keyCode, event);
            }

            @Override
            public void onBackPressed() {
                // The dialog is not cancelable, so the default implementation ignores Back.
                exitFullscreenOnBack();
            }
        };

        return new ExtensibleFullscreenHandler(
                new DialogLayoutDelegate(
                        mPlayerView,
                        dialog
                ),
                delegate,
                new SystemUiDelegate(
                        mActivity,
                        mActivity.getLifecycle(),
                        new Handler(),
                        dialog.getWindow().getDecorView()
                )
        ) {
            @Override
            public void onFullscreenRequested() {
                if (mFullscreenHandler != this) {
                    return;
                }
                // if landscape is priorty we have to turn off full-screen portrait before allowing
                // the default call for full-screen
                mPlayer.allowFullscreenPortrait(!landscapeOnFullScreen);
                endPlayerViewTransition();
                super.onFullscreenRequested();
                setFullscreenState(true);
                // safely set it back on UI thread after work can be finished
                final Handler handler = new Handler(Looper.getMainLooper());
                handler.postDelayed(() -> {
                    if (mPlayer != null) {
                        mPlayer.allowFullscreenPortrait(true);
                    }
                }, 100);
                WritableMap eventEnterFullscreen = Arguments.createMap();
                eventEnterFullscreen.putString("message", "onFullscreenRequested");
                emitViewEvent("topFullScreenRequested",
                        eventEnterFullscreen);
            }

            @Override
            public void onFullscreenExitRequested() {
                if (mFullscreenHandler != this) {
                    return;
                }
                super.onFullscreenExitRequested();
                // React Native does not lay out the player again when it comes back from the dialog
                mPlayerView.layout(0, 0, getWidth(), getHeight());
                setFullscreenState(false);

                WritableMap eventExitFullscreen = Arguments.createMap();
                eventExitFullscreen.putString("message", "onFullscreenExitRequested");
                emitViewEvent("topFullScreenExitRequested",
                        eventExitFullscreen);
            }
        };
    }

    /**
     * Add logic here for your custom orientation implementation
     *
     * @return Default {@link DeviceOrientationDelegate}
     */
    private DeviceOrientationDelegate getDeviceOrientationDelegate() {
        DeviceOrientationDelegate delegate = new DeviceOrientationDelegate(
                mActivity,
                mActivity.getLifecycle(),
                new Handler()
        ) {
            @Override
            public void setFullscreen(boolean fullscreen) {
                super.setFullscreen(fullscreen);
            }

            @Override
            public void onAllowRotationChanged(boolean allowRotation) {
                super.onAllowRotationChanged(allowRotation);
            }

            @Override
            protected void doRotation(boolean fullscreen, boolean allowFullscreenPortrait) {
                super.doRotation(fullscreen, allowFullscreenPortrait);
            }

            @Override
            protected void doRotationListener() {
                super.doRotationListener();
            }

            @Override
            public void onAllowFullscreenPortrait(boolean allowFullscreenPortrait) {
                super.onAllowFullscreenPortrait(allowFullscreenPortrait);
            }
        };
        delegate.onAllowRotationChanged(true);
        return delegate;
    }

    @Override
    public void onBeforeNextPlaylistItem(PlaylistItemDecision playlistItemDecision, PlaylistItem nextItem, int indexOfNextItem) {
        WritableMap event = Arguments.createMap();
        Gson gson = new Gson();
        event.putString("message", "onBeforeNextPlaylistItem");
        event.putInt("index", indexOfNextItem);
        event.putString("playlistItem", gson.toJson(nextItem));
        emitViewEvent("topBeforeNextPlaylistItem", event);

        itemUpdatePromise = playlistItemDecision;
    }

    private void setFullscreenState(boolean fullscreen) {
        mIsFullscreen = fullscreen;
        mFullscreenBackCallback.remove();
        if (fullscreen) {
            // Added on every entry so it sits above the callbacks React Native and the app added earlier.
            // Tied to the activity's lifecycle because React Native re-adds its own callback on every start.
            mActivity.getOnBackPressedDispatcher().addCallback(mActivity, mFullscreenBackCallback);
        }
    }

    /** While its screen animates away the player view keeps its parent even after removeView(), so it can't be moved. */
    private void endPlayerViewTransition() {
        ViewParent parent = mPlayerView.getParent();
        if (parent instanceof ViewGroup) {
            ((ViewGroup) parent).endViewTransition(mPlayerView);
        }
    }

    private void exitFullscreenOnBack() {
        if (mPlayer != null) {
            mPlayer.setFullscreen(false, true);
        }
    }

    private void restoreWindowAfterFullscreen() {
        mActivity.getWindow().getDecorView().setSystemUiVisibility(
                View.SYSTEM_UI_FLAG_VISIBLE // clear the hide system flags
        );

        // Enter portrait mode
        if (portraitOnExitFullScreen) {
            mActivity.setRequestedOrientation(ActivityInfo.SCREEN_ORIENTATION_PORTRAIT);
        }
    }

    private class fullscreenHandler implements FullscreenHandler {
        ViewGroup mPlayerViewContainer = (ViewGroup) mPlayerView.getParent();
        private View mDecorView;

        @Override
        public void onFullscreenRequested() {
            if (mFullscreenHandler != this) {
                return;
            }
            mDecorView = mActivity.getWindow().getDecorView();

            // Hide system ui
            mDecorView.setSystemUiVisibility(
                    View.SYSTEM_UI_FLAG_HIDE_NAVIGATION // hides bottom bar
                            | View.SYSTEM_UI_FLAG_FULLSCREEN // hides top bar
                            | View.SYSTEM_UI_FLAG_IMMERSIVE_STICKY // prevents navigation bar from overriding
                    // exit-full-screen button. Swipe from side to access nav bar.
            );

            // Enter landscape mode for fullscreen videos
            if (landscapeOnFullScreen) {
                mActivity.setRequestedOrientation(ActivityInfo.SCREEN_ORIENTATION_LANDSCAPE);
            }

            // Remove the JWPlayerView from the list item. It has no parent if a previous exit has not finished yet.
            if (mPlayerView.getParent() != null) {
                mPlayerViewContainer = (ViewGroup) mPlayerView.getParent();
                endPlayerViewTransition();
                mPlayerViewContainer.removeView(mPlayerView);
            }

            // Initialize a new rendering surface.
            // mPlayerView.initializeSurface();

            setFullscreenState(true);

            // Add the JWPlayerView to the RootView as soon as the UI thread is ready.
            final RNJWPlayer playerView = mPlayerView;
            mRootView.post(new Runnable() {
                @Override
                public void run() {
                    // The player may have been destroyed before this ran.
                    if (playerView != mPlayerView) {
                        return;
                    }
                    detachPlayerView();
                    mRootView.addView(mPlayerView, new ViewGroup.LayoutParams(
                            ViewGroup.LayoutParams.MATCH_PARENT,
                            ViewGroup.LayoutParams.MATCH_PARENT));
                }
            });

            WritableMap eventEnterFullscreen = Arguments.createMap();
            eventEnterFullscreen.putString("message", "onFullscreenRequested");
            emitViewEvent("topFullScreenRequested",
                    eventEnterFullscreen);
        }

        @Override
        public void onFullscreenExitRequested() {
            if (mFullscreenHandler != this) {
                return;
            }
            setFullscreenState(false);
            restoreWindowAfterFullscreen();

            // Remove the player view from the root ViewGroup.
            mRootView.removeView(mPlayerView);

            // As soon as the UI thread has finished processing the current message queue it
            // should add the JWPlayerView back to the list item.
            final RNJWPlayer playerView = mPlayerView;
            mPlayerViewContainer.post(new Runnable() {
                @Override
                public void run() {
                    // The player may have been destroyed before this ran.
                    if (mPlayerView == null || playerView != mPlayerView) {
                        return;
                    }
                    // View may not have been removed properly (especially if returning from PiP)
                    detachPlayerView();

                    mPlayerViewContainer.addView(mPlayerView, new ViewGroup.LayoutParams(
                            ViewGroup.LayoutParams.MATCH_PARENT,
                            ViewGroup.LayoutParams.MATCH_PARENT));
                    // returning from full-screen portrait requires a different measure
                    if (mActivity.getResources().getConfiguration().orientation == ActivityInfo.SCREEN_ORIENTATION_PORTRAIT
                    ) {
                        mPlayerView.layout(mPlayerView.getLeft(), mPlayerViewContainer.getTop(),
                                mPlayerViewContainer.getMeasuredWidth(), mPlayerViewContainer.getBottom());
                    } else {
                        mPlayerView.layout(mPlayerViewContainer.getLeft(), mPlayerViewContainer.getTop(),
                                mPlayerViewContainer.getRight(), mPlayerViewContainer.getBottom());
                    }
                }
            });

            WritableMap eventExitFullscreen = Arguments.createMap();
            eventExitFullscreen.putString("message", "onFullscreenExitRequested");
            emitViewEvent("topFullScreenExitRequested",
                    eventExitFullscreen);
        }

        @Override
        public void onAllowRotationChanged(boolean b) {
            Log.e(TAG, "onAllowRotationChanged: " + b);
        }

        @Override
        public void onAllowFullscreenPortraitChanged(boolean allowFullscreenPortrait) {
            Log.e(TAG, "onAllowFullscreenPortraitChanged: " + allowFullscreenPortrait);
        }

        @Override
        public void updateLayoutParams(ViewGroup.LayoutParams layoutParams) {
            // View.setSystemUiVisibility(int).
            // Log.e(TAG, "updateLayoutParams: "+layoutParams );
        }

        @Override
        public void setUseFullscreenLayoutFlags(boolean b) {
            // View.setSystemUiVisibility(int).
            // Log.e(TAG, "setUseFullscreenLayoutFlags: "+b );
        }
    }

    private final Map<View, Integer> rootViewChildrenOriginalVisibility = new HashMap<>();

    private void showViewsHiddenForPip() {
        for (Map.Entry<View, Integer> entry : rootViewChildrenOriginalVisibility.entrySet()) {
            entry.getKey().setVisibility(entry.getValue());
        }
        rootViewChildrenOriginalVisibility.clear();
    }

    private class PipHandlerReceiver extends BroadcastReceiver {

        @Override
        public void onReceive(Context context, Intent intent) {
            if (intent == null) {
                return;
            }
            if (Objects.equals(intent.getAction(), "onPictureInPictureModeChanged")) {
                if (intent.hasExtra("newConfig") && intent.hasExtra("isInPictureInPictureMode")) {
                    // Tell the JWP SDK we are toggling so it can handle toolbar / internal setup
                    mPlayer.onPictureInPictureModeChanged(intent.getBooleanExtra("isInPictureInPictureMode", false), intent.getParcelableExtra("newConfig"));

                    View decorView = mActivity.getWindow().getDecorView();
                    ViewGroup rootView = decorView.findViewById(android.R.id.content);

                    ViewGroup.LayoutParams layoutParams = new ViewGroup.LayoutParams(
                            ViewGroup.LayoutParams.MATCH_PARENT,
                            ViewGroup.LayoutParams.MATCH_PARENT);

                    if (intent.getBooleanExtra("isInPictureInPictureMode", false)) {
                        // Going into Picture in Picture
                        // Remove the player view temporarily
                        detachPlayerView();

                        // Hide all views but player view and keep a handle on them for later
                        for (int i = 0; i < rootView.getChildCount(); i++) {
                            // Views already gone may have been hidden by another player, which shows them again itself
                            if (rootView.getChildAt(i) != mPlayerView && rootView.getChildAt(i).getVisibility() != View.GONE) {
                                rootViewChildrenOriginalVisibility.put(rootView.getChildAt(i), rootView.getChildAt(i).getVisibility());
                                rootView.getChildAt(i).setVisibility(View.GONE);
                            }
                        }
                        // Add player view back (This is safe since the JWP SDK has already calculated the PiP size/aspect off the View)
                        rootView.addView(mPlayerView, layoutParams);
                    } else {
                        // Exiting Picture in Picture

                        // Toggle controls to ensure we don't lose them -- weird UX bug fix where controls got lost
                        mPlayer.setForceControlsVisibility(true);
                        mPlayer.setForceControlsVisibility(false);

                        // If player was in fullscreen when going into PiP, we need to force it back out
                        if (mPlayer.getFullscreen()) {
                            mPlayer.setFullscreen(false, true);
                        }

                        // Strip player view, which is not under the root if the player was recreated during PiP
                        detachPlayerView();

                        // Add visibility back to  any other controls
                        showViewsHiddenForPip();
                        // Add player view back in main spot
                        addView(mPlayerView, 0, layoutParams);
                        mPlayerView.layout(0, 0, getWidth(), getHeight());
                    }
                }
            }
        }
    }

    @SuppressLint("UnspecifiedRegisterReceiverFlag")
    private void registerReceiver() {
        mReceiver = new PipHandlerReceiver();
        IntentFilter intentFilter = new IntentFilter("onPictureInPictureModeChanged");
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                // Must be Exported to get intents
                mActivity.registerReceiver(mReceiver, intentFilter, Context.RECEIVER_EXPORTED);
            } else {
                mActivity.registerReceiver(mReceiver, intentFilter); // Safe API level < 34
            }
        } else {
            mActivity.registerReceiver(mReceiver, intentFilter); // Safe API level < 34
        }
    }

    private void unRegisterReceiver() {
        if (mReceiver != null) {
            mActivity.unregisterReceiver(mReceiver);
            mReceiver = null;
        }

    }

    /**
     * Creates a UiConfig that ensures PLAYER_CONTROLS_CONTAINER is always shown.
     * If controls are not shown, the PLAYER_CONTROLS_CONTAINER UI Group is not displayed.
     * This logic ensures that the PLAYER_CONTROLS_CONTAINER UI Group is displayed regardless if controls are shown or not.
     * There is no way to recover controls if you do not show this UiGroup.
     * But you are able to hide the controls still if it is shown.
     */
    private UiConfig createUiConfigWithControlsContainer(JWPlayer player, UiConfig originalUiConfig) {
        if (!player.getControls()) {
            return new UiConfig.Builder(originalUiConfig).show(UiGroup.PLAYER_CONTROLS_CONTAINER).build();
        } else {
            return originalUiConfig;
        }
    }

    /**
     * Main entry point for setting/updating player configuration.
     * Uses a smart approach: only recreate the player view when absolutely necessary,
     * otherwise reconfigure the existing player instance.
     * 
     * This follows JWPlayer SDK's intended usage pattern and significantly reduces overhead.
     */
    public void setConfig(ReadableMap prop) {
        if (mConfig == null || !mConfig.equals(prop)) {
            // Set license key if provided
            if (prop.hasKey("license")) {
                new LicenseUtil().setLicenseKey(getReactContext(), prop.getString("license"));
            } else {
                Log.e(TAG, "JW SDK license not set");
            }

            // First time setup - need to create player view
            if (mPlayer == null) {
                this.createPlayerView(prop);
                mConfig = prop;
                return;
            }
            
            // Check if we need full player recreation (rare cases only)
            if (requiresPlayerRecreation(prop)) {
                Log.d(TAG, "Player recreation required - destroying and recreating player view");
                this.destroyPlayer();
                this.createPlayerView(prop);
            } else {
                // Normal case: reconfigure existing player without recreation
                Log.d(TAG, "Reconfiguring existing player without recreation");
                this.reconfigurePlayer(prop);
            }
        }

        mConfig = prop;
    }

    /**
     * Determines if a config change requires full player view recreation.
     * Only return true for changes that genuinely cannot be handled by reconfiguration.
     * 
     * Currently, the JWPlayer SDK can handle almost all config changes via setup(),
     * so we only recreate for critical changes like license updates.
     */
    private boolean requiresPlayerRecreation(ReadableMap prop) {
        if (mConfig == null || mPlayer == null) {
            return true;
        }
        
        // License change requires recreation
        if (prop.hasKey("license") && mConfig.hasKey("license")) {
            String newLicense = prop.getString("license");
            String oldLicense = mConfig.getString("license");
            if (newLicense != null && !newLicense.equals(oldLicense)) {
                return true;
            }
        }
        
        // Add other cases here if needed in the future
        // For example: switching between playerView and playerViewController modes
        
        return false;
    }

    /**
     * Reconfigures the existing player instance with new settings.
     * This is the preferred path for config updates as it preserves the player instance
     * and video surface, following JWPlayer SDK's design intent.
     * 
     * Based on the pattern used in loadPlaylist() and loadPlaylistWithUrl().
     */
    private void reconfigurePlayer(ReadableMap prop) {
        if (mPlayer == null) {
            Log.e(TAG, "Cannot reconfigure - player is null");
            return;
        }

        if (prop.hasKey("notificationButtons")) {
            setNotificationButtons(prop.getArray("notificationButtons"));
        }
        applyAudioFocusHandling(prop);

        PlayerConfig oldConfig = mPlayer.getConfig();
        boolean wasFullscreen = mPlayer.getFullscreen();
        boolean currentControlsState = mPlayer.getControls();
        
        // Stop playback before reconfiguration to avoid issues (Issue #188 fix)
        mPlayer.stop();
        
        // Build new configuration
        PlayerConfig newConfig = buildPlayerConfig(prop, oldConfig);
        
        // ALWAYS ensure PLAYER_CONTROLS_CONTAINER is shown in UiConfig after setup.
        // This prevents issues where controls are off and JWPlayer SDK hides UI groups,
        // leaving them in a state where setControls(true) won't work.
        // We'll manage controls state via setControls() API after setup for clean state management.
        UiConfig fixedUiConfig = new UiConfig.Builder(newConfig.getUiConfig())
            .show(UiGroup.PLAYER_CONTROLS_CONTAINER)
            .build();
        newConfig = new PlayerConfig.Builder(newConfig)
            .uiConfig(fixedUiConfig)
            .build();
        
        // Apply new configuration to existing player
        mPlayer.setup(newConfig);
        
        // Now manage controls state via API (after setup, when UI groups are in clean state)
        if (prop.hasKey("controls")) {
            // Developer explicitly set controls in props - use that value
            mPlayer.setControls(prop.getBoolean("controls"));
        } else if (!currentControlsState) {
            // Controls were off before reconfigure and no explicit prop provided
            // Restore the off state (after ensuring UI groups are visible)
            mPlayer.setControls(false);
        }
        // Note: If controls were on and no prop provided, they'll stay on (default from configureUI)
        
        // Restore fullscreen state if needed
        // The fullscreen view is still active but internals need to be notified
        if (wasFullscreen) {
            mPlayer.setFullscreen(true, true);
        }
    }

    /**
     * Checks for IMA configuration when IMA is disabled and logs a warning.
     * 
     * @param obj The JSONObject to check (for JSON parser path)
     * @param prop The ReadableMap to check (for legacy builder path)
     */
    private void checkAndWarnImaConfig(JSONObject obj, ReadableMap prop) {
        if (BuildConfig.USE_IMA) {
            return; // IMA is enabled, no warning needed
        }
        
        String clientValue = getClientValue(obj, prop);
        
        if (clientValue != null && isImaClient(clientValue)) {
            String warningMessage = "⚠️ Google IMA advertising is not enabled. " +
                "To use IMA ads, add 'RNJWPlayerUseGoogleIMA = true' to your app/build.gradle ext {} block. " +
                "Current client: " + clientValue + ". Player will load without ads.";
            Log.w(TAG, warningMessage);
        }
    }
    
    /**
     * Extracts the client value from either JSONObject or ReadableMap
     */
    private String getClientValue(JSONObject obj, ReadableMap prop) {
        // Check JSON object (for JSON parser path)
        if (obj != null && obj.has("advertising")) {
            try {
                JSONObject advertising = obj.getJSONObject("advertising");
                if (advertising.has("client")) {
                    return advertising.getString("client");
                } else if (advertising.has("adClient")) {
                    return advertising.getString("adClient");
                }
            } catch (Exception e) {
                // Silently continue if we can't parse
            }
        }
        
        // Check ReadableMap (for legacy builder path)
        if (prop != null && prop.hasKey("advertising")) {
            ReadableMap advertising = prop.getMap("advertising");
            if (advertising != null) {
                if (advertising.hasKey("client")) {
                    return advertising.getString("client");
                } else if (advertising.hasKey("adClient")) {
                    return advertising.getString("adClient");
                }
            }
        }
        
        return null;
    }
    
    /**
     * Checks if a client value indicates IMA usage
     */
    private boolean isImaClient(String clientValue) {
        if (clientValue == null) {
            return false;
        }
        return "ima".equalsIgnoreCase(clientValue) || 
               "ima_dai".equalsIgnoreCase(clientValue) ||
               "GoogleIMA".equalsIgnoreCase(clientValue) || 
               "GoogleIMADAI".equalsIgnoreCase(clientValue) ||
               "IMA_DAI".equalsIgnoreCase(clientValue) || 
               "googima".equalsIgnoreCase(clientValue);
    }
    
    /**
     * Checks if advertising config contains IMA when IMA is disabled.
     * Used to determine if we should skip configureAdvertising() in legacy builder.
     */
    private boolean shouldSkipAdvertising(ReadableMap prop) {
        if (BuildConfig.USE_IMA || !prop.hasKey("advertising")) {
            return false;
        }
        
        ReadableMap advertising = prop.getMap("advertising");
        if (advertising == null) {
            return false;
        }
        
        String clientValue = null;
        if (advertising.hasKey("client")) {
            clientValue = advertising.getString("client");
        } else if (advertising.hasKey("adClient")) {
            clientValue = advertising.getString("adClient");
        }
        
        return isImaClient(clientValue);
    }

    /**
     * Builds a PlayerConfig from React Native props, preserving relevant old config values.
     * This ensures smooth transitions when reconfiguring the player.
     */
    private PlayerConfig buildPlayerConfig(ReadableMap prop, PlayerConfig oldConfig) {
        PlayerConfig.Builder configBuilder = new PlayerConfig.Builder();
        
        // Try to parse as JW config first
        JSONObject obj;
        PlayerConfig jwConfig = null;
        Boolean forceLegacy = prop.hasKey("forceLegacyConfig") ? prop.getBoolean("forceLegacyConfig") : false;
        Boolean isJwConfig = false;

        if (!forceLegacy) {
            try {
                obj = MapUtil.toJSONObject(prop);
                
                // Check for IMA config and log warning if IMA is disabled
                // Don't modify JSON - let parser handle it internally
                checkAndWarnImaConfig(obj, null);
                
                jwConfig = JsonHelper.parseConfigJson(obj);
                // JsonHelper swallows the JSONException and returns null for a config the SDK
                // parser rejects; a null here would NPE on getUiConfig() below, so treat it like
                // a parse failure and fall back to the legacy builder.
                if (jwConfig != null) {
                    isJwConfig = true;
                    return jwConfig;  // Return directly if valid JW config
                }
                Log.d(TAG, "JW config parser rejected the config, using legacy builder");
            } catch (Exception ex) {
                Log.d(TAG, "Not a JW config format, using legacy builder: " + ex.getMessage());
                isJwConfig = false;
            }
        }

        // Legacy config building
        configurePlaylist(configBuilder, prop);
        configureBasicSettings(configBuilder, prop);
        configureStyling(configBuilder, prop);
        
        // Check and warn about IMA config, then conditionally configure advertising
        checkAndWarnImaConfig(null, prop);
        if (!shouldSkipAdvertising(prop)) {
            configureAdvertising(configBuilder, prop);
        }
        
        configureUI(configBuilder, prop);
        
        return configBuilder.build();
    }

    /**
     * Utility method to check if only a specific key differs between configs.
     * This is kept for potential future optimizations or debugging, but is no longer
     * used in the main setConfig flow since we now reconfigure the player for all changes.
     * 
     * @deprecated Consider using reconfigurePlayer() for all config changes instead
     */
    @Deprecated
    public boolean isOnlyDiff(ReadableMap prop, String keyName) {
        if (mConfig == null || prop == null) {
            return false;
        }
        
        // Convert ReadableMap to HashMap
        Map<String, Object> mConfigMap = mConfig.toHashMap();
        Map<String, Object> propMap = prop.toHashMap();

        Map<String, Object> differences = new HashMap<>();

        // Find keys in mConfig that aren't in prop or have different values
        for (Map.Entry<String, Object> entry : mConfigMap.entrySet()) {
            String key = entry.getKey();
            Object value = entry.getValue();

            if (!propMap.containsKey(key) || !propMap.get(key).equals(value)) {
                differences.put(key, value);
            }
        }

        // Find keys in prop that aren't in mConfig
        for (String key : propMap.keySet()) {
            if (!mConfigMap.containsKey(key)) {
                differences.put(key, propMap.get(key));
            }
        }

        return differences.size() == 1 && differences.containsKey(keyName);
    }

    private boolean playlistNotTheSame(ReadableMap prop) {
        return prop.hasKey("playlist") && mPlaylistProp != prop.getArray("playlist") && !Arrays
                .deepEquals(new ReadableArray[]{mPlaylistProp}, new ReadableArray[]{prop.getArray("playlist")});
    }

    private void configurePlaylist(PlayerConfig.Builder configBuilder, ReadableMap prop) {
        if (playlistNotTheSame(prop)) {
            List<PlaylistItem> playlist = new ArrayList<>();
            mPlaylistProp = prop.getArray("playlist");
            if (mPlaylistProp != null && mPlaylistProp.size() > 0) {
                int j = 0;
                while (mPlaylistProp.size() > j) {
                    ReadableMap playlistItem = mPlaylistProp.getMap(j);
                    PlaylistItem newPlayListItem = Util.getPlaylistItem((playlistItem));
                    playlist.add(newPlayListItem);
                    j++;
                }
            }
            configBuilder.playlist(playlist);
        }
    }

    private void configureBasicSettings(PlayerConfig.Builder configBuilder, ReadableMap prop) {
        if (prop.hasKey("autostart")) {
            boolean autostart = prop.getBoolean("autostart");
            configBuilder.autostart(autostart);
        }

        if (prop.hasKey("nextUpStyle")) {
            ReadableMap nextUpStyle = prop.getMap("nextUpStyle");
            if (nextUpStyle != null && nextUpStyle.hasKey("offsetSeconds")
                    && nextUpStyle.hasKey("offsetPercentage")) {
                int offsetSeconds = prop.getInt("offsetSeconds");
                int offsetPercentage = prop.getInt("offsetPercentage");
                configBuilder.nextUpOffset(offsetSeconds).nextUpOffsetPercentage(offsetPercentage);
            }
        }

        if (prop.hasKey("repeat")) {
            boolean repeat = prop.getBoolean("repeat");
            configBuilder.repeat(repeat);
        }

        if (prop.hasKey("stretching")) {
            String stretching = prop.getString("stretching");
            configBuilder.stretching(stretching);
        }
    }

    private void configureStyling(PlayerConfig.Builder configBuilder, ReadableMap prop) {
        if (prop.hasKey("styling")) {
            ReadableMap styling = prop.getMap("styling");
            if (styling != null) {
                if (styling.hasKey("displayDescription")) {
                    boolean displayDescription = styling.getBoolean("displayDescription");
                    configBuilder.displayDescription(displayDescription);
                }

                if (styling.hasKey("displayTitle")) {
                    boolean displayTitle = styling.getBoolean("displayTitle");
                    configBuilder.displayTitle(displayTitle);
                }

                if (styling.hasKey("colors")) {
                    mColors = styling.getMap("colors");
                }
            }
        }
    }

    private void configureAdvertising(PlayerConfig.Builder configBuilder, ReadableMap prop) {
        if (prop.hasKey("advertising")) {
            ReadableMap ads = prop.getMap("advertising");
            AdvertisingConfig advertisingConfig = RNJWPlayerAds.getAdvertisingConfig(ads);
            if (advertisingConfig != null) {
                configBuilder.advertisingConfig(advertisingConfig);
            }
        }
    }

    private void configureUI(PlayerConfig.Builder configBuilder, ReadableMap prop) {
        // Handle controls property - default to true if not specified
        boolean controls = true; // Default to showing controls
        if (prop.hasKey("controls")) {
            controls = prop.getBoolean("controls");
        }
        
        if (!controls) {
            UiConfig uiConfig = new UiConfig.Builder().hideAllControls().build();
            configBuilder.uiConfig(uiConfig);
        } else {
            // Explicitly show controls and ensure controls container is visible
            // This ensures controls work even if setControls() is called later
            UiConfig uiConfig = new UiConfig.Builder()
                .displayAllControls()
                .show(UiGroup.PLAYER_CONTROLS_CONTAINER)
                .build();
            configBuilder.uiConfig(uiConfig);
        }

        if (prop.hasKey("hideUIGroups")) {
            ReadableArray uiGroupsArray = prop.getArray("hideUIGroups");
            UiConfig.Builder hideConfigBuilder = new UiConfig.Builder().displayAllControls();
            for (int i = 0; i < uiGroupsArray.size(); i++) {
                if (uiGroupsArray.getType(i) == ReadableType.String) {
                    UiGroup uiGroup = GROUP_TYPES.get(uiGroupsArray.getString(i));
                    if (uiGroup != null) {
                        hideConfigBuilder.hide(uiGroup);
                    }
                }
            }
            UiConfig hideJwControlbarUiConfig = hideConfigBuilder.build();
            configBuilder.uiConfig(hideJwControlbarUiConfig);
        }
    }

    /**
     * Creates a new player view and initializes it with the provided configuration.
     * This should only be called for initial setup or when full recreation is required.
     * 
     * Note: This method calls destroyPlayer() first to ensure clean state.
     */
    private void createPlayerView(ReadableMap prop) {
        PlayerConfig.Builder configBuilder = new PlayerConfig.Builder();

        JSONObject obj;
        PlayerConfig jwConfig = null;
        Boolean forceLegacy = prop.hasKey("forceLegacyConfig") ? prop.getBoolean("forceLegacyConfig") : false;
        Boolean playlistItemCallbackEnabled = prop.hasKey("playlistItemCallbackEnabled") ? prop.getBoolean("playlistItemCallbackEnabled") : false;
        Boolean isJwConfig = false;

        if (!forceLegacy) {
            try {
                obj = MapUtil.toJSONObject(prop);
                
                // Check for IMA config and log warning if IMA is disabled
                // Don't modify JSON - let parser handle it internally
                checkAndWarnImaConfig(obj, null);
                
                jwConfig = JsonHelper.parseConfigJson(obj);
                // JsonHelper swallows the JSONException and returns null; never hand null to setup().
                isJwConfig = jwConfig != null;
                if (!isJwConfig) {
                    Log.e(TAG, "JW config parser rejected the config, falling back to legacy");
                }
            } catch (Exception ex) {
                Log.e(TAG, "Not a valid JW config format, falling back to legacy: " + ex.toString());
                isJwConfig = false;
            }
        }

        if (!isJwConfig) {
            configurePlaylist(configBuilder, prop);
            configureBasicSettings(configBuilder, prop);
            configureStyling(configBuilder, prop);
            
            // Check and warn about IMA config, then conditionally configure advertising
            checkAndWarnImaConfig(null, prop);
            if (!shouldSkipAdvertising(prop)) {
                configureAdvertising(configBuilder, prop);
            }
            
            configureUI(configBuilder, prop);
        }

        Context simpleContext = getNonBuggyContext(getReactContext(), getAppContext());

        // Ensure clean state before creating new player view
        this.destroyPlayer();

        // Create new player view
        mPlayerView = new RNJWPlayer(simpleContext);
        mPlayerView.setFocusable(true);
        mPlayerView.setFocusableInTouchMode(true);

        // Set layout parameters
        setLayoutParams(new ViewGroup.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT, 
                ViewGroup.LayoutParams.MATCH_PARENT));
        mPlayerView.setLayoutParams(new LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT,
                LinearLayout.LayoutParams.MATCH_PARENT));
        
        // Add to view hierarchy - React Native will handle layout
        addView(mPlayerView);

        // Get player instance
        mPlayer = mPlayerView.getPlayer(this);

        // Apply view-specific props
        if (prop.hasKey("controls")) {
            mPlayerView.getPlayer().setControls(prop.getBoolean("controls"));
        }

        if (prop.hasKey("fullScreenOnLandscape")) {
            fullScreenOnLandscape = prop.getBoolean("fullScreenOnLandscape");
            mPlayerView.fullScreenOnLandscape = fullScreenOnLandscape;
        }

        if (prop.hasKey("landscapeOnFullScreen")) {
            landscapeOnFullScreen = prop.getBoolean("landscapeOnFullScreen");
        }

        if (prop.hasKey("portraitOnExitFullScreen")) {
            portraitOnExitFullScreen = prop.getBoolean("portraitOnExitFullScreen");
        }

        if (prop.hasKey("playerInModal")) {
            playerInModal = prop.getBoolean("playerInModal");
        }

        if (prop.hasKey("exitFullScreenOnPortrait")) {
            exitFullScreenOnPortrait = prop.getBoolean("exitFullScreenOnPortrait");
            mPlayerView.exitFullScreenOnPortrait = exitFullScreenOnPortrait;
        }

        // Setup player with config
        if (isJwConfig) {
            mPlayer.setup(jwConfig);
        } else {
            PlayerConfig playerConfig = configBuilder.build();
            mPlayer.setup(playerConfig);
        }

        // Configure PiP if enabled
        if (mActivity != null && prop.hasKey("pipEnabled")) {
            boolean pipEnabled = prop.getBoolean("pipEnabled");
            if (pipEnabled) {
                registerReceiver();
                mPlayer.registerActivityForPip(mActivity, mActivity.getSupportActionBar());
            } else {
                mPlayer.deregisterActivityForPip();
                unRegisterReceiver();
            }
        }

        // Legacy styling support
        // NOTE: This isn't the ideal way to do this on Android. All drawables/colors/themes should
        // be targeted using styling. See https://docs.jwplayer.com/players/docs/android-styling-guide
        applyLegacyStyling();

        // Setup audio
        audioManager = (AudioManager) simpleContext.getSystemService(Context.AUDIO_SERVICE);

        if (prop.hasKey("backgroundAudioEnabled")) {
            backgroundAudioEnabled = prop.getBoolean("backgroundAudioEnabled");
        }
        if (prop.hasKey("notificationButtons")) {
            mNotificationButtons = RNServiceMediaApi.parse(prop.getArray("notificationButtons"));
        }

        setupPlayerView(backgroundAudioEnabled, playlistItemCallbackEnabled);
        applyAudioFocusHandling(prop);

        if (backgroundAudioEnabled) {
            mMediaServiceController = newMediaServiceController();
        }
    }

    /**
     * Applies legacy color/styling customizations.
     * Extracted to separate method for clarity.
     */
    private void applyLegacyStyling() {
        if (mColors == null) {
            return;
        }

        if (mColors.hasKey("backgroundColor")) {
            mPlayerView.setBackgroundColor(Color.parseColor("#" + mColors.getString("backgroundColor")));
        }

        if (mColors.hasKey("timeslider")) {
            CueMarkerSeekbar seekBar = findViewById(com.longtailvideo.jwplayer.R.id.controlbar_seekbar);
            ReadableMap timeslider = mColors.getMap("timeslider");
            if (timeslider != null && seekBar != null) {
                LayerDrawable progressDrawable = (LayerDrawable) seekBar.getProgressDrawable();

                if (timeslider.hasKey("progress")) {
                    Drawable processDrawable = progressDrawable.findDrawableByLayerId(android.R.id.progress);
                    processDrawable.setColorFilter(
                            Color.parseColor("#" + timeslider.getString("progress")),
                            PorterDuff.Mode.SRC_IN);
                }

                if (timeslider.hasKey("buffer")) {
                    Drawable secondaryProgressDrawable = progressDrawable
                            .findDrawableByLayerId(android.R.id.secondaryProgress);
                    secondaryProgressDrawable.setColorFilter(
                            Color.parseColor("#" + timeslider.getString("buffer")),
                            PorterDuff.Mode.SRC_IN);
                }

                if (timeslider.hasKey("rail")) {
                    Drawable backgroundDrawable = progressDrawable.findDrawableByLayerId(android.R.id.background);
                    backgroundDrawable.setColorFilter(
                            Color.parseColor("#" + timeslider.getString("rail")),
                            PorterDuff.Mode.SRC_IN);
                }

                if (timeslider.hasKey("thumb")) {
                    seekBar.getThumb().setColorFilter(
                            Color.parseColor("#" + timeslider.getString("thumb")),
                            PorterDuff.Mode.SRC_IN);
                }
            }
        }
    }

    // Audio Focus

    /** Releases focus held by the bridge's own handling (not the SDK's). */
    private void abandonBridgeAudioFocus() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            if (audioManager != null && focusRequest != null) {
                audioManager.abandonAudioFocusRequest(focusRequest);
            }
        } else {
            if (audioManager != null) {
                audioManager.abandonAudioFocus(this);
            }
        }
        hasAudioFocus = false;
        wasInterrupted = false;
    }

    /**
     * Applies the audioFocusHandling config: "sdk" hands audio focus to the JW SDK (and reports
     * its changes on onAudioFocusChange); anything else keeps the bridge's own handling.
     */
    private void applyAudioFocusHandling(@Nullable ReadableMap prop) {
        // Omitting audioFocusHandling (or any value but "sdk") means the bridge's own handling.
        sdkAudioFocusHandling = prop != null && prop.hasKey("audioFocusHandling")
                && "sdk".equals(prop.getString("audioFocusHandling"));
        if (mPlayer == null) {
            return;
        }
        ExoPlayerSettings settings = mPlayer.getExoPlayerSettings();
        if (sdkAudioFocusHandling) {
            if (hasAudioFocus) {
                abandonBridgeAudioFocus();
            }
            settings.setAudioFocusListener(this::emitAudioFocusChange);
            settings.setAudioFocusHandlingEnabled(true);
        } else {
            settings.setAudioFocusHandlingEnabled(false);
            settings.setAudioFocusListener(null);
        }
    }

    private void emitAudioFocusChange(AudioFocusChange change) {
        String value;
        switch (change) {
            case GAINED: value = "gained"; break;
            case LOST: value = "lost"; break;
            case LOST_TRANSIENT: value = "lostTransient"; break;
            case DUCK: value = "duck"; break;
            default: value = "unknown"; break;
        }
        WritableMap event = Arguments.createMap();
        event.putString("change", value);
        emitImmediateEvent("onAudioFocusChange", event);
    }

    public void requestAudioFocus() {
        if (sdkAudioFocusHandling) {
            // The JW SDK manages audio focus; requesting it here as well would make both react
            // to every focus change.
            return;
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            if (hasAudioFocus) {
                return;
            }

            if (audioManager != null) {
                AudioAttributes playbackAttributes = new AudioAttributes.Builder()
                        .setUsage(AudioAttributes.USAGE_MEDIA)
                        .setContentType(AudioAttributes.CONTENT_TYPE_MUSIC) // CONTENT_TYPE_SPEECH
                        .build();
                focusRequest = new AudioFocusRequest.Builder(AudioManager.AUDIOFOCUS_GAIN)
                        .setAudioAttributes(playbackAttributes)
                        .setAcceptsDelayedFocusGain(true)
                        // .setWillPauseWhenDucked(true)
                        .setOnAudioFocusChangeListener(this)
                        .build();

                int res = audioManager.requestAudioFocus(focusRequest);
                synchronized (focusLock) {
                    if (res == AudioManager.AUDIOFOCUS_REQUEST_FAILED) {
                        playbackNowAuthorized = false;
                    } else if (res == AudioManager.AUDIOFOCUS_REQUEST_GRANTED) {
                        playbackNowAuthorized = true;
                        hasAudioFocus = true;
                    } else if (res == AudioManager.AUDIOFOCUS_REQUEST_DELAYED) {
                        playbackDelayed = true;
                        playbackNowAuthorized = false;
                    }
                }
                Log.e(TAG, "audioRequest: " + res);
            }
        } else {
            int result = 0;
            if (audioManager != null) {
                if (hasAudioFocus) {
                    return;
                }

                result = audioManager.requestAudioFocus(this,
                        // Use the music stream.
                        AudioManager.STREAM_MUSIC,
                        // Request permanent focus.
                        AudioManager.AUDIOFOCUS_GAIN);
            }
            if (result == AudioManager.AUDIOFOCUS_REQUEST_GRANTED) {
                hasAudioFocus = true;
            }
            Log.e(TAG, "audioRequest: " + result);
        }
    }


    public void lowerApiOnAudioFocus(int focusChange) {
        if (mPlayer != null) {
            int initVolume = mPlayer.getVolume();

            switch (focusChange) {
                case AudioManager.AUDIOFOCUS_GAIN:
                    if (!userPaused) {
                        setVolume(initVolume);

                        boolean autostart = mPlayer.getConfig().getAutostart();
                        if (autostart) {
                            mPlayer.play();
                        }
                    }
                    break;
                case AudioManager.AUDIOFOCUS_LOSS:
                    mPlayer.pause();
                    wasInterrupted = true;
                    hasAudioFocus = false;
                    break;
                case AudioManager.AUDIOFOCUS_LOSS_TRANSIENT:
                    mPlayer.pause();
                    wasInterrupted = true;
                    break;
                case AudioManager.AUDIOFOCUS_LOSS_TRANSIENT_CAN_DUCK:
                    setVolume(initVolume / 2);
                    break;
            }
        }
    }

    public void onAudioFocusChange(int focusChange) {
        if (mPlayer != null) {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                int initVolume = mPlayer.getVolume();

                switch (focusChange) {
                    case AudioManager.AUDIOFOCUS_GAIN:
                        if (playbackDelayed || !userPaused) {
                            synchronized (focusLock) {
                                playbackDelayed = false;
                            }

                            setVolume(initVolume);

                            boolean autostart = mPlayer.getConfig().getAutostart();
                            if (autostart) {
                                mPlayer.play();
                            }
                        }
                        break;
                    case AudioManager.AUDIOFOCUS_LOSS:
                        mPlayer.pause();
                        synchronized (focusLock) {
                            wasInterrupted = true;
                            playbackDelayed = false;
                        }
                        hasAudioFocus = false;
                        break;
                    case AudioManager.AUDIOFOCUS_LOSS_TRANSIENT:
                        mPlayer.pause();
                        synchronized (focusLock) {
                            wasInterrupted = true;
                            playbackDelayed = false;
                        }
                        break;
                    case AudioManager.AUDIOFOCUS_LOSS_TRANSIENT_CAN_DUCK:
                        setVolume(initVolume / 2);
                        break;
                }
            } else {
                lowerApiOnAudioFocus(focusChange);
            }
        }
    }

    private void setVolume(int volume) {
        if (!mPlayer.getMute()) {
            mPlayer.setVolume(volume);
        }
    }

    private void updateWakeLock(boolean enable) {
        if (mWindow != null) {
            if (enable && !isInBackground) {
                mWindow.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON);
            } else {
                mWindow.clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON);
            }
        }
    }

    // Ad events

    @Override
    public void onAdLoaded(AdLoadedEvent adLoadedEvent) {
        WritableMap event = Arguments.createMap();
        event.putString("message", "onAdEvent");
        event.putInt("client", Util.getAdEventClientValue(adLoadedEvent));
        event.putInt("type", Util.getAdEventTypeValue(Util.AdEventType.JWAdEventTypeLoaded));
        emitViewEvent("topAdEvent", event);
    }

    @Override
    public void onAdLoadedXml(AdLoadedXmlEvent adLoadedXmlEvent) {
        WritableMap event = Arguments.createMap();
        event.putString("message", "onAdEvent");
        event.putInt("client", Util.getAdEventClientValue(adLoadedXmlEvent));
        event.putInt("type", Util.getAdEventTypeValue(Util.AdEventType.JWAdEventTypeLoadedXml));
        emitViewEvent("topAdEvent", event);
    }

    @Override
    public void onAdPause(AdPauseEvent adPauseEvent) {
        WritableMap event = Arguments.createMap();
        event.putString("message", "onAdEvent");
        event.putString("reason", adPauseEvent.getAdPauseReason().toString());
        event.putInt("client", Util.getAdEventClientValue(adPauseEvent));
        event.putInt("type", Util.getAdEventTypeValue(Util.AdEventType.JWAdEventTypePause));
        emitViewEvent("topAdEvent", event);
    }

    @Override
    public void onAdPlay(AdPlayEvent adPlayEvent) {
        WritableMap event = Arguments.createMap();
        event.putString("message", "onAdEvent");
        event.putString("reason", adPlayEvent.getAdPlayReason().toString());
        event.putInt("client", Util.getAdEventClientValue(adPlayEvent));
        event.putInt("type", Util.getAdEventTypeValue(Util.AdEventType.JWAdEventTypePlay));
        emitViewEvent("topAdEvent", event);
    }

    @Override
    public void onAdBreakEnd(AdBreakEndEvent adBreakEndEvent) {
        WritableMap event = Arguments.createMap();
        event.putString("message", "onAdEvent");
        event.putInt("client", Util.getAdEventClientValue(adBreakEndEvent));
        event.putInt("type", Util.getAdEventTypeValue(Util.AdEventType.JWAdEventTypeAdBreakEnd));
        emitViewEvent("topAdEvent", event);
    }

    @Override
    public void onAdBreakStart(AdBreakStartEvent adBreakStartEvent) {
        WritableMap event = Arguments.createMap();
        event.putString("message", "onAdEvent");
        event.putInt("client", Util.getAdEventClientValue(adBreakStartEvent));
        event.putInt("type", Util.getAdEventTypeValue(Util.AdEventType.JWAdEventTypeAdBreakStart));
        emitViewEvent("topAdEvent", event);
    }

    @Override
    public void onAdBreakIgnored(AdBreakIgnoredEvent adBreakIgnoredEvent) {
        WritableMap event = Arguments.createMap();
        event.putString("message", "onAdEvent");
        event.putInt("client", Util.getAdEventClientValue(adBreakIgnoredEvent));
        event.putInt("type", Util.getAdEventTypeValue(Util.AdEventType.JWAdEventTypeAdBreakIgnored));
        emitViewEvent("topAdEvent", event);
    }

    @Override
    public void onAdClick(AdClickEvent adClickEvent) {
        WritableMap event = Arguments.createMap();
        event.putString("message", "onAdEvent");
        event.putInt("client", Util.getAdEventClientValue(adClickEvent));
        event.putInt("type", Util.getAdEventTypeValue(Util.AdEventType.JWAdEventTypeClicked));
        emitViewEvent("topAdEvent", event);
    }

    @Override
    public void onAdCompanions(AdCompanionsEvent adCompanionsEvent) {
        WritableMap event = Arguments.createMap();
        event.putString("message", "onAdEvent");
        event.putInt("client", Util.getAdEventClientValue(adCompanionsEvent));
        event.putInt("type", Util.getAdEventTypeValue(Util.AdEventType.JWAdEventTypeCompanion));
        emitViewEvent("topAdEvent", event);
    }

    @Override
    public void onAdComplete(AdCompleteEvent adCompleteEvent) {
        WritableMap event = Arguments.createMap();
        event.putString("message", "onAdEvent");
        event.putInt("client", Util.getAdEventClientValue(adCompleteEvent));
        event.putInt("type", Util.getAdEventTypeValue(Util.AdEventType.JWAdEventTypeComplete));
        emitViewEvent("topAdEvent", event);
    }

    @Override
    public void onAdError(AdErrorEvent adErrorEvent) {
        WritableMap event = Arguments.createMap();
        event.putString("message", "onPlayerAdError");
        event.putInt("code", adErrorEvent.getCode());
        event.putInt("adErrorCode", adErrorEvent.getAdErrorCode());
        event.putString("error", adErrorEvent.getMessage());
        emitViewEvent("topPlayerAdError", event);
    }

    @Override
    public void onAdWarning(AdWarningEvent adWarningEvent) {
        WritableMap event = Arguments.createMap();
        event.putString("message", "onPlayerAdWarning");
        event.putInt("code", adWarningEvent.getCode());
        event.putInt("adErrorCode", adWarningEvent.getAdErrorCode());
        event.putString("warning", adWarningEvent.getMessage());
        emitViewEvent("topPlayerAdWarning", event);
    }

    @Override
    public void onAdImpression(AdImpressionEvent adImpressionEvent) {
        WritableMap event = Arguments.createMap();
        event.putString("message", "onAdEvent");
        event.putInt("client", Util.getAdEventClientValue(adImpressionEvent));
        event.putInt("type", Util.getAdEventTypeValue(Util.AdEventType.JWAdEventTypeImpression));
        emitViewEvent("topAdEvent", event);
    }

    @Override
    public void onAdMeta(AdMetaEvent adMetaEvent) {
        WritableMap event = Arguments.createMap();
        event.putString("message", "onAdEvent");
        event.putInt("client", Util.getAdEventClientValue(adMetaEvent));
        event.putInt("type", Util.getAdEventTypeValue(Util.AdEventType.JWAdEventTypeMeta));
        emitViewEvent("topAdEvent", event);
    }

    @Override
    public void onAdRequest(AdRequestEvent adRequestEvent) {
        WritableMap event = Arguments.createMap();
        event.putString("message", "onAdEvent");
        event.putInt("client", Util.getAdEventClientValue(adRequestEvent));
        event.putInt("type", Util.getAdEventTypeValue(Util.AdEventType.JWAdEventTypeRequest));
        emitViewEvent("topAdEvent", event);
    }

    @Override
    public void onAdSchedule(AdScheduleEvent adScheduleEvent) {
        WritableMap event = Arguments.createMap();
        event.putString("message", "onAdEvent");
        event.putInt("client", Util.getAdEventClientValue(adScheduleEvent));
        event.putInt("type", Util.getAdEventTypeValue(Util.AdEventType.JWAdEventTypeSchedule));
        emitViewEvent("topAdEvent", event);
    }

    @Override
    public void onAdSkipped(AdSkippedEvent adSkippedEvent) {
        WritableMap event = Arguments.createMap();
        event.putString("message", "onAdEvent");
        event.putInt("client", Util.getAdEventClientValue(adSkippedEvent));
        event.putInt("type", Util.getAdEventTypeValue(Util.AdEventType.JWAdEventTypeSkipped));
        emitViewEvent("topAdEvent", event);
    }

    @Override
    public void onAdStarted(AdStartedEvent adStartedEvent) {
        WritableMap event = Arguments.createMap();
        event.putString("message", "onAdEvent");
        event.putInt("client", Util.getAdEventClientValue(adStartedEvent));
        event.putInt("type", Util.getAdEventTypeValue(Util.AdEventType.JWAdEventTypeStarted));
        emitViewEvent("topAdEvent", event);
    }

    @Override
    public void onAdTime(AdTimeEvent adTimeEvent) {
        WritableMap event = Arguments.createMap();
        event.putString("message", "onAdTime");
        event.putDouble("position", adTimeEvent.getPosition());
        event.putDouble("duration", adTimeEvent.getDuration());
        emitViewEvent("topAdTime", event);
    }

    @Override
    public void onAdViewableImpression(AdViewableImpressionEvent adViewableImpressionEvent) {
        // send everything?
    }

    @Override
    public void onBeforeComplete(BeforeCompleteEvent beforeCompleteEvent) {
        WritableMap event = Arguments.createMap();
        event.putString("message", "onBeforeComplete");
        emitViewEvent("topBeforeComplete", event);

        updateWakeLock(false);
    }

    @Override
    public void onBeforePlay(BeforePlayEvent beforePlayEvent) {
        // Ideally done in onFirstFrame instead
        // if (backgroundAudioEnabled) {
        //     doBindService();
        // }

        WritableMap event = Arguments.createMap();
        event.putString("message", "onBeforePlay");
        emitViewEvent("topBeforePlay", event);
    }

    // Audio Events

    @Override
    public void onAudioTracks(AudioTracksEvent audioTracksEvent) {
        WritableMap event = Arguments.createMap();
        event.putString("message", "onAudioTracks");
        emitViewEvent("topAudioTracks", event);
    }

    @Override
    public void onAudioTrackChanged(AudioTrackChangedEvent audioTrackChangedEvent) {

    }

    // Captions Events

    @Override
    public void onCaptionsChanged(CaptionsChangedEvent captionsChangedEvent) {
        WritableMap event = Arguments.createMap();
        event.putString("message", "onCaptionsChanged");
        event.putInt("index", captionsChangedEvent.getCurrentTrack());
        emitViewEvent("topCaptionsChanged", event);
    }

    @Override
    public void onCaptionsList(CaptionsListEvent captionsListEvent) {
        WritableMap event = Arguments.createMap();
        List<Caption> captionTrackList = captionsListEvent.getCaptions();
        WritableArray captionTracks = Arguments.createArray();
        if (captionTrackList != null) {
            for(int i = 0; i < captionTrackList.size(); i++) {
                WritableMap captionTrack = Arguments.createMap();
                Caption track = captionTrackList.get(i);
                captionTrack.putString("file", track.getFile());
                captionTrack.putString("label", track.getLabel());
                captionTrack.putBoolean("default", track.isDefault());
                captionTracks.pushMap(captionTrack);
            }
        }
        event.putString("message", "onCaptionsList");
        event.putInt("index", captionsListEvent.getCurrentCaptionIndex());
        event.putArray("tracks", captionTracks);
        emitViewEvent("topCaptionsList", event);

    }

    // Player Events

    @Override
    public void onBuffer(BufferEvent bufferEvent) {
        WritableMap event = Arguments.createMap();
        event.putString("message", "onBuffer");
        emitViewEvent("topBuffer", event);

        updateWakeLock(true);
    }

    @Override
    public void onComplete(CompleteEvent completeEvent) {
        WritableMap event = Arguments.createMap();
        event.putString("message", "onComplete");
        emitViewEvent("topComplete", event);

        updateWakeLock(false);
    }

    @Override
    public void onControlBarVisibilityChanged(ControlBarVisibilityEvent controlBarVisibilityEvent) {
        WritableMap event = Arguments.createMap();
        event.putString("message", "onControlBarVisible");
        event.putBoolean("visible", controlBarVisibilityEvent.isVisible());
        emitViewEvent("topControlBarVisible", event);

        updateWakeLock(true);
    }

    @Override
    public void onControls(ControlsEvent controlsEvent) {

    }

    @Override
    public void onDisplayClick(DisplayClickEvent displayClickEvent) {

    }

    @Override
    public void onError(ErrorEvent errorEvent) {
        WritableMap event = Arguments.createMap();
        event.putString("message", "onError");
        Exception ex = errorEvent.getException();
        if (ex != null) {
            event.putString("error", ex.toString());
            event.putString("description", errorEvent.getMessage());
            event.putInt("errorCode", errorEvent.getErrorCode());
        }
        emitViewEvent("topPlayerError", event);

        updateWakeLock(false);
    }

    @Override
    public void onFirstFrame(FirstFrameEvent firstFrameEvent) {
        if (backgroundAudioEnabled) {
            doBindService();
            requestAudioFocus();
        }
        WritableMap onFirstFrame = Arguments.createMap();
        onFirstFrame.putString("message", "onLoaded");
        onFirstFrame.putDouble("loadTime", firstFrameEvent.getLoadTime());
        emitViewEvent("topFirstFrame",
                onFirstFrame);
    }

    @Override
    public void onFullscreen(FullscreenEvent fullscreenEvent) {
        if (fullscreenEvent.getFullscreen()) {
            if (mPlayerView != null) {
                mPlayerView.requestFocus();
            }

            WritableMap eventExitFullscreen = Arguments.createMap();
            eventExitFullscreen.putString("message", "onFullscreen");
            emitViewEvent("topFullScreen",
                    eventExitFullscreen);
        }
        // The false (exit) case is intentionally not handled here: the SDK also fires
        // onFullscreenDidDismiss(FullscreenExitReasonEvent) for every exit, which carries a
        // reason. topFullScreenExit is emitted from there instead so it fires exactly once,
        // with the reason included, matching the iOS bridge's approach.
    }

    /**
     * Fired after the fullscreen handler has applied the exit, with the reason the SDK left
     * fullscreen. Mirrors the iOS bridge's reason-carrying onFullScreenExit.
     */
    @Override
    public void onFullscreenDidDismiss(FullscreenExitReasonEvent event) {
        WritableMap eventExitFullscreen = Arguments.createMap();
        eventExitFullscreen.putString("message", "onFullscreenExit");
        eventExitFullscreen.putString("reason", event.getReason().toString());
        emitViewEvent("topFullScreenExit",
                eventExitFullscreen);
    }

    @Override
    public void onIdle(IdleEvent idleEvent) {

    }

    @Override
    public void onPause(PauseEvent pauseEvent) {
        WritableMap event = Arguments.createMap();
        event.putString("message", "onPause");
        // Same wire values as iOS where both platforms report a reason (see PauseReason in
        // index.d.ts), e.g. "interaction", "external". "audio-interruption" is Android-only.
        event.putString("reason", pauseEvent.getPauseReason() != null
                ? pauseEvent.getPauseReason().toString() : "unknown");
        emitViewEvent("topPause", event);

        updateWakeLock(false);

        if (!wasInterrupted) {
            userPaused = true;
        }
    }

    @Override
    public void onPlay(PlayEvent playEvent) {
        // Ideally done in onFirstFrame instead
        // if (backgroundAudioEnabled) {
        //     doBindService();
        //     requestAudioFocus();
        // }

        WritableMap event = Arguments.createMap();
        event.putString("message", "onPlay");
        emitViewEvent("topPlay", event);

        updateWakeLock(true);

        userPaused = false;
        wasInterrupted = false;
    }

    @Override
    public void onPlaylistComplete(PlaylistCompleteEvent playlistCompleteEvent) {
        WritableMap event = Arguments.createMap();
        event.putString("message", "onPlaylistComplete");
        emitViewEvent("topPlaylistComplete", event);

        updateWakeLock(false);
    }

    @Override
    public void onPlaylistItem(PlaylistItemEvent playlistItemEvent) {
        // Ideally done in onFirstFrame instead
        // if (backgroundAudioEnabled) {
        //     doBindService();
        // }

        currentPlayingIndex = playlistItemEvent.getIndex();

        WritableMap event = Arguments.createMap();
        event.putString("message", "onPlaylistItem");
        event.putInt("index", playlistItemEvent.getIndex());
        event.putString("playlistItem", JsonHelper.toJson(playlistItemEvent.getPlaylistItem()));
        emitViewEvent("topPlaylistItem", event);
    }

    @Override
    public void onPlaylist(PlaylistEvent playlistEvent) {
        WritableMap event = Arguments.createMap();
        event.putString("message", "onPlaylist");
        java.util.List<PlaylistItem> items = playlistEvent.getPlaylist();
        StringBuilder sb = new StringBuilder("[");
        for (int i = 0; i < items.size(); i++) {
            if (i > 0) sb.append(",");
            sb.append(JsonHelper.toJson(items.get(i)));
        }
        sb.append("]");
        event.putString("playlist", sb.toString());
        emitViewEvent("topPlaylist", event);
    }

    @Override
    public void onPlaylistItemMetadataChanged(PlaylistItemMetadataChangedEvent playlistItemMetadataChangedEvent) {
        WritableMap event = Arguments.createMap();
        event.putString("message", "onPlaylistItemMetadataChanged");
        event.putInt("index", playlistItemMetadataChangedEvent.getIndex());
        event.putString("playlistItem", JsonHelper.toJson(playlistItemMetadataChangedEvent.getPlaylistItem()));
        emitViewEvent("topPlaylistItemMetadataChanged", event);
    }

    @Override
    public void onReady(ReadyEvent readyEvent) {
        WritableMap event = Arguments.createMap();
        event.putString("message", "onPlayerReady");
        emitViewEvent("topOnPlayerReady", event);

        updateWakeLock(true);
    }

    @Override
    public void onSeek(SeekEvent seekEvent) {
        WritableMap event = Arguments.createMap();
        event.putString("message", "onSeek");
        event.putDouble("position", seekEvent.getPosition());
        event.putDouble("offset", seekEvent.getOffset());
        emitViewEvent("topSeek", event);
    }

    @Override
    public void onSeeked(SeekedEvent seekedEvent) {
        WritableMap event = Arguments.createMap();
        event.putString("message", "onSeeked");
        event.putDouble("position", seekedEvent.getPosition());
        emitViewEvent("topSeeked", event);
    }

    @Override
    public void onPlaybackRateChanged(PlaybackRateChangedEvent playbackRateChangedEvent) {
        WritableMap event = Arguments.createMap();
        event.putString("message", "onRateChanged");
        event.putDouble("rate", playbackRateChangedEvent.getPlaybackRate());
        if (mPlayer != null) {
            event.putDouble("at", mPlayer.getPosition());
        }
        emitViewEvent("topRateChanged", event);
    }

    @Override
    public void onSetupError(SetupErrorEvent setupErrorEvent) {
        WritableMap event = Arguments.createMap();
        event.putString("message", "onSetupError");
        event.putString("errorMessage", setupErrorEvent.getMessage());
        event.putInt("errorCode", setupErrorEvent.getCode());
        emitViewEvent("topSetupPlayerError", event);

        updateWakeLock(false);
    }

    @Override
    public void onTime(TimeEvent timeEvent) {
        WritableMap event = Arguments.createMap();
        event.putString("message", "onTime");
        event.putDouble("position", timeEvent.getPosition());
        event.putDouble("duration", timeEvent.getDuration());
        emitViewEvent("topTime", event);
    }

    @Override
    public void onMeta(MetaEvent metaEvent) {
        // Carries either ID3 frames reached during playback or track-format statistics;
        // RNJWPlayerMetadata maps each to its own `metadataType` (`id3` / `media`).
        emitMetadataEvent("topMeta", "onMeta", RNJWPlayerMetadata.fromMetaEvent(metaEvent));
    }

    @Override
    public void onMeta(InPlaylistTimedMetadataEvent inPlaylistTimedMetadataEvent) {
        // EXT-X-DATERANGE / EXT-X-PROGRAM-DATE-TIME reached during playback.
        emitMetadataEvent("topMeta", "onMeta",
                RNJWPlayerMetadata.fromInPlaylistTimedMetadata(inPlaylistTimedMetadataEvent));
    }

    @Override
    public void onMeta(EventMessageMetadataEvent eventMessageMetadataEvent) {
        // DASH emsg boxes reached during playback: one JS event per message.
        for (WritableMap event : RNJWPlayerMetadata.fromEventMessages(eventMessageMetadataEvent.getEventMessages())) {
            emitMetadataEvent("topMeta", "onMeta", event);
        }
    }

    @Override
    public void onMeta(ExternalMetadataEvent externalMetadataEvent) {
        // A configured `externalMetadata` cue point reached during playback.
        emitMetadataEvent("topMeta", "onMeta",
                RNJWPlayerMetadata.fromExternalMetadata(externalMetadataEvent.getExternalMetadata()));
    }

    @Override
    public void onMetadataCueParsed(MetadataCueParsedEvent metadataCueParsedEvent) {
        // A metadata cue was parsed ahead of playback (ID3, emsg, date-range, program-date-time).
        for (WritableMap event : RNJWPlayerMetadata.fromMetadataCueParsed(metadataCueParsedEvent)) {
            emitMetadataEvent("topMetadataCueParsed", "onMetadataCueParsed", event);
        }
    }

    private void emitMetadataEvent(String topEvent, String message, WritableMap event) {
        if (event == null) {
            return;
        }
        event.putString("message", message);
        emitViewEvent(topEvent, event);
    }

    // Picture in Picture events

    @Override
    public void onPipClose(PipCloseEvent pipCloseEvent) {

    }

    @Override
    public void onPipOpen(PipOpenEvent pipOpenEvent) {

    }

    // Casting events

    private boolean mIsCastActive = false;

    /**
     * Get if this player-view is currently casting
     *
     * @return true if casting
     */
    public boolean getIsCastActive() {
        return mIsCastActive;
    }

    @Override
    public void onCast(CastEvent castEvent) {
        WritableMap event = Arguments.createMap();
        event.putString("message", "onCasting");
        event.putString("device", castEvent.getDeviceName());
        event.putBoolean("active", castEvent.isActive());
        event.putBoolean("available", castEvent.isAvailable());
        emitViewEvent("topCasting", event);
        mIsCastActive = castEvent.isActive();
        // stop/start the background audio service if it's running and we're casting
        if (castEvent.isActive()) {
            doUnbindService();
        } else {
            if (backgroundAudioEnabled) {
                mMediaServiceController = newMediaServiceController();
                doBindService();
            }
        }
    }

    // LifecycleEventListener

    @Override
    public void onHostResume() {
        sessionDepth++;
        if (sessionDepth == 1) {
            isInBackground = false;
        }
    }

    @Override
    public void onHostPause() {
        if (sessionDepth > 0)
            sessionDepth--;
        if (sessionDepth == 0) {
            isInBackground = true;
        }
    }

    @Override
    public void onHostDestroy() {
        this.destroyPlayer();
    }

    // utils
    private final Map<String, Integer> CLIENT_TYPES = MapBuilder.of(
            "vast", 0,
            "ima", 1,
            "ima_dai", 2);

    private final Map<String, UiGroup> GROUP_TYPES = ImmutableMap.<String, UiGroup>builder()
            .put("overlay", UiGroup.OVERLAY)
            .put("control_bar", UiGroup.CONTROLBAR)
            .put("center_controls", UiGroup.CENTER_CONTROLS)
            .put("next_up", UiGroup.NEXT_UP)
            .put("error", UiGroup.ERROR)
            .put("playlist", UiGroup.PLAYLIST)
            .put("controls_container", UiGroup.PLAYER_CONTROLS_CONTAINER)
            .put("settings_menu", UiGroup.SETTINGS_MENU)
            .put("quality_submenu", UiGroup.SETTINGS_QUALITY_SUBMENU)
            .put("captions_submenu", UiGroup.SETTINGS_CAPTIONS_SUBMENU)
            .put("playback_submenu", UiGroup.SETTINGS_PLAYBACK_SUBMENU)
            .put("audiotracks_submenu", UiGroup.SETTINGS_AUDIOTRACKS_SUBMENU)
            .put("casting_menu", UiGroup.CASTING_MENU).build();
}


