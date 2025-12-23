import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:shop_app/constants.dart';
import 'dart:io';

class AudioPlayerWidget extends StatefulWidget {
  final String filePath;
  final bool isSender;

  const AudioPlayerWidget({
    super.key,
    required this.filePath,
    required this.isSender,
  });

  @override
  State<AudioPlayerWidget> createState() => _AudioPlayerWidgetState();
}

class _AudioPlayerWidgetState extends State<AudioPlayerWidget> {
  late AudioPlayer _audioPlayer;
  bool _isPlaying = false;
  bool _isLoading = false;
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;

  @override
  void initState() {
    super.initState();
    _audioPlayer = AudioPlayer();

    _audioPlayer.onDurationChanged.listen((d) {
      if (mounted) setState(() => _duration = d);
    });

    _audioPlayer.onPositionChanged.listen((p) {
      if (mounted) setState(() => _position = p);
    });

    _audioPlayer.onPlayerStateChanged.listen((state) {
      if (mounted) {
        setState(() {
          _isPlaying = state == PlayerState.playing;
          if (state == PlayerState.completed) {
            _position = Duration.zero;
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _playPause() async {
    try {
      if (_isPlaying) {
        await _audioPlayer.pause();
      } else {
        setState(() => _isLoading = true);
        if (widget.filePath.startsWith('/uploads/')) {
          final String remoteUrl = "$kBaseUrl${widget.filePath}";
          print("Playing remote: $remoteUrl");
          await _audioPlayer.play(UrlSource(remoteUrl));
        } else if (File(widget.filePath).existsSync()) {
          await _audioPlayer.play(DeviceFileSource(widget.filePath));
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Audio source not found")),
          );
        }
      }
    } catch (e) {
      print("Audio Player Error: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error playing audio: $e")),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 200,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      child: Row(
        children: [
          _isLoading 
            ? const SizedBox(
                width: 48,
                height: 48,
                child: Padding(
                  padding: EdgeInsets.all(12.0),
                  child: CircularProgressIndicator(strokeWidth: 2, color: kPrimaryColor),
                ),
              )
            : IconButton(
                icon: Icon(
                  _isPlaying ? Icons.pause : Icons.play_arrow,
                  color: widget.isSender ? Colors.white : kPrimaryColor,
                ),
                onPressed: _playPause,
              ),
          Expanded(
            child: Slider(
              activeColor: widget.isSender ? Colors.white : kPrimaryColor,
              inactiveColor: widget.isSender ? Colors.white24 : kPrimaryColor.withOpacity(0.2),
              value: _position.inMilliseconds.toDouble(),
              max: _duration.inMilliseconds.toDouble() > 0 
                  ? _duration.inMilliseconds.toDouble() 
                  : 1,
              onChanged: (value) async {
                await _audioPlayer.seek(Duration(milliseconds: value.toInt()));
              },
            ),
          ),
        ],
      ),
    );
  }
}
