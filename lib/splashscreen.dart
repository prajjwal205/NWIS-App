import 'dart:async';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:tvapp/session_manager.dart'; // Ensure this file exists and is correct

class Splashscreen extends StatefulWidget {
  const Splashscreen({super.key});

  @override
  State<Splashscreen> createState() => _SplashscreenState();
}

class _SplashscreenState extends State<Splashscreen> {
  late VideoPlayerController _controller;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();

    _controller = VideoPlayerController.asset('lib/images/anime2.mp4')
      ..initialize().then((_) {
        setState(() {});
        _controller.play();

        // Listen for video end
        _controller.addListener(() {
          if (_controller.value.position >= _controller.value.duration &&
              !_navigated) {
            _navigateToNext();
          }
        });
      });

    // Backup timeout (in case video fails or doesn't finish)
    Timer(const Duration(seconds: 6), () {
      if (!_navigated) {
        _navigateToNext();
      }
    });
  }

  void _navigateToNext() {
    _navigated = true;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const SessionManager()),
    );
  }

  @override
  void dispose() {
    _controller.removeListener(() {});
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, // Optional for better visual
      body: Center(
        child: _controller.value.isInitialized
            ?SizedBox(
            width: 200,
            height: 200,
            child: AspectRatio(
              aspectRatio: _controller.value.aspectRatio,
              child: VideoPlayer(_controller),
            ),
          )
            : const CircularProgressIndicator(),
      ),
    );
  }
}
