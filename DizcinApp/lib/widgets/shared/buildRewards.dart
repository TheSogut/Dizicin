import 'package:flutter/material.dart';

Widget buildAwards(List<Map<String, String>> awards) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child:
            awards.isEmpty
                ? const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    "Ödül bilgisi bulunamadı.",
                    style: TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                )
                : Table(
                  border: TableBorder.all(
                    color: Colors.white,
                    width: 1,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  columnWidths: const {
                    0: FlexColumnWidth(2),
                    1: FlexColumnWidth(1),
                  },
                  children: [
                    const TableRow(
                      decoration: BoxDecoration(color: Colors.transparent),
                      children: [
                        Padding(
                          padding: EdgeInsets.all(8.0),
                          child: Text(
                            "Ödül",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.all(8.0),
                          child: Text(
                            "Yıl",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    ...awards.map(
                      (award) => TableRow(
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text(
                              award["name"] ?? "-",
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text(
                              award["year"] ?? "-",
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
      ),
    ],
  );
}
