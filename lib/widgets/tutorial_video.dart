import 'dart:async';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

import '../models/exercise.dart';
import '../theme.dart';
import 'common.dart';

/// In-app YouTube tutorial player. Falls back to "Watch on YouTube" when the
/// video is missing or the owner blocks embedding.
class TutorialVideo extends StatefulWidget {
  const TutorialVideo({super.key, required this.exercise});

  final Exercise exercise;

  @override
  State<TutorialVideo> createState() => _TutorialVideoState();
}

class _TutorialVideoState extends State<TutorialVideo> {
  YoutubePlayerController? _controller;
  StreamSubscription<YoutubePlayerValue>? _sub;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    final id = widget.exercise.videoId;
    if (id == null) {
      _failed = true;
      return;
    }
    _controller = YoutubePlayerController.fromVideoId(
      videoId: id,
      autoPlay: false,
      params: const YoutubePlayerParams(
        showFullscreenButton: true,
        strictRelatedVideos: true,
      ),
    );
    _sub = _controller!.stream.listen((value) {
      if (value.hasError && !_failed && mounted) {
        setState(() => _failed = true);
      }
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    _controller?.close();
    super.dispose();
  }

  Uri get _youtubeUri {
    final id = widget.exercise.videoId;
    if (id != null) return Uri.parse('https://www.youtube.com/watch?v=$id');
    return Uri.https('www.youtube.com', '/results',
        {'search_query': '${widget.exercise.name} proper form tutorial'});
  }

  Future<void> _openYoutube() async {
    final ok = await launchUrl(_youtubeUri, mode: LaunchMode.externalApplication);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open YouTube')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: AspectRatio(
            aspectRatio: 16 / 9,
            child: _failed || _controller == null
                ? _Fallback(exercise: widget.exercise, onTap: _openYoutube)
                : YoutubePlayer(
                    controller: _controller!,
                    backgroundColor: Colors.black,
                  ),
          ),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: _openYoutube,
            icon: const Icon(Icons.open_in_new, size: 16),
            label: const Text('Watch on YouTube'),
          ),
        ),
      ],
    );
  }
}

class _Fallback extends StatelessWidget {
  const _Fallback({required this.exercise, required this.onTap});

  final Exercise exercise;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ExerciseThumbnail(exercise, iconSize: 56),
          Container(color: Colors.black54),
          const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.play_circle_fill, size: 56, color: AppColors.accent),
                SizedBox(height: 8),
                Text('Tap to watch the tutorial on YouTube',
                    style: TextStyle(fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
