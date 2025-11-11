import 'package:dizicin_new/services/api_service.dart';
import 'package:flutter/material.dart';

class FollowButton extends StatefulWidget {
  final int currentUserId; // Oturumdaki kullanıcı
  final int targetUserId; // Takip edilecek kullanıcı
  final bool isInitiallyFollowing;

  const FollowButton({
    super.key,
    required this.currentUserId,
    required this.targetUserId,
    required this.isInitiallyFollowing,
  });

  @override
  State<FollowButton> createState() => _FollowButtonState();
}

class _FollowButtonState extends State<FollowButton> {
  late bool isFollowing;
  bool isProcessing = false;

  @override
  void initState() {
    super.initState();
    isFollowing = widget.isInitiallyFollowing;
  }

  Future<void> _toggleFollow() async {
    if (isProcessing) return;
    setState(() => isProcessing = true);

    final followerId = widget.currentUserId;
    final targetId = widget.targetUserId;

    if (isFollowing) {
      final confirm = await showDialog<bool>(
        context: context,
        builder:
            (ctx) => AlertDialog(
              backgroundColor: Colors.black,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              title: const Text(
                "Takipten çık?",
                style: TextStyle(color: Colors.white),
              ),
              content: const Text(
                "Bu kullanıcıyı takipten çıkmak istediğine emin misin?",
                style: TextStyle(color: Colors.white70),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: const Text(
                    "İptal",
                    style: TextStyle(color: Colors.red),
                  ),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  child: const Text(
                    "Evet",
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),
      );

      if (confirm != true) {
        setState(() => isProcessing = false);
        return;
      }

      final url = "users/$followerId/$targetId/unfollow";
      final res = await ApiService.delete(url, withAuth: true);

      if (res.statusCode == 200) {
        setState(() => isFollowing = false);
      } else {
        debugPrint("Takipten çıkma başarısız: ${res.statusCode} - ${res.body}");
      }
    } else {
      final url = "users/$followerId/$targetId/follow";
      final res = await ApiService.post(url, {}, withAuth: true);

      if (res.statusCode == 200) {
        setState(() => isFollowing = true);
      } else {
        debugPrint("Takip etme başarısız: ${res.statusCode} - ${res.body}");
      }
    }

    setState(() => isProcessing = false);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: isFollowing ? Colors.black : Colors.red.shade700,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side:
                  isFollowing
                      ? const BorderSide(color: Colors.red, width: 2)
                      : BorderSide.none,
            ),
          ),
          onPressed: _toggleFollow,
          child:
              isProcessing
                  ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                  : Text(
                    isFollowing ? "Takip ediyorsun" : "Takip Et",
                    style: const TextStyle(color: Colors.white),
                  ),
        ),
      ),
    );
  }
}
