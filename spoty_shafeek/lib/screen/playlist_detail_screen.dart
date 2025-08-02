import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';

class PlaylistDetailScreen extends StatefulWidget {
  final String playlistName;
  final String imageUrl;

  const PlaylistDetailScreen({
    super.key,
    required this.playlistName,
    required this.imageUrl,
  });

  @override
  State<PlaylistDetailScreen> createState() => _PlaylistDetailScreenState();
}

class _PlaylistDetailScreenState extends State<PlaylistDetailScreen>
    with TickerProviderStateMixin {
  final AudioPlayer _audioPlayer = AudioPlayer();
  int? _currentIndex;

  // List of songs with online URLs
  final List<Map<String, String>> songs = const [
    {
      "title": "Crazy Love",
      "artist": "Aaron Neville",
      "url": "https://ia800806.us.archive.org/16/items/Mp3Playlist_555/AaronNeville-CrazyLove.mp3"
    },
    {
      "title": "hes a Pirate",
      "artist": "hans Zimmer",
      "url": "https://ia801708.us.archive.org/7/items/tvtunes_13046/Pirates%20of%20the%20Caribbean%20-%20Hes%20a%20Pirate.mp3"
    },
    {
      "title": "molotoff",
      "artist": "mario pablo",
      "url": "https://ia902804.us.archive.org/29/items/marwanpabloxmolotoffreeofficialmusicvideo/MARWAN%20PABLO%20x%20MOLOTOF%20-%20FREE%20%28Official%20Music%20Video%29%20%28%D9%85%D8%B1%D9%88%D8%A7%D9%86%20%D8%A8%D8%A7%D8%A8%D9%84%D9%88%20%D9%88%20%D9%85%D9%88%D9%84%D9%88%D8%AA%D9%88%D9%81%20-%20%D9%81%D8%B1%D9%8A%20%28%D8%A7%D9%84%D9%81%D9%8A%D8%AF%D9%8A%D9%88%20%D8%A7%D9%84%D8%B1.mp3"
    },
    {
      "title": "Afaret Asfalt",
      "artist": "wegz",
      "url": "https://ia601409.us.archive.org/29/items/y-2mate.com-wegz-3afareet-el-asphalt-audio/y2mate.com%20-%20Wegz%20%203afareet%20El%20Asphalt%20Audio%20%20%D9%88%D9%8A%D8%AC%D8%B2%20%20%D8%B9%D9%81%D8%A7%D8%B1%D9%8A%D8%AA%20%D8%A7%D9%84%D8%A3%D8%B3%D9%81%D9%84%D8%AA.mp3"
    },
    {
      "title": "Good 4 U",
      "artist": "Olivia Rodrigo",
      "url": "https://ia801304.us.archive.org/15/items/TrendingMusic2023/Trending%20Music%202023%20-%2005%20Olivia%20Rodrigo%20-%20Good%204%20U.mp3"
    },
    {
      "title": "Montero",
      "artist": "Lil Nas X",
      "url": "https://ia801304.us.archive.org/15/items/TrendingMusic2023/Trending%20Music%202023%20-%2006%20Lil%20Nas%20X%20-%20Montero.mp3"
    },
    {
      "title": "Watermelon Sugar",
      "artist": "Harry Styles",
      "url": "https://ia801304.us.archive.org/15/items/TrendingMusic2023/Trending%20Music%202023%20-%2007%20Harry%20Styles%20-%20Watermelon%20Sugar.mp3"
    },
    {
      "title": "Stay",
      "artist": "Kid LAROI & Justin Bieber",
      "url": "https://ia801304.us.archive.org/15/items/TrendingMusic2023/Trending%20Music%202023%20-%2008%20The%20Kid%20LAROI%2C%20Justin%20Bieber%20-%20Stay.mp3"
    },
    {
      "title": "Drivers License",
      "artist": "Olivia Rodrigo",
      "url": "https://ia801304.us.archive.org/15/items/TrendingMusic2023/Trending%20Music%202023%20-%2009%20Olivia%20Rodrigo%20-%20Drivers%20License.mp3"
    },
    {
      "title": "Don't Start Now",
      "artist": "Dua Lipa",
      "url": "https://ia801304.us.archive.org/15/items/TrendingMusic2023/Trending%20Music%202023%20-%2010%20Dua%20Lipa%20-%20Don't%20Start%20Now.mp3"
    },
  ];

  // Animation controllers
  late List<AnimationController> _animationControllers;
  late List<Animation<Offset>> _slideAnimations;
  late List<Animation<double>> _fadeAnimations;
  late List<Animation<double>> _scaleAnimations;

  // Header animation
  late AnimationController _headerController;
  late Animation<Offset> _headerOffset;

  @override
  void initState() {
    super.initState();

    // Header animation
    _headerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _headerOffset = Tween<Offset>(
      begin: Offset(0, -0.3),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _headerController, curve: Curves.easeOut),
    );
    _headerController.forward();

    // Item animations
    _animationControllers = songs.map((_) => AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )).toList();

    _slideAnimations = _animationControllers.map((controller) => Tween<Offset>(
      begin: Offset(0.5, 0),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: controller, curve: Curves.easeOut),
    )).toList();

    _fadeAnimations = _animationControllers.map((controller) => Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(
      CurvedAnimation(parent: controller, curve: Curves.easeOut),
    )).toList();

    _scaleAnimations = _animationControllers.map((controller) => Tween<double>(
      begin: 0.8,
      end: 1.0,
    ).animate(
      CurvedAnimation(parent: controller, curve: Curves.easeOut),
    )).toList();

    // Staggered animation start
    for (int i = 0; i < _animationControllers.length; i++) {
      Future.delayed(Duration(milliseconds: 100 * i), () {
        if (mounted) {
          _animationControllers[i].forward();
        }
      });
    }
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    for (var controller in _animationControllers) {
      controller.dispose();
    }
    _headerController.dispose();
    super.dispose();
  }

  Future<void> playSong(int index) async {
    final String url = songs[index]['url']!.trim();

    if (_currentIndex != null && _currentIndex == index) {
      // Optional: Pause/resume logic
      await _audioPlayer.stop();
      setState(() => _currentIndex = null);
    } else {
      if (_currentIndex != null) {
        await _audioPlayer.stop();
      }
      await _audioPlayer.play(UrlSource(url));
      setState(() {
        _currentIndex = index;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text(
          'Now Playing',
          style: TextStyle(color: Colors.white),
        ),
        elevation: 0,
      ),
      body: Column(
        children: [
          // Animated Header
          SlideTransition(
            position: _headerOffset,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  Hero(
                    tag: widget.imageUrl, // Optional: for shared element transition
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        widget.imageUrl,
                        width: 180,
                        height: 180,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  const SizedBox(width: 50),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "PLAYLIST",
                          style: TextStyle(color: const Color.fromARGB(255, 255, 255, 255), fontSize: 12),
                        ),
                        Text(
                          widget.playlistName,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text("You", style: TextStyle(color: const Color.fromARGB(255, 255, 255, 255))),
                        Text(
                          '${songs.length} songs',
                          style: TextStyle(color: const Color.fromARGB(255, 255, 255, 255), fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // PLAY Button
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                onPressed: () {
                  playSong(0);
                },
                child: const Text(
                  'PLAY',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Animated Song List
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: songs.length,
              separatorBuilder: (_, __) => const Divider(
                color: Colors.grey,
                indent: 70,
                endIndent: 16,
                thickness: 0.5,
              ),
              itemBuilder: (context, index) {
                final song = songs[index];
                return AnimatedBuilder(
                  animation: _animationControllers[index],
                  builder: (context, child) {
                    return Opacity(
                      opacity: _fadeAnimations[index].value,
                      child: Transform.translate(
                        offset: _slideAnimations[index].value,
                        child: Transform.scale(
                          scale: _scaleAnimations[index].value,
                          child: child,
                        ),
                      ),
                    );
                  },
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    splashColor: Colors.green.withOpacity(0.3),
                    highlightColor: Colors.transparent,
                    onTap: () => playSong(index),
                    child: ListTile(
                      leading: Container(
                        width: 40,
                        alignment: Alignment.center,
                        child: Text(
                          '${index + 1}',
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      title: Text(
                        song['title']!,
                        style: TextStyle(
                          color: _currentIndex == index ? Colors.green : Colors.white,
                          fontWeight:
                              _currentIndex == index ? FontWeight.bold : FontWeight.normal,
                          fontSize: 16,
                        ),
                      ),
                      subtitle: Text(
                        song['artist']!,
                        style: const TextStyle(color: Colors.grey),
                      ),
                      trailing: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        transitionBuilder: (Widget child, Animation<double> animation) {
                          return ScaleTransition(scale: animation, child: child);
                        },
                        child: _currentIndex == index
                            ? const Icon(
                                Icons.pause,
                                color: Colors.green,
                                key: ValueKey('pause'),
                              )
                            : const Icon(
                                Icons.play_arrow,
                                color: Colors.white,
                                key: ValueKey('play'),
                              ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}