import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';
import '../models/track.dart';
import '../theme/app_theme.dart';
import '../widgets/track_widgets.dart';
import '../providers/library_provider.dart';
import '../utils/extensions.dart';

// ── Genre Screen ──────────────────────────────────────────────────────────────

class GenreScreen extends StatefulWidget {
  final String genre;
  const GenreScreen({super.key, required this.genre});
  @override
  State<GenreScreen> createState() => _GenreScreenState();
}

class _GenreScreenState extends State<GenreScreen> {
  List<Track> _tracks = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final tracks =
        await context.read<ApiService>().fetchByGenre(widget.genre, limit: 30);
    if (mounted) {
      setState(() {
        _tracks = tracks;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppTheme.bg,
        body: CustomScrollView(
          slivers: [
            SliverAppBar(
              backgroundColor: AppTheme.bg,
              expandedHeight: 140,
              pinned: true,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back_ios_new,
                    color: AppTheme.t1, size: 20),
                onPressed: () => Navigator.pop(context),
              ),
              flexibleSpace: FlexibleSpaceBar(
                title: Text(
                  widget.genre.capitalize(),
                  style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.t1),
                ),
                titlePadding: const EdgeInsets.fromLTRB(16, 0, 0, 16),
                background: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AppTheme.crimsonDark.withValues(alpha: 0.6),
                        AppTheme.bg,
                      ],
                    ),
                  ),
                ),
              ),
            ),
            if (_loading)
              const SliverFillRemaining(
                child: Center(
                    child: CircularProgressIndicator(
                        color: AppTheme.crimson, strokeWidth: 2)),
              )
            else ...[
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: Text(
                    '${_tracks.length} tracks',
                    style: const TextStyle(fontSize: 12, color: AppTheme.t3),
                  ),
                ),
              ),
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (ctx, i) => TrackRow(
                    track: _tracks[i],
                    queue: _tracks,
                    index: i,
                    showIndex: true,
                  ),
                  childCount: _tracks.length,
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 80)),
            ],
          ],
        ),
      );
}

// ── Playlist Screen ───────────────────────────────────────────────────────────

class PlaylistScreen extends StatelessWidget {
  final Playlist playlist;
  const PlaylistScreen({super.key, required this.playlist});

  @override
  Widget build(BuildContext context) {
    final lib = context.watch<LibraryProvider>();
    // Get up-to-date playlist
    final pl = lib.playlists.firstWhere(
      (p) => p.id == playlist.id,
      orElse: () => playlist,
    );

    return Scaffold(
      backgroundColor: AppTheme.bg,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            backgroundColor: AppTheme.bg,
            expandedHeight: 200,
            pinned: true,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new,
                  color: AppTheme.t1, size: 20),
              onPressed: () => Navigator.pop(context),
            ),
            actions: [
              if (pl.id != 'liked')
                IconButton(
                  icon: const Icon(Icons.delete_outline,
                      color: AppTheme.t3, size: 22),
                  onPressed: () {
                    lib.deletePlaylist(pl.id);
                    Navigator.pop(context);
                  },
                ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                pl.name,
                style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.t1),
              ),
              titlePadding: const EdgeInsets.fromLTRB(16, 0, 0, 16),
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [AppTheme.bg2, AppTheme.bg],
                  ),
                ),
                child: Center(
                  child: Text(
                    pl.emoji ?? '🎵',
                    style: const TextStyle(fontSize: 64),
                  ),
                ),
              ),
            ),
          ),
          if (pl.tracks.isEmpty)
            const SliverFillRemaining(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.queue_music, color: AppTheme.t4, size: 48),
                    SizedBox(height: 12),
                    Text('Playlist is empty',
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.t2)),
                    SizedBox(height: 4),
                    Text('Like tracks or search to add music here',
                        style: TextStyle(fontSize: 13, color: AppTheme.t3),
                        textAlign: TextAlign.center),
                  ],
                ),
              ),
            )
          else ...[
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                child: Text(
                  '${pl.tracks.length} tracks',
                  style: const TextStyle(fontSize: 12, color: AppTheme.t3),
                ),
              ),
            ),
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (ctx, i) => TrackRow(
                  track: pl.tracks[i],
                  queue: pl.tracks,
                  index: i,
                  showIndex: true,
                  onMoreTap: pl.id != 'liked'
                      ? () => lib.removeTrackFromPlaylist(
                          pl.id, pl.tracks[i].id)
                      : null,
                ),
                childCount: pl.tracks.length,
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 80)),
          ],
        ],
      ),
    );
  }
}


