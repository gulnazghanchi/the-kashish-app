import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:share_plus/share_plus.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:url_launcher/url_launcher.dart';
import 'constant/app_assets.dart';
import 'widgets/vote_dialog.dart';

class MovieDetailScreen extends StatefulWidget {
  final Map<String, dynamic> movieData;
  final bool fromScan;

  const MovieDetailScreen({
    super.key,
    required this.movieData,
    this.fromScan = false,
  });

  @override
  State<MovieDetailScreen> createState() => _MovieDetailScreenState();
}

class _MovieDetailScreenState extends State<MovieDetailScreen> {
  bool _isVoting = false;

  Future<void> _toggleVote(
    String userDocId,
    bool isUnvoting, {
    int stars = 5,
  }) async {
    final movieId = widget.movieData['id'];
    if (movieId == null) return;

    setState(() {
      _isVoting = true;
    });

    try {
      final userRef = FirebaseFirestore.instance
          .collection('users')
          .doc(userDocId);
      final movieRef = FirebaseFirestore.instance
          .collection('movies')
          .doc(movieId);

      if (isUnvoting) {
        // 1. Update user document - remove from votedMovies array
        await userRef.set({
          'votedMovies': FieldValue.arrayRemove([movieId]),
          'movieStars': {movieId: FieldValue.delete()},
          'voteSources': {movieId: FieldValue.delete()},
          'voteTimestamps': {movieId: FieldValue.delete()},
        }, SetOptions(merge: true));

        // 2. Decrement movie votes
        await movieRef.update({'votes': FieldValue.increment(-1)});

        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Vote removed')));
        }
      } else {
        // 1. Update user document - add to votedMovies array
        final Map<String, dynamic> updateData = {
          'votedMovies': FieldValue.arrayUnion([movieId]),
          'movieStars': {movieId: stars},
          'voteTimestamps': {movieId: FieldValue.serverTimestamp()},
        };
        if (widget.fromScan) {
          updateData['voteSources'] = {movieId: 'scan'};
        } else {
          updateData['voteSources'] = {movieId: 'normal'};
        }
        await userRef.set(updateData, SetOptions(merge: true));

        // 2. Increment movie votes
        await movieRef.update({'votes': FieldValue.increment(1)});

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Vote cast successfully!')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to update vote: $e')));
      }
    } finally {
      if (mounted) {
        setState(() {
          _isVoting = false;
        });
      }
    }
  }

  String _formatDuration(dynamic value) {
    if (value == null) return "";
    String durationStr = value.toString().toLowerCase();

    // Extract numbers only
    String numbersOnly = durationStr.replaceAll(RegExp(r'[^0-9]'), '');
    if (numbersOnly.isEmpty) return value.toString();

    int? totalMinutes = int.tryParse(numbersOnly);
    if (totalMinutes == null) return value.toString();

    int hours = totalMinutes ~/ 60;
    int minutes = totalMinutes % 60;

    if (hours > 0 && minutes > 0) {
      return "${hours}h ${minutes}m";
    } else if (hours > 0) {
      return "${hours}h";
    } else {
      return "${minutes}m";
    }
  }

  void _shareMovie() {
    final title = widget.movieData['title'] ?? '';
    final director = widget.movieData['director'] ?? '';
    final screening = widget.movieData['screening'] ?? '';

    String shareText =
        'Check out "$title" directed by $director at KASHISH Pride Film Festival 2026!';

    if (screening.isNotEmpty) {
      shareText += '\n\nScreening details: $screening';
    }

    shareText += '\n\nDownload the KASHISH app to see more!';

    Share.share(shareText);
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.movieData['title']?.toString() ?? '';
    final formattedTitle = title;
    // .split(' ')
    // .map((word) {
    //   if (word.isEmpty) return word;
    //   return word[0].toUpperCase() + word.substring(1);
    // })
    // .join(' ');

    final director = widget.movieData['director'] ?? '';
    final duration = widget.movieData['duration'] ?? '';
    final year = widget.movieData['year'] ?? '';
    final country = widget.movieData['country'] ?? '';
    final language = widget.movieData['language'] ?? '';
    final description = widget.movieData['description'] ?? '';
    final screening = widget.movieData['screening'] ?? '';
    final tag = widget.movieData['tag']?.toString().trim() ?? '';
    final letterboxdLink = widget.movieData['letterboxdLink']?.toString().trim() ?? '';

    // Fallback to posterUrl if bannerUrl is missing
    final bannerUrl =
        widget.movieData['bannerUrl'] ?? widget.movieData['posterUrl'];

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
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top Logo
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                    child: Image.asset(
                      AppAssets.imageKashishLogo2,
                      height: 50,
                      fit: BoxFit.contain,
                    ),
                  ),

                  // Back Button & Title Row
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16.0,
                      vertical: 8.0,
                    ),
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: CircleAvatar(
                            radius: 20,
                            backgroundColor: Colors.white.withOpacity(0.08),
                            child: const Icon(
                              Icons.arrow_back,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Text(
                            formattedTitle,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Banner Image with Share Button
                  Stack(
                    children: [
                      Container(
                        width: double.infinity,
                        height: 240,
                        margin: const EdgeInsets.only(top: 8),
                        child: _buildBannerImage(bannerUrl),
                      ),
                      if (tag.isNotEmpty)
                        Positioned(
                          bottom: 16,
                          left: 16,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF6E397B), Color(0xFF3F3B66)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(6),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.3),
                                  blurRadius: 4,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Text(
                              tag.toUpperCase(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                        ),
                      Positioned(
                        bottom: 16,
                        right: 16,
                        child: GestureDetector(
                          onTap: _shareMovie,
                          child: CircleAvatar(
                            radius: 24,
                            backgroundColor: Colors.white.withOpacity(0.2),
                            child: const Icon(
                              Icons.share_outlined,
                              color: Colors.white,
                              size: 22,
                            ),
                          ),
                        ),
                      ),
                      if (letterboxdLink.isNotEmpty)
                        Positioned(
                          top: 16,
                          right: 16,
                          child: GestureDetector(
                            onTap: () async {
                              String urlStr = letterboxdLink;
                              if (!urlStr.startsWith('http://') && !urlStr.startsWith('https://')) {
                                urlStr = 'https://$urlStr';
                              }
                              final uri = Uri.parse(urlStr);
                              try {
                                await launchUrl(uri, mode: LaunchMode.externalApplication);
                              } catch (e) {
                                debugPrint('Could not launch $urlStr: $e');
                              }
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.5),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: const Color(0xFFF0419D), width: 1),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.rate_review_outlined,
                                    color: Color(0xFFF0419D),
                                    size: 16,
                                  ),
                                  SizedBox(width: 6),
                                  Text(
                                    "Review it",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),

                  // Content Section
                  Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Title and Vote Row
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                formattedTitle,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            if (widget.movieData['is_nominated'] == true) ...[
                              const SizedBox(width: 12),
                              StreamBuilder<QuerySnapshot>(
                                stream: FirebaseFirestore.instance
                                    .collection('users')
                                    .where('uid', isEqualTo: uid)
                                    .snapshots(),
                                builder: (context, snapshot) {
                                  if (!snapshot.hasData ||
                                      snapshot.data!.docs.isEmpty) {
                                    return const SizedBox();
                                  }

                                  final userDoc = snapshot.data!.docs.first;
                                  final userData =
                                      userDoc.data() as Map<String, dynamic>;
                                  final votedMovies = List<String>.from(
                                    userData['votedMovies'] ?? [],
                                  );
                                  final movieStarsMap =
                                      userData['movieStars']
                                          as Map<String, dynamic>? ??
                                      {};
                                  final hasVoted = votedMovies.contains(
                                    widget.movieData['id'],
                                  );
                                  final votedStars =
                                      movieStarsMap[widget.movieData['id']] ??
                                      5;

                                  if (hasVoted) {
                                    return GestureDetector(
                                      onTap: null,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 16,
                                          vertical: 10,
                                        ),
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                          gradient: const LinearGradient(
                                            colors: [
                                              Color(0xFFF0419D),
                                              Color(0xFF4C75F2),
                                            ],
                                            begin: Alignment.topLeft,
                                            end: Alignment.bottomRight,
                                          ),
                                        ),
                                        child: _isVoting
                                            ? const SizedBox(
                                                width: 20,
                                                height: 20,
                                                child:
                                                    CircularProgressIndicator(
                                                      strokeWidth: 2,
                                                      color: Colors.white,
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
                                                        Icon(Icons.favorite_border, size: 16),
                                                        SizedBox(width: 8),
                                                        Text("Vote This Film", style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                                                      ],
                                                    ),
                                                  ),
                                                  Text(
                                                    "Voted",
                                                    style: TextStyle(
                                                      color: Colors.white,
                                                      fontWeight: FontWeight.bold,
                                                      fontSize: 14,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                      ),
                                    );
                                  } else {
                                    if (!widget.fromScan) {
                                      return const SizedBox.shrink();
                                    }
                                    return GestureDetector(
                                      onTap: _isVoting
                                          ? null
                                          : () => VoteDialog.show(
                                              context,
                                              onVoteConfirmed: (stars) =>
                                                  _toggleVote(
                                                    userDoc.id,
                                                    false,
                                                    stars: stars,
                                                  ),
                                            ),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 16,
                                          vertical: 10,
                                        ),
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                          border: Border.all(
                                            color: const Color(0xFFF0419D),
                                            width: 1.5,
                                          ),
                                        ),
                                        child: _isVoting
                                            ? const SizedBox(
                                                width: 20,
                                                height: 20,
                                                child:
                                                    CircularProgressIndicator(
                                                      strokeWidth: 2,
                                                      color: Color(0xFFF0419D),
                                                    ),
                                              )
                                            : const Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Icon(
                                                    Icons.favorite_border,
                                                    color: Color(0xFFF0419D),
                                                    size: 16,
                                                  ),
                                                  SizedBox(width: 8),
                                                  Text(
                                                    "Vote This Film",
                                                    style: TextStyle(
                                                      color: Color(0xFFF0419D),
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      fontSize: 14,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                      ),
                                    );
                                  }
                                },
                              ),
                            ],
                          ],
                        ),

                        const SizedBox(height: 4),

                        // Director
                        Text(
                          'Director - $director',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.8),
                            fontSize: 15,
                            fontStyle: FontStyle.italic,
                          ),
                        ),

                        const SizedBox(height: 24),

                        // Badges Row (One Line)
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              _buildBadge(
                                Icons.access_time,
                                _formatDuration(duration),
                                const Color(0xFF6E397B),
                                const Color(0xFF3F3B66),
                              ),
                              const SizedBox(width: 10),
                              _buildBadge(
                                Icons.calendar_today_outlined,
                                year,
                                const Color(0xFF8C5549),
                                const Color(0xFF5A3C3E),
                              ),
                              const SizedBox(width: 10),
                              _buildBadge(
                                Icons.language,
                                country,
                                const Color(0xFF426B88),
                                const Color(0xFF2C4A63),
                              ),
                              const SizedBox(width: 10),
                              _buildBadge(
                                Icons.translate,
                                language,
                                const Color(0xFF6A4790),
                                const Color(0xFF402E5C),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 24),

                        // Synopsis
                        Text(
                          description,
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.85),
                            fontSize: 15,
                            height: 1.6,
                          ),
                        ),

                        const SizedBox(height: 32),

                        // Screening Details Card
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            vertical: 16,
                            horizontal: 20,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1E1428),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: const Color(0xFFF0419D).withOpacity(0.3),
                              width: 1,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.2),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Center(
                            child: Text(
                              'Screening - $screening',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBadge(
    IconData icon,
    String text,
    Color gradStart,
    Color gradEnd,
  ) {
    if (text.isEmpty) return const SizedBox();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(6),
        gradient: LinearGradient(
          colors: [gradStart, gradEnd],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white.withOpacity(0.9), size: 14),
          const SizedBox(width: 6),
          Text(
            text,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBannerImage(dynamic bannerUrl) {
    if (bannerUrl == null || bannerUrl.toString().trim().isEmpty) {
      return Container(
        color: const Color(0xFF2A2136),
        child: const Center(
          child: Icon(
            Icons.movie_creation_outlined,
            color: Colors.white54,
            size: 48,
          ),
        ),
      );
    }

    String url = bannerUrl.toString().trim();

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
              placeholder: (context, url) => Container(
                color: const Color(0xFF2A2136),
                child: const Center(
                  child: SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Color(0xFFF0419D),
                    ),
                  ),
                ),
              ),
              errorWidget: (context, url, error) => Container(
                color: const Color(0xFF2A2136),
                child: const Center(
                  child: Icon(
                    Icons.broken_image_outlined,
                    color: Colors.white54,
                    size: 48,
                  ),
                ),
              ),
            );
          } else if (snapshot.hasError) {
            return Container(
              color: const Color(0xFF2A2136),
              child: const Center(
                child: Icon(
                  Icons.broken_image_outlined,
                  color: Colors.white54,
                  size: 48,
                ),
              ),
            );
          }
          return Container(
            color: const Color(0xFF2A2136),
            child: const Center(
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Color(0xFFF0419D),
                ),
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
      placeholder: (context, url) => Container(
        color: const Color(0xFF2A2136),
        child: const Center(
          child: SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: Color(0xFFF0419D),
            ),
          ),
        ),
      ),
      errorWidget: (context, url, error) => Container(
        color: const Color(0xFF2A2136),
        child: const Center(
          child: Icon(
            Icons.broken_image_outlined,
            color: Colors.white54,
            size: 48,
          ),
        ),
      ),
    );
  }
}
