// On-device dictation for a text box. Port of rn_legacy/hooks/useDictation.ts, lib/transcription.ts and
// lib/speechModule.ts, on speech_to_text.
//
// Recordings run entirely on-device: no audio is ever sent to a server, and no audio file is written to disk
// either. Only the resulting transcript text exists. To keep that promise:
//  * Voice is offered only where the phone says it can recognise speech ON the device (RN
//    isVoiceCaptureSupported: isRecognitionAvailable && supportsOnDeviceRecognition). speech_to_text can't
//    tell us that without asking for permissions, so a tiny native channel answers it
//    (com.zeebahealth.app/native → supportsOnDeviceRecognition, in ios/Runner/AppDelegate.swift and
//    android/.../MainActivity.kt): iOS SFSpeechRecognizer.supportsOnDeviceRecognition; Android 12+
//    SpeechRecognizer.isOnDeviceRecognitionAvailable (older Android: no, like expo-speech-recognition).
//    Where it can't, the mic reports "not available" and she types: we never fall back to a recogniser that
//    may send audio away.
//  * Every listen asks for on-device recognition (iOS requiresOnDeviceRecognition; Android the on-device
//    recogniser, which speech_to_text picks because the check above passed).
//  * Web: never supported. The browser's Web Speech API (Chrome) sends audio to the browser maker's servers,
//    so the web build shows the "isn't available on this device" message, as the RN web build did.
//
// The copy below is the RN copy. It is kept here (not in a locale file) because, as in RN, these messages are
// produced by the voice service, not by one screen.
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart'
    show AppLifecycleListener, AppLifecycleState;
import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

const maxRecordingDuration = Duration(seconds: 60);

const _native = MethodChannel('com.zeebahealth.app/native');
final SpeechToText _speech = SpeechToText();
bool? _supportedCache;

/// True where in-app voice notes work (on-device recognition on an iOS/Android phone). False on web.
Future<bool> isVoiceCaptureSupported() async {
  if (kIsWeb) return false;
  if (_supportedCache != null) return _supportedCache!;
  try {
    _supportedCache =
        await _native.invokeMethod<bool>('supportsOnDeviceRecognition') ??
        false;
  } catch (_) {
    // Defensive: a native lookup failure should read as "voice isn't available here", not crash the screen.
    _supportedCache = false;
  }
  return _supportedCache!;
}

/// The last value of [isVoiceCaptureSupported], or null before the first check finished.
bool? get voiceCaptureSupportedNow => kIsWeb ? false : _supportedCache;

// ---- permissions (RN ensureMicPermission) ----
// speech_to_text can say "granted" without asking, but not "can ask again". iOS asks once; Android asks
// twice, then only Settings can change it. So: the first refusal in this app run says "try again and allow
// it"; later ones point to Settings.
bool _askedThisRun = false;

/// The controller that owns the one recogniser right now (speech_to_text has a single set of callbacks).
DictationController? _owner;

Future<({bool granted, bool canAskAgain})> _ensureMicPermission() async {
  try {
    if (await _speech.hasPermission) {
      return (granted: await _initialize(), canAskAgain: true);
    }
  } catch (_) {}
  final askedBefore = _askedThisRun;
  _askedThisRun = true;
  final ok = await _initialize(); // shows the system prompts (microphone; iOS also speech recognition)
  return (granted: ok, canAskAgain: !askedBefore);
}

Future<bool> _initialize() async {
  try {
    return await _speech.initialize(
      onError: (e) => _owner?._onError(e),
      onStatus: (s) => _owner?._onStatus(s),
      finalTimeout: const Duration(seconds: 2),
    );
  } catch (_) {
    return false;
  }
}

/// User-facing message for a recognition error: never a raw error string.
/// (RN messageForErrorCode; speech_to_text's error names mapped onto the expo-speech-recognition codes.)
String messageForError(String errorMsg) {
  final code = errorMsg.split(' ').first;
  switch (code) {
    case 'error_permission':
    case 'error_speech_recognizer_request_not_authorized': // not-allowed
      return 'Microphone access is off — turn it on in Settings, or type instead.';
    case 'error_no_match':
    case 'error_speech_timeout': // no-speech / speech-timeout
      return "We couldn't hear anything — try again, or type instead.";
    case 'error_language_not_supported':
    case 'error_language_unavailable':
    case 'error_speech_recognizer_disabled':
    case 'error_assets_not_installed': // service-not-allowed / language-not-supported
      return "Voice input isn't available on this device right now — try typing instead.";
    case 'error_audio_error':
    case 'error_listen_failed': // audio-capture
      return 'Something interrupted the recording — try again, or type instead.';
    case 'error_network':
    case 'error_network_timeout':
    case 'error_server':
    case 'error_server_disconnected': // network
      return "That needed a network connection it couldn't get — try again, or type instead.";
    case 'error_busy':
    case 'error_speech_recognizer_already_active':
    case 'error_too_many_requests': // busy
      return 'Voice input is still finishing up from last time — wait a moment and try again.';
    case 'error_request_cancelled':
    case 'error_speech_recognizer_connection_interrupted':
    case 'error_speech_recognizer_connection_invalidated': // interrupted
      return "Recording was interrupted — try again when you're ready.";
    default:
      return 'Something went wrong with voice input — try again, or type instead.';
  }
}

const _notSupported =
    "Voice input isn't available on this device — you can type instead.";
const _micNeeded =
    'Microphone access is needed — try again and allow it, or type instead.';
const _micOff =
    'Microphone access is off — turn it on in Settings, or type instead.';
const _heardNothing = "We couldn't hear anything — try again, or type instead.";
const _backgrounded =
    'Recording stopped because Zeeba Health went to the background — try again.';

/// On-device dictation for a text box. [onTranscript] receives the full transcript so far (it replaces the
/// previous partial result), so the caller decides how to merge it with whatever was already typed. Errors
/// are always human-readable messages. Create one per text box (in the widget's State) and dispose it.
class DictationController extends ChangeNotifier {
  // A private field can't be a named initializing formal.
  // ignore: prefer_initializing_formals
  DictationController({required void Function(String text) onTranscript})
    : _onTranscript = onTranscript {
    supported = voiceCaptureSupportedNow ?? false;
    if (voiceCaptureSupportedNow == null) {
      unawaited(
        isVoiceCaptureSupported().then((v) {
          if (_disposed || v == supported) return;
          supported = v;
          notifyListeners();
        }),
      );
    }
    _lifecycle = AppLifecycleListener(onStateChange: _onLifecycle);
  }

  void Function(String text) _onTranscript;

  /// Swap the callback (e.g. when the widget rebuilds with a new closure).
  set onTranscript(void Function(String text) cb) => _onTranscript = cb;

  /// False on web, on phones without on-device recognition, and until the first check finishes.
  bool supported = false;
  bool recording = false;

  /// '' = no error.
  String error = '';

  bool _heardAnySpeech = false;
  bool _hadError = false;
  // False once the caller has taken the text (stop/cancel), so a late final result can't put already-sent
  // words back into the box.
  bool _accepting = false;
  bool _ended = true;
  Timer? _timer;
  late final AppLifecycleListener _lifecycle;
  bool _disposed = false;

  void _set({bool? recording, String? error}) {
    if (_disposed) return;
    if (recording != null) this.recording = recording;
    if (error != null) this.error = error;
    notifyListeners();
  }

  void clearError() => _set(error: '');

  void _clearTimer() {
    _timer?.cancel();
    _timer = null;
  }

  void _onResult(SpeechRecognitionResult r) {
    if (!_accepting || _owner != this) return;
    final transcript = r.recognizedWords;
    if (transcript.trim().isNotEmpty) _heardAnySpeech = true;
    _onTranscript(transcript);
  }

  void _onStatus(String status) {
    if (status != SpeechToText.doneStatus || _ended) return;
    _ended = true; // 'end'
    _clearTimer();
    if (_hadError) {
      _set(recording: false);
      return;
    }
    _set(recording: false, error: _heardAnySpeech ? null : _heardNothing);
  }

  void _onError(SpeechRecognitionError e) {
    if (_ended) return;
    _clearTimer();
    _hadError = true;
    _set(recording: false, error: messageForError(e.errorMsg));
  }

  // A recording that runs while the app is backgrounded is discarded rather than left running.
  void _onLifecycle(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed && recording) {
      _clearTimer();
      _accepting = false;
      _ended = true;
      unawaited(_speech.cancel().catchError((_) {}));
      _set(recording: false, error: _backgrounded);
    }
  }

  Future<void> start() async {
    _set(error: '');
    final ok = await isVoiceCaptureSupported();
    if (_disposed) return;
    if (ok != supported) supported = ok;
    if (!ok) {
      _set(error: _notSupported);
      return;
    }
    final perm = await _ensureMicPermission();
    if (_disposed) return;
    if (!perm.granted) {
      _set(error: perm.canAskAgain ? _micNeeded : _micOff);
      return;
    }
    // Another text box was dictating: it stops (one recogniser).
    if (_owner != null && _owner != this) _owner!._release();
    _owner = this;
    _heardAnySpeech = false;
    _hadError = false;
    _accepting = true;
    _ended = false;
    _set(recording: true);
    try {
      await _speech.listen(
        onResult: _onResult,
        listenOptions: SpeechListenOptions(
          partialResults: true,
          onDevice: true, // never sent to a server
          listenMode: ListenMode.dictation,
          autoPunctuation: true,
          cancelOnError: true,
          localeId: 'en_US',
        ),
      );
    } catch (e) {
      _clearTimer();
      _ended = true;
      _hadError = true;
      // iOS answers onDeviceError when this phone can't keep it on-device: say voice isn't available.
      _set(
        recording: false,
        error: '$e'.contains('onDevice')
            ? _notSupported
            : messageForError('error_listen_failed'),
      );
      return;
    }
    _timer = Timer(
      maxRecordingDuration,
      () => unawaited(_speech.stop().catchError((_) {})),
    );
  }

  Future<void> stop() async {
    _clearTimer();
    if (_owner != this) return;
    try {
      await _speech.stop();
    } catch (_) {}
  }

  /// Stop and discard anything still to come: for when the text has already been used.
  Future<void> cancel() async {
    _accepting = false;
    _heardAnySpeech =
        true; // don't show "couldn't hear anything" for a deliberate cancel
    _clearTimer();
    if (_owner != this) return;
    try {
      await _speech.stop();
    } catch (_) {}
  }

  void _release() {
    _accepting = false;
    _ended = true;
    _clearTimer();
    unawaited(_speech.cancel().catchError((_) {}));
    _set(recording: false);
  }

  @override
  void dispose() {
    if (_owner == this) {
      _release();
      _owner = null;
    }
    _disposed = true;
    _clearTimer();
    _lifecycle.dispose();
    super.dispose();
  }
}
