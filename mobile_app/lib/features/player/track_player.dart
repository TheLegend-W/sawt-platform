import 'package:just_audio/just_audio.dart';

/// Wraps the audio player for one recording. The URL comes from the backend
/// and expires after 10 minutes, so a new one is requested on every load.
class TrackPlayer {
  TrackPlayer(this.fetchUrl) : _player = AudioPlayer();

  final Future<String> Function(String trackId) fetchUrl;
  final AudioPlayer _player;

  AudioPlayer get player => _player;

  Future<void> load(String trackId) async {
    final url = await fetchUrl(trackId);
    await _player.setUrl(url);
  }

  Future<void> dispose() => _player.dispose();
}
