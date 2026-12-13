import 'loudness.dart';
import 'song.dart';

/// The album of each queued file, for the native rule "no crossfade between
/// tracks of one album" (keys as the extractor tags tracks, see [nativeKey]).
///
/// Only when albums play as albums: in a plain shuffle two tracks of one album
/// meeting is chance, and a hard cut between unrelated songs is what the
/// rule would give them; they blend like any others.
Map<String, int> crossfadeAlbums(
  List<Song> songs, {
  required int seconds,
  required bool shuffled,
  required bool keepAlbumsTogether,
}) {
  if (seconds <= 0 || (shuffled && !keepAlbumsTogether)) return const {};
  return {for (final s in songs) nativeKey(s.uri): s.albumId};
}

/// Will [from] crossfade into [to], with [albums] from [crossfadeAlbums]?
/// Mirrors `Crossfade.between` on the native side.
bool crossfadesInto(Song from, Song to, {required int seconds, required Map<String, int> albums}) {
  if (seconds <= 0 || from.uri == to.uri) return false;
  final a = albums[nativeKey(from.uri)];
  final b = albums[nativeKey(to.uri)];
  return !(a != null && a == b);
}
