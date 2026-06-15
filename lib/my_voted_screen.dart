import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'constant/app_assets.dart';
import 'movie_detail_screen.dart';

class MyVotedScreen extends StatefulWidget {
  const MyVotedScreen({super.key});

  @override
  State<MyVotedScreen> createState() => _MyVotedScreenState();
}

class _MyVotedScreenState extends State<MyVotedScreen> {
  final Set<String> _loadingMovies = {};

  Future<void> _toggleVote(
    BuildContext context,
    String userDocId,
    String movieId,
    bool isUnvoting,
  ) async {
    if (_loadingMovies.contains(movieId)) return;

    setState(() {
      _loadingMovies.add(movieId);
    });

    try {
      final userRef = FirebaseFirestore.instance
          .collection('users')
          .doc(userDocId);
      final movieRef = FirebaseFirestore.instance
          .collection('movies')
          .doc(movieId);

      if (isUnvoting) {
        await userRef.set({
          'votedMovies': FieldValue.arrayRemove([movieId]),
          'movieStars': {movieId: FieldValue.delete()},
          'voteSources': {movieId: FieldValue.delete()},
          'voteTimestamps': {movieId: FieldValue.delete()},
        }, SetOptions(merge: true));
        await movieRef.update({'votes': FieldValue.increment(-1)});

        if (!context.mounted) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Vote removed')));
      } else {
        await userRef.set({
          'votedMovies': FieldValue.arrayUnion([movieId]),
          'movieStars': {movieId: 5},
          'voteSources': {movieId: 'normal'},
          'voteTimestamps': {movieId: FieldValue.serverTimestamp()},
        }, SetOptions(merge: true));
        await movieRef.update({'votes': FieldValue.increment(1)});

        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Vote cast successfully!')),
        );
      }
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to update vote: $e')));
    } finally {
      if (mounted) {
        setState(() {
          _loadingMovies.remove(movieId);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final uid = user?.uid ?? '';

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          // Background Image
          Positioned.fill(
            child: Image.asset(AppAssets.otherBackground, fit: BoxFit.cover),
          ),
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Logo Header
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
                  child: Image.asset(
                    AppAssets.imageKashishLogo2,
                    height: 50,
                    fit: BoxFit.contain,
                  ),
                ),

                // Header with Back Button and Title
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 8,
                    ),
                    child: StreamBuilder<QuerySnapshot>(
                      stream: FirebaseFirestore.instance
                          .collection('users')
                          .where('uid', isEqualTo: uid)
                          .snapshots(),
                      builder: (context, snapshot) {
                        int voteCount = 0;
                        List<String> votedMovieIds = [];
                        String userDocId = '';
                        Map<String, dynamic> movieStarsMap = {};

                        if (snapshot.hasData &&
                            snapshot.data!.docs.isNotEmpty) {
                          final userDoc = snapshot.data!.docs.first;
                          userDocId = userDoc.id;
                          final userData =
                              userDoc.data() as Map<String, dynamic>;
                          votedMovieIds = List<String>.from(
                            userData['votedMovies'] ?? [],
                          );
                          movieStarsMap =
                              userData['movieStars'] as Map<String, dynamic>? ??
                              {};
                          voteCount = votedMovieIds.length;
                        }

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                GestureDetector(
                                  onTap: () => Navigator.pop(context),
                                  child: Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.08),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.arrow_back,
                                      color: Colors.white,
                                      size: 24,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 20),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'My Voted Movies',
                                        style: TextStyle(
                                          fontSize: 24,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                                      Text(
                                        '$voteCount films voted',
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: Colors.white.withOpacity(0.6),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 24),
                            if (votedMovieIds.isEmpty)
                              const Expanded(
                                child: Center(
                                  child: Text(
                                    "You haven't voted for any movies yet.",
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 16,
                                    ),
                                  ),
                                ),
                              )
                            else
                              _buildMoviesGrid(
                                votedMovieIds,
                                userDocId,
                                movieStarsMap,
                              ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMoviesGrid(
    List<String> movieIds,
    String userDocId,
    Map<String, dynamic> movieStarsMap,
  ) {
    return Expanded(
      child: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('movies')
            .where(FieldPath.documentId, whereIn: movieIds.toList())
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFF0419D)),
              ),
            );
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const SizedBox();
          }

          final movies = snapshot.data!.docs.toList();
          movies.sort((a, b) {
            final aData = a.data() as Map<String, dynamic>;
            final bData = b.data() as Map<String, dynamic>;
            final aTitle = (aData['title'] ?? '').toString().toLowerCase();
            final bTitle = (bData['title'] ?? '').toString().toLowerCase();
            return aTitle.compareTo(bTitle);
          });

          return GridView.builder(
            padding: const EdgeInsets.only(bottom: 24),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              childAspectRatio: 0.52,
              crossAxisSpacing: 12,
              mainAxisSpacing: 20,
            ),
            itemCount: movies.length,
            itemBuilder: (context, index) {
              final movieData = movies[index].data() as Map<String, dynamic>;
              final movieTitle = movieData['title']?.toString() ?? 'UNKNOWN';
              final duration = _formatDuration(movieData['duration']);
              final posterUrl = movieData['posterUrl'];
              final votes = movieData['votes'] ?? 0;
              final movieId = movies[index].id;

              return GestureDetector(
                onTap: () {
                  final movieDataWithId = Map<String, dynamic>.from(movieData);
                  movieDataWithId['id'] = movieId;
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          MovieDetailScreen(movieData: movieDataWithId),
                    ),
                  );
                },
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Poster with Vote Count Overlay
                    Expanded(
                      child: Container(
                        clipBehavior: Clip.antiAlias,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          color: const Color(0xFF322A45),
                        ),
                        child: Stack(children: [_buildMoviePoster(posterUrl)]),
                      ),
                    ),
                    const SizedBox(height: 8),
                    // Title
                    Text(
                      movieTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    // Duration
                    Text(
                      duration,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.6),
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 8),
                    // Voted Button
                    GestureDetector(
                      onTap: null,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(6),
                          gradient: const LinearGradient(
                            colors: [Color(0xFFF0419D), Color(0xFF4C75F2)],
                          ),
                        ),
                        child: _loadingMovies.contains(movieId)
                            ? const Center(
                                child: SizedBox(
                                  width: 12,
                                  height: 12,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 1.5,
                                    color: Colors.white,
                                  ),
                                ),
                              )
                            : const Stack(
                                alignment: Alignment.center,
                                children: [
                                  Opacity(
                                    opacity: 0.0,
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(Icons.favorite_border, size: 10),
                                        SizedBox(width: 4),
                                        Text("Vote This Film", style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold)),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    "Voted",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 9,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  String _formatDuration(dynamic value) {
    if (value == null) return '0h 0m';
    String durationStr = value.toString().toLowerCase();

    // If it's already in "2h 30m" format, return as is
    if (durationStr.contains('h') || durationStr.contains('m')) {
      return durationStr;
    }

    // Try to parse as integer (minutes)
    int? minutes = int.tryParse(durationStr.replaceAll(RegExp(r'[^0-9]'), ''));
    if (minutes == null) return durationStr;

    int h = minutes ~/ 60;
    int m = minutes % 60;

    if (h > 0) {
      return '${h}h ${m}m';
    } else {
      return '${m}m';
    }
  }

  Widget _buildMoviePoster(dynamic posterUrl) {
    if (posterUrl == null || posterUrl.toString().trim().isEmpty) {
      return const Center(
        child: Icon(
          Icons.movie_creation_outlined,
          color: Colors.white24,
          size: 40,
        ),
      );
    }

    String url = posterUrl.toString().trim();

    if (url.startsWith('gs://')) {
      return FutureBuilder<String>(
        future: FirebaseStorage.instance.refFromURL(url).getDownloadURL(),
        builder: (context, snapshot) {
          if (snapshot.hasData) {
            return CachedNetworkImage(
              imageUrl: snapshot.data!,
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
              placeholder: (context, url) => const Center(
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Color(0xFFF0419D),
                  ),
                ),
              ),
              errorWidget: (context, url, error) => const Center(
                child: Icon(
                  Icons.broken_image_outlined,
                  color: Colors.white24,
                  size: 30,
                ),
              ),
            );
          }
          return const Center(
            child: SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Color(0xFFF0419D),
              ),
            ),
          );
        },
      );
    }

    return CachedNetworkImage(
      imageUrl: url,
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      placeholder: (context, url) => const Center(
        child: SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: Color(0xFFF0419D),
          ),
        ),
      ),
      errorWidget: (context, url, error) => const Center(
        child: Icon(
          Icons.broken_image_outlined,
          color: Colors.white24,
          size: 40,
        ),
      ),
    );
  }
}
