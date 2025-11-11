import 'package:dizicin_new/services/api_service.dart';
import 'package:flutter/material.dart';

class WatchStatusButton extends StatefulWidget {
  final int? seriesId;
  final int? movieId;
  final String? initialStatus;
  final ValueChanged<String>? onStatusChanged;

  const WatchStatusButton({
    super.key,
    this.seriesId,
    this.movieId,
    this.initialStatus,
    this.onStatusChanged,
  });

  @override
  State<WatchStatusButton> createState() => _WatchStatusButtonState();
}

class _WatchStatusButtonState extends State<WatchStatusButton> {
  String? selectedStatus;

  final List<Map<String, dynamic>> statuses = [
    {"id": 1, "name": "İzledim"},
    {"id": 2, "name": "İzliyorum"},
    {"id": 3, "name": "İzleyeceğim"},
    {"id": 4, "name": "Yarım Bıraktım"},
  ];

  @override
  void initState() {
    super.initState();
    selectedStatus = widget.initialStatus;
  }

  Future<void> _updateStatus(int statusId, String statusName) async {
    setState(() {
      selectedStatus = statusName;
    });

    String url =
        widget.seriesId != null
            ? "series/${widget.seriesId}/watch-status"
            : widget.movieId != null
            ? "movie/${widget.movieId}/watch-status"
            : "";

    final res = await ApiService.post(
      url,
      {"statusId": statusId}, // Artık ID gönderiyoruz
      withAuth: true,
    );

    if (res.statusCode == 200) {
      widget.onStatusChanged?.call(statusName);
    } else {
      debugPrint("Durum güncelleme hatası: ${res.statusCode} - ${res.body}");
    }
  }

  void _openStatusSelector() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.black,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children:
                statuses.map((status) {
                  final isSelected = selectedStatus == status["name"];
                  return GestureDetector(
                    onTap: () async {
                      Navigator.pop(context);
                      await _updateStatus(status["id"], status["name"]);
                    },
                    child: Container(
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: isSelected ? Colors.black : Colors.red.shade700,
                        borderRadius: BorderRadius.circular(12),
                        border:
                            isSelected
                                ? Border.all(color: Colors.red, width: 2)
                                : null,
                      ),
                      child: Center(
                        child: Text(
                          status["name"],
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                    ),
                  );
                }).toList(),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool hasSelection = selectedStatus != null;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: hasSelection ? Colors.black : Colors.red.shade700,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side:
                  hasSelection
                      ? const BorderSide(color: Colors.red, width: 2)
                      : BorderSide.none,
            ),
          ),
          onPressed: _openStatusSelector,
          child: Text(
            selectedStatus ?? "İzleme Listeme Ekle",
            style: const TextStyle(color: Colors.white),
          ),
        ),
      ),
    );
  }
}
