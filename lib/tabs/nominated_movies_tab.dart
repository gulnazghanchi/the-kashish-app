import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_svg/svg.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../constant/app_assets.dart';
import '../movie_detail_screen.dart';
import '../category_detail_screen.dart';
import '../widgets/vote_dialog.dart';
import '../qr_scanner_screen.dart';
import '../faq_screen.dart';

class NominatedMoviesTab extends StatefulWidget {
  const NominatedMoviesTab({super.key});

  @override
  State<NominatedMoviesTab> createState() => _NominatedMoviesTabState();
}

class _NominatedMoviesTabState extends State<NominatedMoviesTab> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final uid = user?.uid ?? '';

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Background Image
          Positioned.fill(
            child: Image.asset(AppAssets.otherBackground, fit: BoxFit.cover),
          ),
          SafeArea(
            bottom: false,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 16,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Image.asset(
                          AppAssets.imageKashishLogo2,
                          height: 50,
                          fit: BoxFit.contain,
                        ),
                        GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const QrScannerScreen(),
                              ),
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.1),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.qr_code_scanner,
                              color: Colors.white,
                              size: 24,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Page Title
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 24),
                    child: Text(
                      'FIRST FEATURE \nAUDIENCE AWARD',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),

                  // Search Bar
                  Container(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 20,
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2D263B), // Dark input background
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: TextField(
                      controller: _searchController,
                      style: const TextStyle(color: Colors.white),
                      onChanged: (value) {
                        setState(() {
                          _searchQuery = value.trim().toLowerCase();
                        });
                      },
                      decoration: InputDecoration(
                        icon: Icon(
                          Icons.search,
                          color: Colors.white.withOpacity(0.6),
                        ),
                        hintText: "Search by movie name or director name",
                        hintStyle: TextStyle(
                          color: Colors.white.withOpacity(0.6),
                          fontSize: 14,
                        ),
                        border: InputBorder.none,
                        suffixIcon: _searchQuery.isNotEmpty
                            ? IconButton(
                                icon: Icon(
                                  Icons.close,
                                  color: Colors.white.withOpacity(0.6),
                                  size: 18,
                                ),
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() {
                                    _searchQuery = "";
                                  });
                                },
                              )
                            : null,
                      ),
                    ),
                  ),

                  // FAQ Banner
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const FaqScreen()),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                        decoration: BoxDecoration(
                          image: DecorationImage(
                            image: AssetImage(AppAssets.otherBackground),
                            fit: BoxFit.cover,
                          ),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: const Color(0xFF9C4181),
                            width: 0.5,
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFF9C4181),
                                    Color(0xFF4C3073),
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.help_outline,
                                color: Colors.white,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Frequently Asked Questions (FAQ)',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Learn more about the Audience Award',
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(0.6),
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              Icons.chevron_right,
                              color: Colors.white.withOpacity(0.6),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Conditional Content
                  _searchQuery.isNotEmpty
                      ? _buildSearchResults(_searchQuery, uid)
                      : StreamBuilder<QuerySnapshot>(
                          stream: FirebaseFirestore.instance
                              .collection('category')
                              .orderBy('order')
                              .snapshots(),
                          builder: (context, categorySnapshot) {
                            if (categorySnapshot.connectionState ==
                                ConnectionState.waiting) {
                              return const Center(
                                child: Padding(
                                  padding: EdgeInsets.all(32.0),
                                  child: CircularProgressIndicator(
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      Color(0xFFF0419D),
                                    ),
                                  ),
                                ),
                              );
                            }

                            if (!categorySnapshot.hasData ||
                                categorySnapshot.data!.docs.isEmpty) {
                              return const SizedBox();
                            }

                            final categories = categorySnapshot.data!.docs;

                            return Column(
                              children: categories.map((catDoc) {
                                final catData =
                                    catDoc.data() as Map<String, dynamic>;
                                final catName =
                                    catData['name'] ??
                                    catData['title'] ??
                                    'Category';
                                return _buildDynamicCategory(
                                  catDoc.id,
                                  catName.toString(),
                                  uid,
                                  catData,
                                );
                              }).toList(),
                            );
                          },
                        ),

                  const SizedBox(height: 100), // Spacing for bottom nav bar
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchResults(String query, String uid) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('movies').snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(32.0),
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFF0419D)),
              ),
            ),
          );
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return _buildNoResults();
        }

        final filteredMovies = snapshot.data!.docs.where((doc) {
          final data = doc.data() as Map<String, dynamic>;

          // CRITICAL: Filter to only show nominated movies
          final isNominated = data['is_nominated'] == true;
          if (!isNominated) return false;

          final title = (data['title'] ?? '').toString().toLowerCase();
          final director = (data['director'] ?? '').toString().toLowerCase();

          return title.contains(query) || director.contains(query);
        }).toList();

        filteredMovies.sort((a, b) {
          final aData = a.data() as Map<String, dynamic>;
          final bData = b.data() as Map<String, dynamic>;
          final aTitle = (aData['title'] ?? '').toString().toLowerCase();
          final bTitle = (bData['title'] ?? '').toString().toLowerCase();
          return aTitle.compareTo(bTitle);
        });

        if (filteredMovies.isEmpty) {
          return _buildNoResults();
        }

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Search Results (${filteredMovies.length})',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 16),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: EdgeInsets.zero,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  childAspectRatio: 0.5,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 24,
                ),
                itemCount: filteredMovies.length,
                itemBuilder: (context, index) {
                  final movieData =
                      filteredMovies[index].data() as Map<String, dynamic>;
                  return NominatedMovieItem(
                    movieData: movieData,
                    movieId: filteredMovies[index].id,
                    uid: uid,
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildNoResults() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 60),
        child: Column(
          children: [
            Icon(
              Icons.search_off_rounded,
              size: 64,
              color: Colors.white.withOpacity(0.2),
            ),
            const SizedBox(height: 16),
            Text(
              "No nominated movies found",
              style: TextStyle(
                color: Colors.white.withOpacity(0.4),
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHighestVotedCategory() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Highest Voted Movies',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              Icon(
                Icons.arrow_forward_ios,
                size: 14,
                color: Colors.white.withOpacity(0.8),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 180,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: 3,
            itemBuilder: (context, index) {
              return Container(
                width: 280,
                margin: const EdgeInsets.symmetric(horizontal: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFF4A3464),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Stack(
                  children: [
                    Center(
                      child: Icon(
                        Icons.movie_creation_outlined,
                        size: 60,
                        color: Colors.white.withOpacity(0.2),
                      ),
                    ),
                    Positioned(
                      bottom: 16,
                      left: 16,
                      child: Text(
                        index == 0 ? 'DHURANDHAR' : 'FEATURE FILM ${index + 1}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 16),
        // Dots indicator
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(4, (index) {
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: index == 1
                    ? const Color(0xFFF0419D)
                    : Colors.white.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
            );
          }),
        ),
        const SizedBox(height: 32),
      ],
    );
  }

  Widget _buildDynamicCategory(
    String categoryId,
    String categoryName,
    String uid,
    Map<String, dynamic> categoryData,
  ) {
    // Format categoryName to Title Case
    final rawTitle = categoryName.replaceAll('\\n', '\n');
    final title = rawTitle
        .split('\n')
        .map((line) {
          return line
              .split(' ')
              .map((word) {
                if (word.isEmpty) return word;
                return word[0].toUpperCase() + word.substring(1);
              })
              .join(' ');
        })
        .join('\n');

    return StreamBuilder<QuerySnapshot>(
      // Listen to all movies and filter in memory to avoid needing complex Firestore composite indexes
      stream: FirebaseFirestore.instance.collection('movies').snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox();

        final allMovies = snapshot.data!.docs;
        final movies = allMovies.where((doc) {
          final data = doc.data() as Map<String, dynamic>;

          // CRITICAL: Filter to only show nominated movies
          final isNominated = data['is_nominated'] == true;
          if (!isNominated) return false;

          final mCatId = data['categoryId'];
          final mCatName = data['category'];

          final cleanCatName = categoryName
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
              (cleanMCatName != null && cleanMCatName == cleanCatName);
        }).toList();

        movies.sort((a, b) {
          final aData = a.data() as Map<String, dynamic>;
          final bData = b.data() as Map<String, dynamic>;
          final aTitle = (aData['title'] ?? '').toString().toLowerCase();
          final bTitle = (bData['title'] ?? '').toString().toLowerCase();
          return aTitle.compareTo(bTitle);
        });

        // If no nominated movies exist for this category, hide the category row entirely
        if (movies.isEmpty) return const SizedBox();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => CategoryDetailScreen(
                      categoryId: categoryId,
                      categoryData: categoryData,
                    ),
                  ),
                );
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24.0,
                  vertical: 8.0,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: EdgeInsets.zero,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  childAspectRatio: 0.5,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 24,
                ),
                itemCount: movies.length,
                itemBuilder: (context, index) {
                  final movieData =
                      movies[index].data() as Map<String, dynamic>;
                  return NominatedMovieItem(
                    movieData: movieData,
                    movieId: movies[index].id,
                    uid: uid,
                  );
                },
              ),
            ),
            const SizedBox(height: 24),
          ],
        );
      },
    );
  }
}

class NominatedMovieItem extends StatefulWidget {
  final Map<String, dynamic> movieData;
  final String movieId;
  final String uid;
  final double? width;
  final EdgeInsetsGeometry? margin;

  const NominatedMovieItem({
    super.key,
    required this.movieData,
    required this.movieId,
    required this.uid,
    this.width,
    this.margin,
  });

  @override
  State<NominatedMovieItem> createState() => _NominatedMovieItemState();
}

class _NominatedMovieItemState extends State<NominatedMovieItem> {
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _precacheImages();
  }

  Future<void> _precacheImages() async {
    try {
      final posterUrl = widget.movieData['posterUrl'];
      final bannerUrl = widget.movieData['bannerUrl'] ?? posterUrl;

      if (posterUrl != null) {
        await _precacheSingleImage(posterUrl);
      }
      if (bannerUrl != null && bannerUrl != posterUrl) {
        await _precacheSingleImage(bannerUrl);
      }
    } catch (e) {
      // Silent error for precaching
    }
  }

  Future<void> _precacheSingleImage(dynamic url) async {
    if (url == null || url.toString().isEmpty) return;
    String finalUrl = url.toString().trim();

    try {
      if (finalUrl.startsWith('gs://')) {
        finalUrl = await FirebaseStorage.instance
            .refFromURL(finalUrl)
            .getDownloadURL();
      }

      if (mounted) {
        precacheImage(CachedNetworkImageProvider(finalUrl), context);
      }
    } catch (e) {
      // Silent error
    }
  }

  String _formatDuration(dynamic value) {
    if (value == null) return "";
    String durationStr = value.toString().toLowerCase();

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

  Future<void> _toggleVote(
    BuildContext context,
    String userDocId,
    String movieId,
    bool isUnvoting, {
    int stars = 5,
  }) async {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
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
          'movieStars': {movieId: stars},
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
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final movieTitle = widget.movieData['title']?.toString() ?? '';
    final duration = widget.movieData['duration'] ?? '120 MIN';
    final posterUrl = widget.movieData['posterUrl'];

    return GestureDetector(
      onTap: () {
        final movieDataWithId = Map<String, dynamic>.from(widget.movieData);
        movieDataWithId['id'] = widget.movieId;
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => MovieDetailScreen(movieData: movieDataWithId),
          ),
        );
      },
      child: Container(
        width: widget.width,
        margin: widget.margin,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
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
                        color: const Color(0xFF322A45),
                        width: double.infinity,
                        height: double.infinity,
                        child: _buildMoviePoster(posterUrl),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              movieTitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: Colors.white,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _formatDuration(duration),
              style: TextStyle(
                fontSize: 13,
                color: Colors.white.withOpacity(0.6),
              ),
            ),
            const SizedBox(height: 12),
            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('users')
                  .where('uid', isEqualTo: widget.uid)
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
                final hasVoted = votedMovies.contains(widget.movieId);
                final votedStars = movieStarsMap[widget.movieId] ?? 5;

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
                      child: _isLoading
                          ? const Center(
                              child: SizedBox(
                                width: 14,
                                height: 14,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              ),
                            )
                          : FittedBox(
                              fit: BoxFit.scaleDown,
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
                    ),
                  );
                } else {
                  return const SizedBox.shrink();
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
