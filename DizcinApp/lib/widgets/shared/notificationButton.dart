import 'dart:convert';
import 'package:dizicin_new/services/api_service.dart';
import 'package:flutter/material.dart';

class NotificationButton extends StatefulWidget {
  final int? seriesId;
  final int? movieId;
  final int? actorId;

  const NotificationButton({
    super.key,
    this.seriesId,
    this.actorId,
    this.movieId,
  });

  @override
  State<NotificationButton> createState() => _NotificationButtonState();
}

class _NotificationButtonState extends State<NotificationButton> {
  bool _isNotified = false;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _loadInitialNotificationStatus();
  }

  Future<void> _loadInitialNotificationStatus() async {
    setState(() => _loading = true);

    try {
      final url = _buildUrl(isToggle: false);
      final res = await ApiService.get(url, withAuth: true);

      if (res.statusCode == 200 && res.body.isNotEmpty) {
        final decoded = jsonDecode(res.body);
        if (decoded is bool) {
          _isNotified = decoded;
        } else if (decoded is String) {
          _isNotified = decoded.toLowerCase() == "true";
        }
      }
    } catch (e) {
      debugPrint("Bildirim durumu çekilemedi: $e");
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _toggleNotification() async {
    setState(() => _loading = true);

    try {
      final url = _buildUrl(isToggle: true);
      final res = await ApiService.put(url, {}, withAuth: true);

      if (res.statusCode == 200 && res.body.isNotEmpty) {
        final decoded = jsonDecode(res.body);
        if (decoded is bool) {
          _isNotified = decoded;
        } else if (decoded is String) {
          _isNotified = decoded.toLowerCase() == "true";
        }
      } else {
        debugPrint("Toggle hatası: ${res.statusCode} - ${res.body}");
      }
    } catch (e) {
      debugPrint("Toggle isteği hatası: $e");
    } finally {
      setState(() => _loading = false);
    }
  }

  String _buildUrl({required bool isToggle}) {
    final action = isToggle ? "toggle-notification" : "notification-status";

    if (widget.seriesId != null) {
      return "series/${widget.seriesId}/$action";
    } else if (widget.movieId != null) {
      return "movie/${widget.movieId}/$action";
    } else if (widget.actorId != null) {
      return "actor/${widget.actorId}/$action";
    } else {
      throw Exception("Hiçbir içerik ID'si verilmedi.");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 10,
      right: 10,
      child: GestureDetector(
        onTap: _loading ? null : _toggleNotification,
        child: Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.5),
            borderRadius: BorderRadius.circular(30),
          ),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            transitionBuilder: (child, animation) {
              return ScaleTransition(scale: animation, child: child);
            },
            child:
                _loading
                    ? const SizedBox(
                      width: 28,
                      height: 28,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                    : Icon(
                      _isNotified
                          ? Icons.notifications_active
                          : Icons.notifications_none,
                      key: ValueKey(_isNotified),
                      color: Colors.white,
                      size: 28,
                    ),
          ),
        ),
      ),
    );
  }
}
