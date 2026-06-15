import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_svg/svg.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'constant/app_assets.dart';
import 'movie_detail_screen.dart';
import 'widgets/vote_dialog.dart';

class CategoryDetailScreen extends StatelessWidget { 
  final String categoryId;
  final Map<String, dynamic> categoryData;

  const CategoryDetailScreen({
    super.key,
    required this.categoryId,
    required this.categoryData,
  });

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final uid = user?.uid ?? '';

    final rawName = categoryData['name'] ?? categoryData['title'] ?? 'Category';
    final categoryName = rawName.toString().replaceAll('\\n', '\n');
    final formattedTitle = categoryName
        .split('\n')
        .map((line) {
          return line
              .split(' ')
              .map((word) {
                if (word.isEmpty) return word;
                return word[0].toUpperCase() + word.substring(1).toLowerCase();
              })
              .join(' ');
        })
        .join(' ');

    final description =
        categoryData['description'] ??
        'Explore the best full-length films that tell compelling stories through fictional or dramatized narratives in this category.';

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
                // Top Logo
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 20, 8),
                  child: Row(
                    children: [
                      Image.asset(
                        AppAssets.imageKashishLogo2,
                        height: 50,
                        fit: BoxFit.contain,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),
                // Main Content StreamBuilder to get movie count
                Expanded(
                  child: StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('movies')
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting &&
                          !snapshot.hasData) {
                        return const Center(
                          child: CircularProgressIndicator(
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Color(0xFFF0419D),
                            ),
                          ),
                        );
                      }

                      final allMovies = snapshot.hasData
                          ? snapshot.data!.docs
                          : [];
                      final categoryMovies = allMovies.where((doc) {
                        final data = doc.data() as Map<String, dynamic>;
                        final mCatId = data['categoryId'];
                        final mCatName = data['category'];

                        final cleanCatName = rawName
                            .toString()
                            .toLowerCase()
                            .replaceAll('\\n', ' ')
                            .replaceAll('\n', ' ');
                        final cleanMCatName = mCatName
                            ?.toString()
                            .toLowerCase()
                            .replaceAll('\\n', ' ')
                            .replaceAll('\n', ' ');

                        return mCatId == categoryId ||
                            mCatName == categoryId ||
                            (cleanMCatName != null &&
                                cleanMCatName == cleanCatName);
                      }).toList();

                      categoryMovies.sort((a, b) {
                        final aData = a.data() as Map<String, dynamic>;
                        final bData = b.data() as Map<String, dynamic>;
                        final aTitle = (aData['title'] ?? '')
                            .toString()
                            .toLowerCase();
                        final bTitle = (bData['title'] ?? '')
                            .toString()
                            .toLowerCase();
                        return aTitle.compareTo(bTitle);
                      });

                      return CustomScrollView(
                        slivers: [
                          // Header & Description
                          SliverToBoxAdapter(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Title Row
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
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              formattedTitle,
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 20,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              '${categoryMovies.length} films available',
                                              style: TextStyle(
                                                color: Colors.white.withOpacity(
                                                  0.6,
                                                ),
                                                fontSize: 13,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                // const SizedBox(height: 8),
                                // Divider(
                                //   color: Colors.white.withOpacity(0.05),
                                //   thickness: 1,
                                // ),
                                // const SizedBox(height: 16),

                                // Description Section
                                // Padding(
                                //   padding: const EdgeInsets.symmetric(
                                //     horizontal: 24.0,
                                //   ),
                                //   child: Column(
                                //     crossAxisAlignment:
                                //         CrossAxisAlignment.start,
                                //     children: [
                                //       Text(
                                //         'What is $formattedTitle?',
                                //         style: const TextStyle(
                                //           color: Colors.white,
                                //           fontSize: 18,
                                //           fontWeight: FontWeight.bold,
                                //         ),
                                //       ),
                                //       const SizedBox(height: 12),
                                //       Text(
                                //         description,
                                //         style: TextStyle(
                                //           color: Colors.white.withOpacity(0.8),
                                //           fontSize: 14,
                                //           height: 1.5,
                                //         ),
                                //       ),
                                //     ],
                                //   ),
                                // ),
                                const SizedBox(height: 24),
                              ],
                            ),
                          ),

                          // Grid of Movies
                          SliverPadding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24.0,
                              vertical: 8.0,
                            ),
                            sliver: categoryMovies.isEmpty
                                ? SliverToBoxAdapter(
                                    child: Center(
                                      child: Padding(
                                        padding: const EdgeInsets.all(32.0),
                                        child: Text(
                                          'No movies found in this category.',
                                          style: TextStyle(
                                            color: Colors.white.withOpacity(
                                              0.5,
                                            ),
                                            fontStyle: FontStyle.italic,
                                          ),
                                        ),
                                      ),
                                    ),
                                  )
                                : SliverGrid(
                                    gridDelegate:
                                        const SliverGridDelegateWithFixedCrossAxisCount(
                                          crossAxisCount: 3,
                                          childAspectRatio: 0.55,
                                          crossAxisSpacing: 16,
                                          mainAxisSpacing: 24,
                                        ),
                                    delegate: SliverChildBuilderDelegate((
                                      context,
                                      index,
                                    ) {
                                      final doc = categoryMovies[index];
                                      final movieData =
                                          doc.data() as Map<String, dynamic>;
                                      final movieDataWithId =
                                          Map<String, dynamic>.from(movieData);
                                      movieDataWithId['id'] = doc.id;
                                      return _buildMovieGridItem(
                                        context,
                                        movieDataWithId,
                                        uid,
                                      );
                                    }, childCount: categoryMovies.length),
                                  ),
                          ),

                          const SliverToBoxAdapter(child: SizedBox(height: 40)),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMovieGridItem(
    BuildContext context,
    Map<String, dynamic> movieData,
    String uid,
  ) {
    final movieTitle = movieData['title']?.toString() ?? 'Unknown';
    // Format Title
    final formattedTitle = movieTitle;
    // .split(' ')
    // .map((word) {
    //   if (word.isEmpty) return word;
    //   return word[0].toUpperCase() + word.substring(1);
    // })
    // .join(' ');

    final duration = movieData['duration'] ?? '2h 30m';
    final posterUrl = movieData['posterUrl'];
    final votes = movieData['votes'] ?? 0;
    final isNominated = movieData['is_nominated'] == true;

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => MovieDetailScreen(movieData: movieData),
          ),
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Poster Image
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFF322A45),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: double.infinity,
                      height: double.infinity,
                      color: const Color(0xFF322A45),
                      child: _buildMoviePoster(posterUrl),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Title
          Text(
            formattedTitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: Colors.white,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 4),

          // Duration
          Text(
            _formatDuration(duration),
            style: TextStyle(
              fontSize: 13,
              color: Colors.white.withOpacity(0.6),
            ),
          ),
          if (isNominated) const SizedBox(height: 12),

          // Action Area
          if (isNominated)
            SizedBox(
              height: 32,
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('users')
                    .where('uid', isEqualTo: uid)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return _buildStaticVoteButton();
                  }

                  final userDoc = snapshot.data!.docs.first;
                  final userData = userDoc.data() as Map<String, dynamic>;
                  final votedMovies = List<String>.from(
                    userData['votedMovies'] ?? [],
                  );
                  final movieStarsMap =
                      userData['movieStars'] as Map<String, dynamic>? ?? {};
                  final hasVoted = votedMovies.contains(movieData['id']);
                  final votedStars = movieStarsMap[movieData['id']] ?? 5;

                  if (hasVoted) {
                    return GestureDetector(
                      onTap: null,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          gradient: const LinearGradient(
                            colors: [Color(0xFFF0419D), Color(0xFF4C75F2)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                        ),
                        child: const Stack(
                          alignment: Alignment.center,
                          children: [
                            Opacity(
                              opacity: 0.0,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.favorite_border, size: 12),
                                  SizedBox(width: 4),
                                  Text("Vote This Film", style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                                ],
                              ),
                            ),
                            Text(
                              "Voted",
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  } else {
                    return const SizedBox.shrink();
                  }
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildStaticVoteButton() {
    return SizedBox(
      width: double.infinity,
      height: 28,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white.withOpacity(0.1),
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
          padding: EdgeInsets.zero,
        ),
        onPressed: null,
        child: const Text(
          "Vote Now",
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 11),
        ),
      ),
    );
  }

  Future<void> _handleVote(
    BuildContext context,
    String userDocId,
    String movieId, {
    int stars = 5,
  }) async {
    try {
      final userRef = FirebaseFirestore.instance
          .collection('users')
          .doc(userDocId);
      final movieRef = FirebaseFirestore.instance
          .collection('movies')
          .doc(movieId);

      await userRef.set({
        'votedMovies': FieldValue.arrayUnion([movieId]),
        'movieStars': {movieId: stars},
      }, SetOptions(merge: true));

      await movieRef.update({'votes': FieldValue.increment(1)});

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Vote cast successfully!')));
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to vote: $e')));
    }
  }

  Widget _buildMoviePoster(dynamic posterUrl) {
    if (posterUrl == null || posterUrl.toString().trim().isEmpty) {
      return const Center(
        child: Icon(
          Icons.movie_creation_outlined,
          color: Colors.white24,
          size: 32,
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
                  width: 16,
                  height: 16,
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
          } else if (snapshot.hasError) {
            return const Center(
              child: Icon(
                Icons.broken_image_outlined,
                color: Colors.white24,
                size: 30,
              ),
            );
          }
          return const Center(
            child: SizedBox(
              width: 16,
              height: 16,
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
          width: 16,
          height: 16,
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
          size: 32,
        ),
      ),
    );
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
}
