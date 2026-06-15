import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../constant/app_assets.dart';
import '../movie_detail_screen.dart';
import '../category_detail_screen.dart';
import '../qr_scanner_screen.dart';

class MoviesTab extends StatefulWidget {
  final bool showOnlyNominated;

  const MoviesTab({super.key, this.showOnlyNominated = false});

  @override
  State<MoviesTab> createState() => _MoviesTabState();
}

class _MoviesTabState extends State<MoviesTab> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";

  @override
  void initState() {
    super.initState();
    _precacheAllMovies();
  }

  Future<void> _precacheAllMovies() async {
    try {
      final snapshot = await FirebaseFirestore.instance.collection('movies').get();
      for (var doc in snapshot.docs) {
        final data = doc.data();
        final posterUrl = data['posterUrl'];
        final bannerUrl = data['bannerUrl'];
        
        if (posterUrl != null) {
          _precacheSingleImage(posterUrl);
        }
        if (bannerUrl != null && bannerUrl != posterUrl) {
          _precacheSingleImage(bannerUrl);
        }
      }
    } catch (e) {
      debugPrint('Error precaching all movies: $e');
    }
  }

  Future<void> _precacheSingleImage(dynamic url) async {
    if (url == null || url.toString().trim().isEmpty) return;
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

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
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

  @override
  Widget build(BuildContext context) {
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
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Text(
                      widget.showOnlyNominated
                          ? 'Nominated Movies'
                          : 'Discover Movies',
                      style: const TextStyle(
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

                  // Conditional Content
                  _searchQuery.isNotEmpty
                      ? _buildSearchResults(_searchQuery)
                      : Column(
                          children: [
                            // Feature Films Carousel
                            const MovieFeaturedCarousel(),

                            // Dynamic Categories from Firestore
                            StreamBuilder<QuerySnapshot>(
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
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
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
                                    final catName = catData['name'];
                                    return _buildDynamicCategory(
                                      catDoc.id,
                                      catName.toString(),
                                      catData,
                                    );
                                  }).toList(),
                                );
                              },
                            ),
                          ],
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

  Widget _buildSearchResults(String query) {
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
          final title = (data['title'] ?? '').toString().toLowerCase();
          final director = (data['director'] ?? '').toString().toLowerCase();
          final isNominated = data['is_nominated'] ?? false;

          // Apply search filter
          final matchesQuery =
              title.contains(query) || director.contains(query);

          // Apply showOnlyNominated filter if active
          if (widget.showOnlyNominated) {
            return matchesQuery && isNominated;
          }

          return matchesQuery;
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
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.65,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 24,
                ),
                itemCount: filteredMovies.length,
                itemBuilder: (context, index) {
                  final movieData =
                      filteredMovies[index].data() as Map<String, dynamic>;
                  return MovieItem(
                    movieData: movieData,
                    movieId: filteredMovies[index].id,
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
              "No movies found",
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

  Widget _buildDynamicCategory(
    String categoryId,
    String categoryName,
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
                    Icon(
                      Icons.arrow_forward_ios,
                      size: 14,
                      color: Colors.white.withOpacity(0.8),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(
              height: 200,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: movies.length,
                itemBuilder: (context, index) {
                  final movieData =
                      movies[index].data() as Map<String, dynamic>;
                  return MovieItem(
                    movieData: movieData,
                    movieId: movies[index].id,
                    width: 120,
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
          size: 30,
        ),
      ),
    );
  }
}

class MovieFeaturedCarousel extends StatefulWidget {
  const MovieFeaturedCarousel({super.key});

  @override
  State<MovieFeaturedCarousel> createState() => _MovieFeaturedCarouselState();
}

class _MovieFeaturedCarouselState extends State<MovieFeaturedCarousel> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('movies')
          .where('is_featured', isEqualTo: true)
          .limit(10)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const SizedBox();
        }

        final featuredMovies = snapshot.data!.docs;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 24.0,
                vertical: 8.0,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Featured Movies',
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
              height: 200,
              child: PageView.builder(
                itemCount: featuredMovies.length,
                onPageChanged: (index) {
                  setState(() {
                    _currentIndex = index;
                  });
                },
                itemBuilder: (context, index) {
                  final movieData =
                      featuredMovies[index].data() as Map<String, dynamic>;
                  return MovieItem(
                    movieData: movieData,
                    movieId: featuredMovies[index].id,
                    isCarousel: true,
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            if (featuredMovies.length > 1)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(featuredMovies.length, (index) {
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: _currentIndex == index ? 24 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: _currentIndex == index
                          ? const Color(0xFFF0419D)
                          : Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  );
                }),
              ),
            const SizedBox(height: 32),
          ],
        );
      },
    );
  }
}

class MovieItem extends StatefulWidget {
  final Map<String, dynamic> movieData;
  final String movieId;
  final double? width;
  final bool isCarousel;

  const MovieItem({
    super.key,
    required this.movieData,
    required this.movieId,
    this.width,
    this.isCarousel = false,
  });

  @override
  State<MovieItem> createState() => _MovieItemState();
}

class _MovieItemState extends State<MovieItem> {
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
          size: 30,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final movieTitle = widget.movieData['title']?.toString() ?? '';
    final duration = widget.movieData['duration'] ?? '';
    final posterUrl = widget.movieData['posterUrl'];
    final bannerUrl = widget.movieData['bannerUrl'];
    final tag = widget.movieData['tag']?.toString().trim() ?? '';

    if (widget.isCarousel) {
      return GestureDetector(
        onTap: () {
          final movieDataWithId = Map<String, dynamic>.from(widget.movieData);
          movieDataWithId['id'] = widget.movieId;
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  MovieDetailScreen(movieData: movieDataWithId),
            ),
          );
        },
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: const Color(0xFF4A3464),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: SizedBox(
                  width: double.infinity,
                  height: double.infinity,
                  child: _buildMoviePoster(bannerUrl ?? posterUrl),
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Colors.black.withOpacity(0.6)],
                  ),
                ),
              ),
              Positioned(
                bottom: 16,
                left: 16,
                right: 16,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (movieTitle.contains('(')) ...[
                      Text(
                        movieTitle.substring(0, movieTitle.indexOf('(')).trim(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.2,
                        ),
                      ),
                      Text(
                        movieTitle.substring(movieTitle.indexOf('(')).trim(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ] else ...[
                      Text(
                        movieTitle,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ],
                    if (tag.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF6E397B), Color(0xFF3F3B66)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          tag.toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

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
        margin: widget.width != null
            ? const EdgeInsets.symmetric(horizontal: 6)
            : null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  color: const Color(0xFF322A45),
                  width: double.infinity,
                  height: double.infinity,
                  child: _buildMoviePoster(posterUrl),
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
          ],
        ),
      ),
    );
  }
}
