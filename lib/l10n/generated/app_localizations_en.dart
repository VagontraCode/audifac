// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String songs(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count songs',
      one: '1 song',
    );
    return '$_temp0';
  }

  @override
  String albums(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count albums',
      one: '1 album',
    );
    return '$_temp0';
  }

  @override
  String playlistsCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count playlists',
      one: '1 playlist',
    );
    return '$_temp0';
  }

  @override
  String plays(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count plays',
      one: '1 play',
    );
    return '$_temp0';
  }

  @override
  String folders(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count folders',
      one: '1 folder',
    );
    return '$_temp0';
  }

  @override
  String files(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files',
      one: '1 file',
    );
    return '$_temp0';
  }

  @override
  String eqPresets(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count EQ presets',
      one: '1 EQ preset',
    );
    return '$_temp0';
  }

  @override
  String rules(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rules',
      one: '1 rule',
    );
    return '$_temp0';
  }

  @override
  String newFavorites(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count new favorites',
      one: '1 new favorite',
    );
    return '$_temp0';
  }

  @override
  String favoritesCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count favorites',
      one: '1 favorite',
    );
    return '$_temp0';
  }

  @override
  String listens(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count listens',
      one: '1 listen',
    );
    return '$_temp0';
  }

  @override
  String historyEntries(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count history entries',
      one: '1 history entry',
    );
    return '$_temp0';
  }

  @override
  String get goodNight => 'Good night';

  @override
  String get goodMorning => 'Good morning';

  @override
  String get goodAfternoon => 'Good afternoon';

  @override
  String get goodEvening => 'Good evening';

  @override
  String get yourStats => 'Your stats';

  @override
  String get settings => 'Settings';

  @override
  String get shuffleAll => 'Shuffle all';

  @override
  String get favorites => 'Favorites';

  @override
  String get recentlyPlayed => 'Recently played';

  @override
  String get recentlyAdded => 'Recently added';

  @override
  String get yourPlaylists => 'Your playlists';

  @override
  String get newPlaylist => 'New playlist';

  @override
  String get create => 'Create';

  @override
  String get tabHome => 'Home';

  @override
  String get tabLibrary => 'Library';

  @override
  String get tabSearch => 'Search';

  @override
  String get couldNotPlayFile => 'Couldn\'t play this file';

  @override
  String couldNotPlay(Object title) {
    return 'Couldn\'t play \"$title\" — skipped';
  }

  @override
  String get back => 'Back';

  @override
  String get noFavoritesYet => 'No favorites yet';

  @override
  String get noFavoritesHint =>
      'Tap the heart in the player, or use a song\'s menu, to save it here.';

  @override
  String get play => 'Play';

  @override
  String get shuffle => 'Shuffle';

  @override
  String get pause => 'Pause';

  @override
  String get next => 'Next';

  @override
  String get more => 'More';

  @override
  String get nowPlaying => 'Now playing';

  @override
  String get upNext => 'Up next';

  @override
  String get shuffled => 'Shuffled';

  @override
  String get nothingQueued => 'Nothing else queued.';

  @override
  String get all => 'All';

  @override
  String get looseFiles => 'Loose files';

  @override
  String playCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Play $count songs',
      one: 'Play 1 song',
    );
    return '$_temp0';
  }

  @override
  String get renamePlaylist => 'Rename playlist';

  @override
  String get rename => 'Rename';

  @override
  String get deletePlaylistTitle => 'Delete playlist?';

  @override
  String deletePlaylistBody(Object name) {
    return '\"$name\" will be deleted. Your songs stay on the device.';
  }

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get playlistOptions => 'Playlist options';

  @override
  String get emptyPlaylist => 'Empty playlist';

  @override
  String get noSongsYet => 'No songs yet';

  @override
  String get noSongsYetHint =>
      'Use \"Add to playlist…\" from any song\'s menu.';

  @override
  String get removeFromPlaylist => 'Remove from playlist';

  @override
  String get searchHint => 'Songs, albums, artists';

  @override
  String get findYourMusic => 'Find your music';

  @override
  String get searchBy => 'Search by song title, artist or album.';

  @override
  String get noResults => 'No results';

  @override
  String nothingMatches(Object query) {
    return 'Nothing matches \"$query\".';
  }

  @override
  String get artists => 'Artists';

  @override
  String get albumsTitle => 'Albums';

  @override
  String get songsTitle => 'Songs';

  @override
  String get playNext => 'Play next';

  @override
  String playingNext(Object title) {
    return 'Playing \"$title\" next';
  }

  @override
  String get addToQueue => 'Add to queue';

  @override
  String get addedToQueue => 'Added to queue';

  @override
  String get addToPlaylistEllipsis => 'Add to playlist…';

  @override
  String get addToPlaylist => 'Add to playlist';

  @override
  String get removeFromFavorites => 'Remove from favorites';

  @override
  String get addToFavorites => 'Add to favorites';

  @override
  String get addedToFavorites => 'Added to favorites';

  @override
  String get removedFromFavorites => 'Removed from favorites';

  @override
  String get soundPresetEllipsis => 'Sound preset…';

  @override
  String get songInfo => 'Song info';

  @override
  String get goToAlbum => 'Go to album';

  @override
  String get goToArtist => 'Go to artist';

  @override
  String get playlistName => 'Playlist name';

  @override
  String alreadyIn(Object name) {
    return 'Already in \"$name\"';
  }

  @override
  String addedSongsTo(num count, Object name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Added $count songs to \"$name\"',
      one: 'Added 1 song to \"$name\"',
    );
    return '$_temp0';
  }

  @override
  String createdPlaylist(Object name) {
    return 'Created \"$name\"';
  }

  @override
  String get couldNotReadMusic => 'Could not read your music';

  @override
  String get tryAgain => 'Try again';

  @override
  String get noAudioFound => 'No audio found';

  @override
  String get noAudioFoundHint =>
      'audifac looked through your whole phone and SD card. Copy some audio files to the device, then scan again.';

  @override
  String get scanAgain => 'Scan again';

  @override
  String get everythingHidden => 'Everything is hidden';

  @override
  String everythingHiddenHint(Object count) {
    return '$count audio files were found, but your library filters (minimum length, recordings, excluded folders) hide them all.';
  }

  @override
  String get librarySettings => 'Library settings';

  @override
  String get allowAccessTitle => 'Allow access to your music';

  @override
  String get accessTurnedOff =>
      'Access was turned off. Enable \"Music and audio\" for audifac in system settings.';

  @override
  String get accessNeeded =>
      'audifac needs permission to find the songs stored on this device.';

  @override
  String get openSettings => 'Open settings';

  @override
  String get allowAccess => 'Allow access';

  @override
  String get searchingPhone => 'Searching your phone for audio…';

  @override
  String get searchingPhoneHint =>
      'Internal storage and SD card, every folder.';

  @override
  String get sortTitle => 'Title';

  @override
  String get sortArtist => 'Artist';

  @override
  String get sortAlbum => 'Album';

  @override
  String get sortRecentlyAdded => 'Recently added';

  @override
  String get sortMostPlayed => 'Most played';

  @override
  String get sortRandom => 'Random';

  @override
  String get qualityHiRes => 'Hi-Res';

  @override
  String get qualityLossless => 'Lossless';

  @override
  String get qualityLossy => 'Lossy';

  @override
  String get qualityUnknown => 'Unknown';

  @override
  String get sourceMusic => 'Music';

  @override
  String get sourceDownloads => 'Downloads';

  @override
  String get sourceRecordings => 'Recordings';

  @override
  String get sourcePodcasts => 'Podcasts';

  @override
  String get sourceAudiobooks => 'Audiobooks';

  @override
  String get sourceHidden => 'Hidden folder';

  @override
  String get sourceOther => 'Other';

  @override
  String get off => 'Off';

  @override
  String get volumeTrack => 'Track';

  @override
  String get volumeAlbum => 'Album';

  @override
  String get volumeSmart => 'Smart';

  @override
  String get range7Days => '7 days';

  @override
  String get range30Days => '30 days';

  @override
  String get rangeYear => 'Year';

  @override
  String get rangeAllTime => 'All time';

  @override
  String get fieldTitle => 'Title';

  @override
  String get fieldArtist => 'Artist';

  @override
  String get fieldAlbum => 'Album';

  @override
  String get fieldGenre => 'Genre';

  @override
  String get fieldFolder => 'Folder';

  @override
  String get fieldQuality => 'Quality';

  @override
  String get fieldCodec => 'Codec';

  @override
  String get fieldSource => 'Source';

  @override
  String get fieldYear => 'Year';

  @override
  String get fieldLength => 'Length (minutes)';

  @override
  String get fieldPlays => 'Play count';

  @override
  String get fieldAdded => 'Added';

  @override
  String get fieldLastPlayed => 'Last played';

  @override
  String get fieldFavorite => 'Favorite';

  @override
  String get opContains => 'contains';

  @override
  String get opNotContains => 'doesn\'t contain';

  @override
  String get opIs => 'is';

  @override
  String get opIsNot => 'is not';

  @override
  String get opAtLeast => 'at least';

  @override
  String get opAtMost => 'at most';

  @override
  String get opWithin => 'in the last (days)';

  @override
  String get opNotWithin => 'not in the last (days)';

  @override
  String get opNever => 'Never';

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

  @override
  String ruleWithin(Object days, Object field) {
    return '$field in the last $days days';
  }

  @override
  String ruleNotWithin(Object days, Object field) {
    return '$field over $days days ago';
  }

  @override
  String ruleNot(Object field) {
    return 'Not $field';
  }

  @override
  String get neverPlayed => 'Never played';

  @override
  String get allSongs => 'All songs';

  @override
  String get or => 'or';

  @override
  String get smartForgotten => 'Not played in 30 days';

  @override
  String get smartAddedThisWeek => 'Added this week';

  @override
  String get reasonSession => 'this session';

  @override
  String get reasonSong => 'song';

  @override
  String get reasonAlbum => 'album';

  @override
  String get reasonArtist => 'artist';

  @override
  String get reasonGenre => 'genre';

  @override
  String get reasonSource => 'source';

  @override
  String get reasonDefault => 'default';

  @override
  String get thisSong => 'This song';

  @override
  String get thisAlbum => 'This album';

  @override
  String get thisArtist => 'This artist';

  @override
  String get thisGenre => 'This genre';

  @override
  String get thisSource => 'This source';

  @override
  String get filterPeak => 'Peak';

  @override
  String get filterLowShelf => 'Low shelf';

  @override
  String get filterHighShelf => 'High shelf';

  @override
  String get filterLowPass => 'Low-pass';

  @override
  String get filterHighPass => 'High-pass';

  @override
  String get filterNotch => 'Notch';

  @override
  String get presetNoCorrection => 'No correction';

  @override
  String get presetFlat => 'Flat';

  @override
  String get presetBassBoost => 'Bass boost';

  @override
  String get presetBassReducer => 'Bass reducer';

  @override
  String get presetTrebleBoost => 'Treble boost';

  @override
  String get presetTrebleReducer => 'Treble reducer';

  @override
  String get presetVocal => 'Vocal';

  @override
  String get presetClassical => 'Classical';

  @override
  String get presetElectronic => 'Electronic';

  @override
  String get presetAcoustic => 'Acoustic';

  @override
  String get presetLoudness => 'Loudness';

  @override
  String get presetLateNight => 'Late night';

  @override
  String get presetSmallSpeakers => 'Small speakers';

  @override
  String get presetSpoken => 'Spoken word';

  @override
  String get scanningStorage => 'Scanning internal storage and SD card…';

  @override
  String shown(Object count) {
    return '$count shown';
  }

  @override
  String shownOfFound(Object found, Object shown) {
    return '$shown shown of $found found';
  }

  @override
  String scannedIn(num count, Object seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files on storage, scanned in $seconds s',
      one: '1 file on storage, scanned in $seconds s',
    );
    return '$_temp0';
  }

  @override
  String lastScanFailed(Object error) {
    return 'Last scan failed: $error';
  }

  @override
  String get appearance => 'Appearance';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get languageSystem => 'Phone language';

  @override
  String get sound => 'Sound';

  @override
  String get equalizer => 'Equalizer';

  @override
  String get equalizerOnSummary => 'On · presets, headphone correction, rules';

  @override
  String get volumeMatching => 'Volume matching';

  @override
  String get crossfade => 'Crossfade';

  @override
  String seconds(Object count) {
    return '$count s';
  }

  @override
  String get crossfadeOffHint =>
      'Off: songs play gaplessly, exactly as mastered.';

  @override
  String get crossfadeOnHint =>
      'Songs blend into each other — except tracks of the same album, which stay gapless.';

  @override
  String get keepAlbumsTogether => 'Keep albums together when shuffling';

  @override
  String get keepAlbumsTogetherHint =>
      'Shuffles whole albums; each plays in order';

  @override
  String get scanDevice => 'Scan device for audio';

  @override
  String get foldersTitle => 'Folders';

  @override
  String get allFoldersIncluded => 'All folders included';

  @override
  String foldersExcluded(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count folders excluded',
      one: '1 folder excluded',
    );
    return '$_temp0';
  }

  @override
  String get showLabels => 'Show labels on songs';

  @override
  String showLabelsAnalysing(Object done, Object total) {
    return 'Source & codec · analysing audio $done / $total…';
  }

  @override
  String get showLabelsHint =>
      'Source folder & codec (e.g. Downloads · FLAC 24/96)';

  @override
  String get showRecordings => 'Show recordings & voice notes';

  @override
  String get showRecordingsHint =>
      'Voice recorder, call recordings, WhatsApp voice notes';

  @override
  String get hideShorterThan => 'Hide audio shorter than';

  @override
  String get ringtonesHidden =>
      'Ringtones, alarms and notification sounds are always hidden.';

  @override
  String get addWidget => 'Add player widget to home screen';

  @override
  String get addWidgetManually =>
      'Long-press your home screen → Widgets → audifac';

  @override
  String get backup => 'Backup';

  @override
  String get backUpToFile => 'Back up to a file';

  @override
  String get backUpHint =>
      'Favorites, playlists, history & play counts, EQ, settings';

  @override
  String get restoreFromFile => 'Restore from a file';

  @override
  String get restoreHint => 'Merges with what you have — nothing is deleted';

  @override
  String get about => 'About';

  @override
  String get aboutAudifac => 'About audifac';

  @override
  String backedUp(Object favorites, Object playlists, Object presets) {
    return 'Backed up $favorites, $playlists, $presets';
  }

  @override
  String backupFailed(Object error) {
    return 'Backup failed: $error';
  }

  @override
  String cantRestore(Object reason) {
    return 'Can\'t restore: $reason';
  }

  @override
  String get restored => 'Restored';

  @override
  String fromBackupOf(Object date, Object version) {
    return 'From a backup of $date (audifac $version):';
  }

  @override
  String listensRestored(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count listens (play counts & stats)',
      one: '1 listen (play counts & stats)',
    );
    return '$_temp0';
  }

  @override
  String missingSongs(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count songs from the backup aren\'t on this device and were skipped.',
      one: '1 song from the backup isn\'t on this device and was skipped.',
    );
    return '$_temp0';
  }

  @override
  String get ok => 'OK';

  @override
  String get internalStorage => 'Internal storage';

  @override
  String get sdCard => 'SD card';

  @override
  String scanningFolder(Object folder) {
    return 'Scanning $folder…';
  }

  @override
  String get foldersIntro =>
      'audifac scans your whole phone and SD card automatically. Untick a folder to hide its audio and skip it when scanning.';

  @override
  String get foldersWithAudio => 'Folders with audio';

  @override
  String get noneFoundYet => 'None found yet.';

  @override
  String get hiddenFolders => 'Hidden folders';

  @override
  String get hiddenFoldersIntro =>
      'Android hides some folders and files from apps: folders with a \".nomedia\" file (like WhatsApp voice notes), and WavPack (.wv) and TTA files, which it doesn\'t recognise as audio, and CUE sheets (one-file albums split into tracks). Add their folder here to include them.';

  @override
  String get remove => 'Remove';

  @override
  String get addFolder => 'Add a folder';

  @override
  String get rescanLibrary => 'Rescan library';

  @override
  String get playlistsTitle => 'Playlists';

  @override
  String songsOf(Object shown, num total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total songs',
      one: '1 song',
    );
    return '$shown of $_temp0';
  }

  @override
  String get noSongsMatch => 'No songs match';

  @override
  String get noSongsMatchHint => 'Try another quality, codec or source.';

  @override
  String get clearFilters => 'Clear filters';

  @override
  String get sort => 'Sort';

  @override
  String get shuffleAlbums => 'Shuffle albums';

  @override
  String get smartPlaylists => 'Smart playlists';

  @override
  String get newLabel => 'New';

  @override
  String get trackGain => 'Track gain';

  @override
  String get albumGain => 'Album gain';

  @override
  String get smartGain => 'Smart (album gain for whole albums)';

  @override
  String get fromTags => 'ReplayGain tags';

  @override
  String measuredLufs(Object lufs) {
    return 'measured $lufs LUFS';
  }

  @override
  String get notAnalysedYetShort => 'not analysed yet';

  @override
  String get volumeIntro =>
      'Plays every song at the same loudness (ReplayGain 2.0, −18 LUFS), from its tags or an EBU R128 measurement. Applied before the equalizer; dynamics are untouched.';

  @override
  String get volumeOffHint => 'Songs play at their mastered level.';

  @override
  String get volumeTrackHint =>
      'Every song at the same loudness — best for shuffle and mixes.';

  @override
  String get volumeAlbumHint =>
      'Albums keep their quiet and loud songs as mastered.';

  @override
  String get volumeSmartHint =>
      'Album gain while one album plays in order, track gain otherwise.';

  @override
  String nowLine(Object text) {
    return 'Now: $text';
  }

  @override
  String get preamp => 'Pre-amp';

  @override
  String get preampHint =>
      '−18 LUFS is quieter than most modern music; +3 to +6 dB is common.';

  @override
  String get untaggedGain => 'Songs without loudness data';

  @override
  String get untaggedGainHint =>
      'Used until a song is analysed, and for formats that can\'t be.';

  @override
  String get preventClipping => 'Prevent clipping';

  @override
  String get preventClippingHint => 'Never raise a song above its peak level';

  @override
  String songsWithTags(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count songs with tags',
      one: '1 song with tags',
    );
    return '$_temp0';
  }

  @override
  String songsMeasured(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count songs measured',
      one: '1 song measured',
    );
    return '$_temp0';
  }

  @override
  String cantBeAnalysed(Object count) {
    return '$count can\'t be analysed';
  }

  @override
  String notAnalysedYet(Object count) {
    return '$count not analysed yet';
  }

  @override
  String get upcomingAnalysed =>
      'Upcoming songs are analysed automatically while volume matching is on.';

  @override
  String analysingProgress(Object done, Object total) {
    return 'Analysing $done / $total…';
  }

  @override
  String get stop => 'Stop';

  @override
  String get wholeLibraryAnalysed => 'Whole library analysed';

  @override
  String analyseNow(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Analyse $count songs now',
      one: 'Analyse 1 song now',
    );
    return '$_temp0';
  }

  @override
  String get nothingYet => 'Nothing yet';

  @override
  String get playCountRule =>
      'A song counts as played once you\'ve heard half of it (or 4 minutes).';

  @override
  String get listening => 'listening';

  @override
  String playsWord(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'plays',
      one: 'play',
    );
    return '$_temp0';
  }

  @override
  String daysWord(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'days',
      one: 'day',
    );
    return '$_temp0';
  }

  @override
  String get topSongs => 'Top songs';

  @override
  String get topArtists => 'Top artists';

  @override
  String get topAlbums => 'Top albums';

  @override
  String smartCopyName(Object name) {
    return '$name (mine)';
  }

  @override
  String get smartOptions => 'Smart playlist options';

  @override
  String get editCopy => 'Edit a copy';

  @override
  String get editRules => 'Edit rules';

  @override
  String get noMatchingSongs => 'No matching songs';

  @override
  String get noMatchingSongsHint =>
      'Songs appear here as soon as they match the rules.';

  @override
  String get smartPlaylist => 'Smart playlist';

  @override
  String get save => 'Save';

  @override
  String get name => 'Name';

  @override
  String get match => 'Match';

  @override
  String get allRules => 'All rules';

  @override
  String get anyRule => 'Any rule';

  @override
  String get addRule => 'Add rule';

  @override
  String get order => 'Order';

  @override
  String get limit => 'Limit';

  @override
  String get none => 'None';

  @override
  String get noSongsMatchYet => 'No songs match yet';

  @override
  String songsMatchNow(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count songs match right now',
      one: '1 song matches right now',
    );
    return '$_temp0';
  }

  @override
  String get field => 'Field';

  @override
  String get removeRule => 'Remove rule';

  @override
  String get sleepTimer => 'Sleep timer';

  @override
  String get sleepHint => 'Music fades out, then pauses.';

  @override
  String minutesShort(Object count) {
    return '$count min';
  }

  @override
  String get endOfSong => 'End of this song';

  @override
  String get endOfQueue => 'End of the queue';

  @override
  String get turnOff => 'Turn off';

  @override
  String stopsIn(Object time) {
    return 'Stops in $time';
  }

  @override
  String get stopsAtSongEnd => 'Stops at the end of this song';

  @override
  String get stopsAtQueueEnd => 'Stops at the end of the queue';

  @override
  String get songEnd => 'Song end';

  @override
  String get queueEnd => 'Queue end';

  @override
  String get playbackSpeed => 'Playback speed';

  @override
  String get speed => 'Speed';

  @override
  String get speedHint =>
      'For audiobooks & podcasts; voices keep their pitch. Music plays at 1× unless you remember a speed for its album or artist.';

  @override
  String get rememberFor => 'Remember for';

  @override
  String get asSetAbove => 'As set above';

  @override
  String get soireeAnalysis => 'Analyse songs for soirées';

  @override
  String get soireeSection => 'Soirée';

  @override
  String get soireeTitle => 'Soirée';

  @override
  String get planSoiree => 'Plan a soirée';

  @override
  String get planSoireeHint =>
      'A mix from your songs that ends on the dance floor';

  @override
  String get shapeHouseParty => 'House party';

  @override
  String get shapeDinnerToDance => 'Dinner → dance';

  @override
  String get shapeStraightToFloor => 'Straight to the floor';

  @override
  String get shapeWithCoolDown => 'With a cool-down';

  @override
  String get shapeWindDown => 'Wind down';

  @override
  String hoursShort(Object hours) {
    return '$hours h';
  }

  @override
  String get curveHint =>
      'The line is the evening, from calm (bottom) to everybody dancing (top); the dots are the songs. Drag the big points to reshape it.';

  @override
  String get songsFrom => 'Songs from';

  @override
  String get wholeLibrary => 'Whole library';

  @override
  String get regenerate => 'Another mix';

  @override
  String get addSong => 'Add a song';

  @override
  String get saveAsPlaylist => 'Save as a playlist';

  @override
  String get swap => 'Swap';

  @override
  String get lock => 'Keep here';

  @override
  String get unlock => 'Unlock';

  @override
  String insteadOf(Object title) {
    return 'Instead of $title';
  }

  @override
  String levelOf(Object level) {
    return 'level $level';
  }

  @override
  String get playSoiree => 'Play';

  @override
  String soireeSummary(Object count, Object duration) {
    return '$count songs · $duration';
  }

  @override
  String soireeAnalysingBanner(Object done, Object total) {
    return '$done / $total songs analysed. The mix gets better as the analysis goes on.';
  }

  @override
  String get soireeNothingYet =>
      'No song analysed yet: the analysis has started, the mix appears as songs are measured.';

  @override
  String soireeTooShort(Object duration) {
    return 'Only $duration of analysed songs here: choose a shorter evening, more songs (another playlist or the whole library), or wait for the analysis.';
  }

  @override
  String get noAlternatives => 'Every analysed song is already in this soirée.';

  @override
  String get soireeCrossfadeTitle => 'Blend the songs?';

  @override
  String soireeCrossfadeBody(Object seconds) {
    return 'A soirée flows better when each song fades into the next. Turn on a $seconds s crossfade? (Settings → Sound.)';
  }

  @override
  String get keepItOff => 'Keep it off';

  @override
  String turnOnCrossfade(Object seconds) {
    return 'Turn on $seconds s';
  }

  @override
  String get readTheRoom => 'Read the room';

  @override
  String soireeNow(Object count, Object index, Object level) {
    return 'Song $index of $count · level $level';
  }

  @override
  String get moreEnergy => 'More energy';

  @override
  String get moreEnergyHint => 'The floor is ready: the next songs go higher';

  @override
  String get moreEnergyDone => 'The next songs bring more energy';

  @override
  String get keepItHere => 'Keep it here';

  @override
  String get keepItHereHint => 'Stay at this level for the rest of the night';

  @override
  String get keepItHereDone => 'The next songs stay at this level';

  @override
  String get calmItDown => 'Calm it down';

  @override
  String get calmItDownHint => 'A breather: the next songs are calmer';

  @override
  String get calmItDownDone => 'The next songs are calmer';

  @override
  String get endSoiree => 'End the soirée';

  @override
  String get endSoireeHint => 'The queue stays; the soirée controls go away';

  @override
  String get soireeLearn => 'Learn from soirées';

  @override
  String get learnedAtSoirees => 'learned at soirées';

  @override
  String get soireeLearnHint =>
      'Songs skipped during a soirée count as less danceable, songs played through at the peak as more';

  @override
  String get soireeNotYet => 'Not analysed yet: it\'s on its way.';

  @override
  String get soireeAnalysisOff =>
      'Turn on \"Analyse songs for soirées\" in Settings → Library.';

  @override
  String get soireeCantAnalyse => 'This format can\'t be analysed.';

  @override
  String get tempo => 'Tempo';

  @override
  String get danceability => 'Danceability';

  @override
  String get energy => 'Energy';

  @override
  String get groove => 'Groove';

  @override
  String get setByYou => 'set by you';

  @override
  String get tapTempo => 'Tap tempo';

  @override
  String get tapTempoHint =>
      'Tap along with the beat while the song plays. ×½ and ×2 fix a tempo read at half or double speed.';

  @override
  String get tap => 'Tap';

  @override
  String get lessDanceable => 'Less danceable';

  @override
  String get moreDanceable => 'More danceable';

  @override
  String get resetMeasured => 'Back to measured';

  @override
  String get soireeAnalysisHint =>
      'Tempo, groove and energy of every song, measured on the phone, for the soirée builder';

  @override
  String soireeAnalysing(Object done, Object minutes, Object total) {
    return 'Analysing $done / $total · about $minutes min left';
  }

  @override
  String soireeAnalysed(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count songs analysed',
      one: '1 song analysed',
      zero: 'No song analysed yet',
    );
    return '$_temp0';
  }

  @override
  String get spectrum => 'Spectrum';

  @override
  String get spectrogram => 'Spectrogram';

  @override
  String get stereoImage => 'Stereo';

  @override
  String get correlation => 'Correlation';

  @override
  String get correlationHint =>
      '+1: mono · around 0: wide stereo · below 0: out of phase (thin bass on speakers, fades in mono). The scope stands upright for mono and leans towards the louder side.';

  @override
  String get chapters => 'Chapters';

  @override
  String chapterN(Object n) {
    return 'Chapter $n';
  }

  @override
  String get notALyricsFile => 'That isn\'t a lyrics file (.lrc or .txt)';

  @override
  String get lyrics => 'Lyrics';

  @override
  String get lyricsOptions => 'Lyrics options';

  @override
  String get useLyricsFile => 'Use a lyrics file (.lrc / .txt)…';

  @override
  String get removeAttachedFile => 'Remove the attached file';

  @override
  String get noLyrics => 'No lyrics';

  @override
  String get noLyricsHint =>
      'Lyrics come from the song\'s tags or an .lrc file with the same name.';

  @override
  String get chooseLyricsFile => 'Choose a lyrics file';

  @override
  String get close => 'Close';

  @override
  String get queue => 'Queue';

  @override
  String get signalPathAndSpectrum => 'Signal path and spectrum';

  @override
  String get back15 => 'Back 15 seconds';

  @override
  String get forward30 => 'Forward 30 seconds';

  @override
  String get repeat => 'Repeat';

  @override
  String get equalizerOff => 'Equalizer off';

  @override
  String get signal => 'Signal';

  @override
  String get meterLegend => 'Bar: RMS · line: peak (dBFS)';

  @override
  String get signalPath => 'Signal path';

  @override
  String volumeDb(Object db) {
    return 'volume $db';
  }

  @override
  String crossfadeSeconds(Object seconds) {
    return '$seconds s crossfade';
  }

  @override
  String get decoded => 'Decoded';

  @override
  String get notThroughDsp => 'Not playing through the DSP';

  @override
  String get bitTransparent => 'Bit-transparent (no processing) → 32-bit float';

  @override
  String get processing => 'Processing';

  @override
  String dspProcessing(Object what) {
    return '$what → 32-bit float, 64-bit math';
  }

  @override
  String get androidMixer => 'Android mixer';

  @override
  String noResampling(Object rate) {
    return '$rate — no resampling';
  }

  @override
  String resampled(Object from, Object to) {
    return 'Resampled $from → $to';
  }

  @override
  String get output => 'Output';

  @override
  String get phoneSpeaker => 'Phone speaker';

  @override
  String accepts(Object rates) {
    return 'accepts $rates';
  }

  @override
  String get mono => 'Mono';

  @override
  String get stereo => 'Stereo';

  @override
  String channelsN(Object count) {
    return '$count channels';
  }

  @override
  String get audio => 'Audio';

  @override
  String analysingSuffix(Object quality) {
    return '$quality (analysing…)';
  }

  @override
  String get container => 'Container';

  @override
  String get bitrate => 'Bitrate';

  @override
  String get sampleRate => 'Sample rate';

  @override
  String get bitDepth => 'Bit depth';

  @override
  String get channels => 'Channels';

  @override
  String get duration => 'Duration';

  @override
  String get tags => 'Tags';

  @override
  String get albumArtist => 'Album artist';

  @override
  String get track => 'Track';

  @override
  String get disc => 'Disc';

  @override
  String get composer => 'Composer';

  @override
  String get listeningSection => 'Listening';

  @override
  String get playsLabel => 'Plays';

  @override
  String get listeningTime => 'Listening time';

  @override
  String get loudness => 'Loudness';

  @override
  String replayGainTags(Object db) {
    return 'ReplayGain $db (tags)';
  }

  @override
  String get file => 'File';

  @override
  String get size => 'Size';

  @override
  String get modified => 'Modified';

  @override
  String get indexedBy => 'Indexed by';

  @override
  String get indexedGranted => 'Hidden folder (granted)';

  @override
  String get indexedScan => 'audifac storage scan';

  @override
  String get indexedMediaStore => 'Android media library';

  @override
  String get pathCopied => 'File path copied';

  @override
  String get copyPath => 'Copy path';

  @override
  String get chooseSound => 'Choose a sound';

  @override
  String get soundPreset => 'Sound preset';

  @override
  String get openEqualizer => 'Open equalizer';

  @override
  String get applyTo => 'Apply to';

  @override
  String everyTimePlays(Object what) {
    return 'Every time \"$what\" plays';
  }

  @override
  String get yourPresets => 'Your presets';

  @override
  String get builtIn => 'Built-in';

  @override
  String correctionFor(Object device) {
    return 'Correction for $device';
  }

  @override
  String get correctionHint =>
      'Used automatically whenever audio plays on this output.';

  @override
  String get newCorrection => 'New correction / import AutoEQ';

  @override
  String get deletedPreset => 'Deleted preset';

  @override
  String get rulesAndDevices => 'Rules & devices';

  @override
  String get rulesIntro =>
      'The most specific rule wins: song → album → artist → genre → source → all music. Choosing a preset \"for this session\" overrides rules until you start a new queue.';

  @override
  String get allMusic => 'All music';

  @override
  String get defaultSoundPreset => 'Default sound preset';

  @override
  String get change => 'Change';

  @override
  String get genres => 'Genres';

  @override
  String get sources => 'Sources';

  @override
  String get noRulesYet => 'No rules yet';

  @override
  String get noRulesHint =>
      'Use a song\'s menu → \"Sound preset…\" to pick a preset for that song, album, artist or genre.';

  @override
  String get devices => 'Devices';

  @override
  String deviceNowPlaying(Object device) {
    return '$device · now playing';
  }

  @override
  String get thisSession => 'This session';

  @override
  String get blankGraphic => 'Blank 10-band graphic';

  @override
  String get blankParametric => 'Blank parametric';

  @override
  String get importAutoEqFile => 'Import AutoEQ file (ParametricEQ.txt)';

  @override
  String get pasteAutoEq => 'Paste AutoEQ / Equalizer APO text';

  @override
  String get myHeadphones => 'My headphones';

  @override
  String get mySound => 'My sound';

  @override
  String get imported => 'Imported';

  @override
  String get noAutoEqLines =>
      'No \"Filter: ON PK Fc … Hz Gain … dB Q …\" lines found';

  @override
  String get nameThisPreset => 'Name this preset';

  @override
  String get presetNameHint => 'Preset name';

  @override
  String get duplicatePreset => 'Duplicate preset';

  @override
  String myVersion(Object name) {
    return '$name (my version)';
  }

  @override
  String get renamePreset => 'Rename preset';

  @override
  String get copiedAutoEq => 'Copied as AutoEQ / Equalizer APO text';

  @override
  String nowDefault(Object name) {
    return '\"$name\" is now the default for all music';
  }

  @override
  String get deletePresetTitle => 'Delete preset?';

  @override
  String deletePresetBody(Object name) {
    return '\"$name\" and any rules using it will be removed.';
  }

  @override
  String get eqOffHint =>
      'The equalizer is off — you hear the original sound. Turn it on to apply the presets below.';

  @override
  String deviceLayer(Object device) {
    return 'Device · $device';
  }

  @override
  String get autoForOutput => 'auto for this output';

  @override
  String fromReason(Object reason) {
    return 'from $reason';
  }

  @override
  String get curveLegendDevice =>
      'Bold: device correction · faint: what you hear (both layers)';

  @override
  String get curveLegendSound =>
      'Bold: sound preset · faint: what you hear (both layers)';

  @override
  String get deviceCorrection => 'Device correction';

  @override
  String get graphic => 'Graphic';

  @override
  String get parametric => 'Parametric';

  @override
  String get presetOptions => 'Preset options';

  @override
  String get builtInReadOnly => 'Built-in presets are read-only.';

  @override
  String get duplicateToEdit => 'Duplicate to edit';

  @override
  String get gain => 'Gain';

  @override
  String get autoHeadroom => 'Automatic headroom';

  @override
  String autoHeadroomHint(Object db) {
    return 'Lowers the volume by the biggest boost so it never distorts · now $db';
  }

  @override
  String get boostsExceed =>
      'Boosts exceed 0 dB: the limiter will engage. Lower the preamp or turn on automatic headroom.';

  @override
  String get crossfeed => 'Crossfeed';

  @override
  String get crossfeedHint =>
      'Headphones: blends a little of each channel into the other, like speakers in a room.';

  @override
  String get balance => 'Balance';

  @override
  String get centre => 'Centre';

  @override
  String get behaviour => 'Behaviour';

  @override
  String get askOnPlay => 'Ask when I start listening';

  @override
  String get askOnPlayHint =>
      'Offer your presets when a new queue starts and no rule decides';

  @override
  String rulesDevicesCount(Object devices, Object rules) {
    return '$rules rules · $devices devices';
  }

  @override
  String get newPresetImport => 'New preset / import AutoEQ';

  @override
  String get originalSound => 'Original sound (A)';

  @override
  String get holdToCompare => 'Hold to compare with original';

  @override
  String get removeBand => 'Remove band';

  @override
  String get frequency => 'Frequency';

  @override
  String get qWidth => 'Q (width)';

  @override
  String addBand(Object count, Object max) {
    return 'Add band ($count/$max)';
  }

  @override
  String get curveTip =>
      'Tip: drag a numbered point on the curve; pinch it to change its width.';

  @override
  String get duplicate => 'Duplicate';

  @override
  String get copyAsAutoEq => 'Copy as AutoEQ text';

  @override
  String get useForAllMusic => 'Use for all music';

  @override
  String get forgetDevice => 'Forget device';

  @override
  String get offShort => 'Off';

  @override
  String get wiredHeadphones => 'Wired headphones';

  @override
  String get lastFmIntro =>
      'Scrobbles what you listen to (half a song or 4 minutes counts). Uses your own Last.fm API key — create one free at last.fm/api/account/create.';

  @override
  String lastFmConnectedAs(Object user) {
    return 'Connected as $user';
  }

  @override
  String get lastFmScrobble => 'Scrobble my listening';

  @override
  String get lastFmAllSent => 'Everything sent';

  @override
  String lastFmPending(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count scrobbles waiting for the network',
      one: '1 scrobble waiting for the network',
    );
    return '$_temp0';
  }

  @override
  String get lastFmSendNow => 'Send now';

  @override
  String get lastFmDisconnect => 'Disconnect';

  @override
  String get lastFmKeyHint =>
      'Paste your API key and shared secret, then log in once. Your password isn\'t stored.';

  @override
  String get lastFmApiKey => 'API key';

  @override
  String get lastFmSecret => 'Shared secret';

  @override
  String get lastFmUser => 'Last.fm username';

  @override
  String get lastFmPassword => 'Password';

  @override
  String get lastFmConnect => 'Connect';

  @override
  String get lastFmOff => 'Not connected';

  @override
  String get castTitle => 'Play on…';

  @override
  String get castIntro =>
      'TVs, Chromecasts and network speakers on this Wi-Fi. The device plays the original file (the app\'s EQ and volume matching don\'t apply).';

  @override
  String castingTo(Object device) {
    return 'Playing on $device';
  }

  @override
  String get castingHint =>
      'The phone stays paused; the queue continues on the device.';

  @override
  String get noCastDevices =>
      'Nothing found. Check that the TV or speaker is on and on the same Wi-Fi.';

  @override
  String get searchAgain => 'Search again';

  @override
  String get playOnPhone => 'Play on this phone';

  @override
  String get previous => 'Previous';

  @override
  String get cast => 'Play on a TV or speaker';

  @override
  String get iosAddMusic => 'Adding music';

  @override
  String get iosFilesHint =>
      'Songs downloaded in the Apple Music app appear automatically. To add your own files (FLAC, WAV, ALAC…), copy them into audifac with the Files app (On My iPhone → audifac) or from a computer with Finder / iTunes file sharing.';

  @override
  String get bitPerfect => 'Bit-perfect USB output';

  @override
  String get bitPerfectHint =>
      'Android 14+ with a USB DAC: the file\'s samples reach the DAC untouched, at their own rate, whenever the EQ, volume matching and crossfade are off.';

  @override
  String get bitPerfectOn => 'Bypassed — bit-perfect to the USB DAC';

  @override
  String bitPerfectPaused(Object reason) {
    return 'Paused: $reason';
  }

  @override
  String get bitPerfectByCrossfade => 'crossfade is on';

  @override
  String get bitPerfectByVolume => 'volume matching changes the level';

  @override
  String get bitPerfectByEq => 'the EQ is on';

  @override
  String get bitPerfectBySpeed => 'the speed is changed';

  @override
  String get bitPerfectByResampler => 'the HQ resampler is on';

  @override
  String get bitPerfectByDownmix => 'surround is folded to stereo';

  @override
  String bitPerfectByDevice(Object detail) {
    return 'not available ($detail)';
  }

  @override
  String get hqResampler => 'High-quality resampling';

  @override
  String get hqResamplerHint =>
      'Phone speaker and headphone jack: songs are converted to the rate Android mixes at by audifac\'s own resampler (sharper, linear phase) instead of Android\'s — and songs of different rates follow each other without a gap. From the next song.';

  @override
  String resampledByAudifac(Object from, Object to) {
    return '$from → $to, linear phase';
  }

  @override
  String get levels => 'Levels';

  @override
  String peakDbfs(Object db) {
    return 'peak $db dBFS';
  }

  @override
  String limiterShare(Object percent) {
    return 'limiter working $percent % of the time';
  }

  @override
  String clippedCount(Object count) {
    return '$count clipped samples';
  }

  @override
  String get noClipping => 'no clipping';

  @override
  String get toAndroid => 'To Android';

  @override
  String get float32 => '32-bit float';

  @override
  String get pcm16Dithered => '16-bit, dithered (speed changed)';

  @override
  String get tone => 'Tone';

  @override
  String get bass => 'Bass';

  @override
  String get treble => 'Treble';

  @override
  String get tilt => 'Tilt';

  @override
  String get brighter => 'brighter';

  @override
  String get warmer => 'warmer';

  @override
  String get loudnessCompensation => 'Loudness compensation';

  @override
  String get loudnessCompensationHint =>
      'At low volume the ear hears less bass and treble: they are raised as you turn the volume down (equal-loudness curves), never at full volume.';

  @override
  String loudnessBass(Object db) {
    return 'loudness $db bass';
  }

  @override
  String get stereoSection => 'Stereo';

  @override
  String get width => 'Width';

  @override
  String get channelDelay => 'Channel delay';

  @override
  String get channelDelayHint =>
      'Speakers at different distances: delay the nearer one by about 2.9 ms per metre of difference.';

  @override
  String get invertLeft => 'Invert left polarity';

  @override
  String get invertRight => 'Invert right polarity';

  @override
  String get resetTone => 'Reset tone';

  @override
  String get resetStereo => 'Reset stereo';

  @override
  String get convolution => 'Convolution';

  @override
  String impulseResponseFor(Object device) {
    return 'Impulse response · $device';
  }

  @override
  String get irNone =>
      'None. Load a WAV room or headphone correction (mono, stereo or true stereo); it\'s normalised to 0 dB and used for this output only.';

  @override
  String get loadIr => 'Load WAV';

  @override
  String get removeIr => 'Remove';

  @override
  String irLoaded(Object channels, Object name, Object seconds) {
    return '$name: $channels ch, $seconds s';
  }

  @override
  String get irUnusable =>
      'Not a usable impulse response (a WAV with 1, 2 or 4 channels)';

  @override
  String convolutionWith(Object name) {
    return 'IR $name';
  }

  @override
  String get linearPhase => 'Linear-phase EQ';

  @override
  String get linearPhaseHint =>
      'The EQ shifts no phase: every frequency keeps its timing (an 8192-tap filter instead of the usual ones). Adds about 0.1 s of delay and uses more battery.';

  @override
  String get linearPhaseShort => 'linear phase';

  @override
  String get compressor => 'Compressor';

  @override
  String get compressorLight => 'Light';

  @override
  String get compressorMedium => 'Medium';

  @override
  String get compressorStrong => 'Strong';

  @override
  String get compressorHint =>
      'Brings quiet and loud passages closer: for noisy places or night listening. Off keeps the music\'s dynamics intact.';

  @override
  String compressorIs(Object strength) {
    return 'compressor $strength';
  }

  @override
  String get findHeadphones => 'Find my headphones';

  @override
  String get findHeadphonesHint =>
      'Ready-made correction from the AutoEQ database (online)';

  @override
  String get headphoneModelHint => 'Model, e.g. HD 600, AirPods Pro';

  @override
  String autoEqIntro(Object count) {
    return '$count headphones and earphones measured by reviewers (oratory1990, crinacle…), each with a correction to the Harman target. Type a model; when several reviewers measured it, pick one.';
  }

  @override
  String measuredBy(Object source) {
    return 'measured by $source';
  }

  @override
  String get autoEqOffline =>
      'The AutoEQ database couldn\'t be downloaded. Check your connection.';

  @override
  String get autoEqDownloadFailed => 'This correction couldn\'t be downloaded';

  @override
  String get autoEqCredit =>
      'Data: AutoEQ project by Jaakko Pasanen (github.com/jaakkopasanen/AutoEq)';

  @override
  String get downmix => 'Downmix surround to stereo';

  @override
  String get downmixHint =>
      '5.1 and 7.1 files are folded to stereo first (ITU coefficients), so the EQ, stereo tools and convolution apply to what you hear. Off: Android gets every channel.';

  @override
  String get dynamicRange => 'Dynamic range';

  @override
  String get frequencyContent => 'Frequency content';

  @override
  String upToKhz(Object khz) {
    return 'up to $khz kHz';
  }

  @override
  String get likelyFromLossy =>
      'sharp cut: probably converted from an MP3 / AAC';

  @override
  String get sortResolution => 'Resolution';

  @override
  String get sortBitrate => 'Bitrate';

  @override
  String get sortDynamicRange => 'Dynamic range';

  @override
  String get fakeLossless => 'Fake lossless?';

  @override
  String get duplicatesTitle => 'Duplicates';

  @override
  String duplicatesFound(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count songs in several files',
      one: '1 song in several files',
      zero: 'No song in several files',
    );
    return '$_temp0';
  }

  @override
  String get duplicatesHint =>
      'The same song in several files (formats, copies). The best version comes first: lossless, then resolution, bitrate and dynamic range. Files are never deleted.';

  @override
  String get duplicatesNone => 'No duplicates';

  @override
  String get duplicatesNoneHint => 'Every song is in a single file.';

  @override
  String get bestVersion => 'Best version';

  @override
  String copies(Object count) {
    return '$count copies';
  }

  @override
  String get editTags => 'Edit tags';

  @override
  String get editTagsHint =>
      'Saved in audifac only: the music file is never changed. Clear a field to use the file\'s tag.';

  @override
  String inFile(Object value) {
    return 'In the file: $value';
  }

  @override
  String get fieldAlbumArtist => 'Album artist';

  @override
  String get fieldTrack => 'Track';

  @override
  String get restoreFileTags => 'Restore the file\'s tags';

  @override
  String tagEditsRestored(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tags of $count songs',
      one: 'Tags of 1 song',
    );
    return '$_temp0';
  }

  @override
  String get noArtwork => 'No artwork';

  @override
  String get importM3u => 'Import M3U playlist';

  @override
  String get importM3uHint => 'From another app or a computer (.m3u, .m3u8)';

  @override
  String get exportM3u => 'Export as M3U';

  @override
  String get notAPlaylist => 'This file isn\'t a playlist';

  @override
  String get m3uNoneFound => 'None of its songs are on this phone';

  @override
  String m3uImported(Object found, Object total) {
    return '$found of $total songs found';
  }

  @override
  String savedAs(Object name) {
    return 'Saved $name';
  }

  @override
  String addedSongsToQueue(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count songs added to the queue',
      one: '1 song added to the queue',
    );
    return '$_temp0';
  }

  @override
  String playingSongsNext(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count songs play next',
      one: '1 song plays next',
    );
    return '$_temp0';
  }

  @override
  String spreadInSoiree(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count songs spread through the soirée',
      one: 'Added to the soirée where it fits',
    );
    return '$_temp0';
  }

  @override
  String get addAnAlbum => 'Add an album';

  @override
  String get searchAlbums => 'Search albums';

  @override
  String get useThisFolder => 'Use this folder';

  @override
  String get chooseSources => 'Songs for the soirée';

  @override
  String get chooseSourcesHint =>
      'Mix favourites, playlists and folders (with their subfolders). Nothing ticked: the whole library.';

  @override
  String get planSoireeHere => 'Plan a soirée with these songs';

  @override
  String get leaveOutReligious => 'Leave out religious music';

  @override
  String get religiousOffHint => 'Gospel, worship, louange…';

  @override
  String religiousLeftOut(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count songs left out · Check',
      one: '1 song left out · Check',
      zero: 'No religious song found',
    );
    return '$_temp0';
  }

  @override
  String get religiousTitle => 'Religious music';

  @override
  String get religiousHint =>
      'Found from genre tags and words like Jésus, Seigneur, Nzambe or Alléluia. Untick a song to keep it in soirées.';

  @override
  String reasonGenreIs(Object genre) {
    return 'Genre: $genre';
  }

  @override
  String reasonWordIs(Object word) {
    return 'Says “$word”';
  }

  @override
  String reasonArtistMost(Object artist) {
    return 'Most songs by $artist are religious';
  }

  @override
  String reasonAlbumMost(Object album) {
    return 'Most of $album is religious';
  }

  @override
  String get reasonMarkedByYou => 'Marked by you';

  @override
  String get markReligious => 'Religious: leave out';

  @override
  String get abRepeatSetA => 'A–B repeat: tap to mark the start (A)';

  @override
  String get abRepeatSetB => 'A–B repeat: tap to mark the end (B)';

  @override
  String abRepeatOn(Object from, Object to) {
    return 'Repeating $from – $to. Tap to stop';
  }

  @override
  String get wallpaperColors => 'Wallpaper colours';

  @override
  String get wallpaperColorsHint =>
      'Tint the app with your wallpaper\'s colours (Material You)';

  @override
  String get shareFile => 'Share file…';

  @override
  String get couldNotShare => 'Couldn\'t share this file';

  @override
  String get deleteFile => 'Delete file';

  @override
  String fileDeleted(Object title) {
    return 'Deleted $title';
  }

  @override
  String get couldNotDelete => 'Couldn\'t delete this file';

  @override
  String get bookmarks => 'Bookmarks';

  @override
  String get addBookmark => 'Bookmark';

  @override
  String bookmarkAt(Object time) {
    return 'Bookmark at $time';
  }

  @override
  String get bookmarkNoteHint => 'Note (optional)';

  @override
  String get noBookmarks =>
      'No bookmarks yet. Mark a spot to come back to it later.';

  @override
  String get continueListening => 'Continue listening';

  @override
  String timeLeft(Object time) {
    return '$time left';
  }

  @override
  String get searchLyricsOnline => 'Search online';

  @override
  String get noLyricsOnline => 'No lyrics found online for this song';

  @override
  String get lyricsSearchFailed =>
      'Couldn\'t reach the lyrics service. Check your connection.';

  @override
  String get removeOnlineLyrics => 'Remove downloaded lyrics';

  @override
  String get nothingLost =>
      'Nothing lost on the way: you hear the file as it is (plus the sound you chose).';

  @override
  String qualityChangesAt(Object steps) {
    return 'Quality changes at: $steps';
  }

  @override
  String get lossLossySource => 'lossy file';

  @override
  String get lossResampling => 'Android resampling';

  @override
  String get lossTo16Bit => '16-bit output';

  @override
  String get lossLimiting => 'limiter (lower the EQ or volume)';

  @override
  String get lossBluetooth => 'Bluetooth';

  @override
  String get bluetoothLink => 'Bluetooth link';

  @override
  String get bluetoothReencodes =>
      'Re-encoded for the radio link, usually with loss. The codec (SBC, AAC, aptX, LDAC…) is chosen by the phone and the headphones; see Developer options.';

  @override
  String get abxOpen => 'Blind test: can you really hear it?';

  @override
  String get abxTitle => 'Blind test (ABX)';

  @override
  String get abxNeedsEq =>
      'Turn the equalizer on first: the test compares your sound with the original.';

  @override
  String get abxHowTo =>
      'A is the original, B is your sound. X is one of them, chosen at random. Listen as much as you like, then say which one X is. 10 rounds.';

  @override
  String get abxLevelNote =>
      'Levels are matched, so loudness doesn\'t give the answer away.';

  @override
  String abxTrial(Object n, Object total) {
    return 'Round $n of $total';
  }

  @override
  String get abxListen => 'Listen';

  @override
  String get abxAIsOriginal => 'original';

  @override
  String get abxBIsYourSound => 'your sound';

  @override
  String get abxQuestion => 'X is…';

  @override
  String get abxXIsA => 'X is A';

  @override
  String get abxXIsB => 'X is B';

  @override
  String get abxPlayMusic => 'Play music to start';

  @override
  String get abxHeard => 'You really hear the difference.';

  @override
  String get abxNotHeard => 'Not enough to rule out luck.';

  @override
  String abxLuck(Object percent) {
    return 'Chance of doing this well by guessing: $percent%';
  }

  @override
  String get abxAgain => 'Test again';

  @override
  String get repeatOneState => 'this song';

  @override
  String get repeatAllState => 'all';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get transferTitle => 'Add music from a computer';

  @override
  String get transferSubtitle =>
      'Over Wi-Fi, from any browser: no cable, no app';

  @override
  String get transferStep1 =>
      'On a computer connected to the same Wi-Fi, open this address in a browser:';

  @override
  String get transferStep2 =>
      'Then drop your music files on the page. They are saved in Music/audifac and appear in your library.';

  @override
  String get transferKeepOpen =>
      'Keep this screen open while sending. The address works only while it is open, and only on your Wi-Fi.';

  @override
  String get transferWaiting => 'Waiting for files…';

  @override
  String transferReceived(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files saved',
      one: '1 file saved',
      zero: 'No file saved yet',
    );
    return '$_temp0';
  }

  @override
  String transferRefused(Object reason) {
    return 'Not saved: $reason';
  }

  @override
  String get transferNoWifi =>
      'Connect the phone to Wi-Fi first: the computer sends the files over your local network.';

  @override
  String get transferNeedsAndroid10 =>
      'Receiving files needs Android 10 or later.';

  @override
  String get transferFailed => 'Couldn\'t start receiving. Try again.';

  @override
  String get transferPageTitle => 'Send music to audifac';

  @override
  String get transferPageDrop => 'Drop audio files here';

  @override
  String get transferPageChoose => 'Choose files';

  @override
  String get transferPageDone => 'Saved on the phone';

  @override
  String get transferPageFailed => 'Not saved';

  @override
  String get transferPageNotAudio => 'Not an audio file';

  @override
  String get copy => 'Copy';

  @override
  String get copied => 'Copied';

  @override
  String get keepApart => 'Keep apart';

  @override
  String get keepApartNone => 'Artists you never want back to back';

  @override
  String keepApartPairs(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pairs kept apart',
      one: '1 pair kept apart',
    );
    return '$_temp0';
  }

  @override
  String get keepApartHint =>
      'These artists won\'t play within a few songs of each other.';

  @override
  String get keepApartAdd => 'Add a pair';

  @override
  String get keepApartFirst => 'First artist';

  @override
  String keepApartSecond(Object artist) {
    return 'Keep apart from $artist';
  }

  @override
  String get searchArtists => 'Search artists';

  @override
  String get guestRequests => 'Guest requests';

  @override
  String get guestRequestsHint => 'Guests scan a code and ask for songs';

  @override
  String get guestRequestsOn => 'Take requests';

  @override
  String get guestRequestsPrivacy =>
      'Guests on your Wi-Fi can search your library\'s titles and artists, and ask for songs. You decide what plays.';

  @override
  String get guestQrLabel => 'QR code to open the request page';

  @override
  String get guestScan =>
      'Guests scan this with their phone camera (same Wi-Fi).';

  @override
  String guestPending(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count requests',
      one: '1 request',
      zero: 'Requests',
    );
    return '$_temp0';
  }

  @override
  String get guestNoRequests => 'Nothing yet. Requests appear here.';

  @override
  String guestFrom(Object names) {
    return 'from $names';
  }

  @override
  String get guestAccept => 'Accept';

  @override
  String get guestDecline => 'Decline';

  @override
  String get guestPageTitle => 'Ask for a song';

  @override
  String get guestPageName => 'Your name (optional)';

  @override
  String get guestPageSearch => 'Search a song or an artist';

  @override
  String get guestPageRequest => 'Request';

  @override
  String get guestPageSent => 'Sent ✓';

  @override
  String get guestPageTooMany => 'Wait a minute';

  @override
  String get guestPageFailed => 'Couldn\'t reach the host';

  @override
  String get guestPageNothing => 'Nothing found';
}
