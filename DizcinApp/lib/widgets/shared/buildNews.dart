import 'dart:convert';
import 'package:dizicin_new/widgets/news/news_model.dart';
import 'package:flutter/material.dart';

Widget buildTextPost({
  required BuildContext context,
  required News news,
  required VoidCallback onLike,
  required VoidCallback onComment,
  required VoidCallback onSave,
  bool isLiked = false,
  bool isSaved = false,
  int likeCount = 0,
  int commentCount = 0,
}) {
  final hasPhoto = news.photo != null && news.photo!.trim().isNotEmpty;
  final hasContent = news.content != null && news.content!.trim().isNotEmpty;

  return Card(
    color: Colors.grey[900],
    margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // üst kısım: kullanıcı bilgisi
        ListTile(
          leading: CircleAvatar(
            backgroundImage:
                (news.profilePhoto != null && news.profilePhoto!.isNotEmpty)
                    ? MemoryImage(base64Decode(news.profilePhoto!))
                    : const AssetImage("assets/images/pp.jpg") as ImageProvider,
          ),
          title: Text(
            news.username,
            style: const TextStyle(color: Colors.white),
          ),
          subtitle: Text(
            news.timeAgo,
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
          trailing: IconButton(
            icon: const Icon(Icons.more_vert, color: Colors.white),
            onPressed: () {
              showModalBottomSheet(
                context: context,
                builder: (context) {
                  return SafeArea(
                    child: Wrap(
                      children: [
                        ListTile(
                          leading: const Icon(Icons.flag, color: Colors.orange),
                          title: const Text("Şikayet Et"),
                          onTap: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ),

        // Eğer foto yoksa -> yazıyı hemen buraya koy
        if (!hasPhoto && hasContent)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8),
            child: Text(
              news.content!,
              style: const TextStyle(color: Colors.white70),
            ),
          ),

        // haber fotoğrafı varsa
        if (hasPhoto)
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 350),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.memory(
                  base64Decode(news.photo!),
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) {
                    return const Padding(
                      padding: EdgeInsets.all(12.0),
                      child: Icon(Icons.broken_image, color: Colors.red),
                    );
                  },
                ),
              ),
            ),
          ),

        // beğeni - yorum - kayıt satırı
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            children: [
              IconButton(
                icon: Icon(
                  isLiked ? Icons.favorite : Icons.favorite_border,
                  color: Colors.white,
                ),
                onPressed: onLike,
              ),
              Text("$likeCount", style: const TextStyle(color: Colors.white)),
              const SizedBox(width: 16),
              IconButton(
                icon: const Icon(Icons.comment_outlined, color: Colors.white),
                onPressed: onComment,
              ),
              Text(
                "$commentCount",
                style: const TextStyle(color: Colors.white),
              ),
              const Spacer(),
              IconButton(
                icon: Icon(
                  isSaved ? Icons.bookmark : Icons.bookmark_border,
                  color: Colors.white,
                ),
                onPressed: onSave,
              ),
            ],
          ),
        ),

        // Eğer foto varsa -> yazıyı en alta koy
        if (hasPhoto && hasContent)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8),
            child: Text(
              news.content!,
              style: const TextStyle(color: Colors.white70),
            ),
          ),
      ],
    ),
  );
}
