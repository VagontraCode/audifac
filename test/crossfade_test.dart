import 'package:audifac/models/crossfade.dart';
import 'package:audifac/models/song.dart';
import 'package:audifac/providers/loudness_providers.dart';
import 'package:flutter_test/flutter_test.dart';

Song _song(int id, {int albumId = 1}) => Song(
      id: id,
      uri: 'content://media/external/audio/media/$id',
      path: '/storage/emulated/0/Music/$id.flac',
      title: 't$id',
      artist: 'a',
      artistId: 1,
      album: 'b',
      albumId: albumId,
      duration: const Duration(minutes: 4),
      dateAdded: DateTime(2024),
      sizeBytes: 1000 + id,
      modifiedMs: 5000,
    );

void main() {
  final a1 = _song(1, albumId: 7);
  final a2 = _song(2, albumId: 7);
  final b = _song(3, albumId: 8);

  test('in order, tracks of one album stay gapless and other songs blend', () {
    final albums = crossfadeAlbums([a1, a2, b], seconds: 6, shuffled: false, keepAlbumsTogether: false);
    expect(crossfadesInto(a1, a2, seconds: 6, albums: albums), isFalse);
    expect(crossfadesInto(a2, b, seconds: 6, albums: albums), isTrue);
  });

  test('in a plain shuffle, two tracks of one album meeting by chance blend', () {
    final albums = crossfadeAlbums([a1, a2, b], seconds: 6, shuffled: true, keepAlbumsTogether: false);
    expect(albums, isEmpty);
    expect(crossfadesInto(a1, a2, seconds: 6, albums: albums), isTrue);
  });

  test('shuffling albums together keeps each album gapless', () {
    final albums = crossfadeAlbums([a1, a2, b], seconds: 6, shuffled: true, keepAlbumsTogether: true);
    expect(crossfadesInto(a1, a2, seconds: 6, albums: albums), isFalse);
  });

  test('the queue counts as changed only when its songs or shuffle do', () {
    expect(QueueSongs([a1, b], shuffled: false), QueueSongs([a1, b], shuffled: false));
    expect(QueueSongs([a1, b], shuffled: false), isNot(QueueSongs([b, a1], shuffled: false)));
    expect(QueueSongs([a1, b], shuffled: false), isNot(QueueSongs([a1, b], shuffled: true)));
    expect(QueueSongs([a1], shuffled: false), isNot(QueueSongs([a1, b], shuffled: false)));
  });

  test('never with crossfade off, nor from a file into itself', () {
    expect(crossfadeAlbums([a1, b], seconds: 0, shuffled: false, keepAlbumsTogether: false), isEmpty);
    expect(crossfadesInto(a1, b, seconds: 0, albums: const {}), isFalse);
    expect(crossfadesInto(a1, a1, seconds: 6, albums: const {}), isFalse);
  });
}
