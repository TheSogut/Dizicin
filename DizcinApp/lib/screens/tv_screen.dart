import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class TVPage extends StatefulWidget {
  final int initialTabIndex;
  const TVPage({super.key, this.initialTabIndex = 0});

  @override
  State<TVPage> createState() => _TVPageState();
}

class _TVPageState extends State<TVPage> with TickerProviderStateMixin {
  late TabController _tabController;

  // Reytingler sayfası için tarih
  DateTime selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: widget.initialTabIndex,
    );
  }

  // Tarih formatı
  String formatDate(DateTime date) {
    return DateFormat('dd MMMM yyyy').format(date);
  }

  // 📌 Dummy dizi verileri
  Map<String, List<Map<String, String>>> getWeeklyEpisodes() {
    return {
      "2025-08-25": [
        {
          "dizi": "Dizi A",
          "bolum": "12",
          "total": "8.2",
          "ab": "7.5",
          "abc1": "7.8",
        },
        {
          "dizi": "Dizi B",
          "bolum": "5",
          "total": "7.0",
          "ab": "6.2",
          "abc1": "6.8",
        },
      ],
      "2025-08-26": [
        {
          "dizi": "Dizi C",
          "bolum": "22",
          "total": "9.15",
          "ab": "8.45",
          "abc1": "8.84",
        },
      ],
    };
  }

  // 📌 Tablo oluşturma fonksiyonu
  Widget buildEpisodeTable(DateTime day) {
    String dayKey = DateFormat("yyyy-MM-dd").format(day);
    List<Map<String, String>> episodes =
        getWeeklyEpisodes()[dayKey] ?? []; // ilgili güne ait veriler

    return Table(
      // ❌ border yok
      columnWidths: const {
        0: FlexColumnWidth(2), // Dizi
        1: FlexColumnWidth(1), // Bölüm
        2: FlexColumnWidth(1), // Total
        3: FlexColumnWidth(1), // AB
        4: FlexColumnWidth(1), // ABC1
      },
      children: [
        // Başlık satırı
        const TableRow(
          decoration: BoxDecoration(
            color: Color.fromARGB(255, 47, 43, 43),
            border: Border(
              bottom: BorderSide(color: Colors.white24, width: 1), // alt çizgi
            ),
          ),
          children: [
            Padding(
              padding: EdgeInsets.all(8),
              child: Text(
                "Dizi",
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(8),
              child: Text(
                "Bölüm",
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(8),
              child: Text(
                "Total",
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(8),
              child: Text(
                "AB",
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(8),
              child: Text(
                "ABC1",
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),

        // Veri satırları
        ...episodes.map(
          (rating) => TableRow(
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: Colors.white12,
                  width: 1,
                ), // satır ayrımı
              ),
            ),
            children: [
              Padding(
                padding: const EdgeInsets.all(8),
                child: Text(
                  rating["dizi"] ?? "",
                  style: const TextStyle(color: Colors.white),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8),
                child: Text(
                  rating["bolum"] ?? "",
                  style: const TextStyle(color: Colors.white),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8),
                child: Text(
                  rating["total"] ?? "",
                  style: const TextStyle(color: Colors.white),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8),
                child: Text(
                  rating["ab"] ?? "",
                  style: const TextStyle(color: Colors.white),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8),
                child: Text(
                  rating["abc1"] ?? "",
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
        ),

        // Eğer hiç veri yoksa
        if (episodes.isEmpty)
          const TableRow(
            children: [
              Padding(
                padding: EdgeInsets.all(8),
                child: Text("Veri yok", style: TextStyle(color: Colors.white)),
              ),
              SizedBox(),
              SizedBox(),
              SizedBox(),
              SizedBox(),
            ],
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text(
          "Dizicin",
          style: TextStyle(fontFamily: 'AbrilFatface', fontSize: 25),
        ),
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          tabs: const [Tab(text: "Reytingler"), Tab(text: "Yayın Akışı")],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // Reytingler Sayfası
          Column(
            children: [
              const SizedBox(height: 8),
              // Tarih seçici + oklar
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_left, color: Colors.white),
                    onPressed: () {
                      setState(() {
                        selectedDate = selectedDate.subtract(
                          const Duration(days: 7),
                        );
                      });
                    },
                  ),
                  TextButton(
                    onPressed: () async {
                      DateTime? picked = await showDatePicker(
                        context: context,
                        initialDate: selectedDate,
                        firstDate: DateTime(2020),
                        lastDate: DateTime.now(),
                        builder: (context, child) {
                          return Theme(data: ThemeData.dark(), child: child!);
                        },
                      );
                      if (picked != null) {
                        setState(() {
                          selectedDate = picked;
                        });
                      }
                    },
                    child: Text(
                      "${formatDate(selectedDate.subtract(const Duration(days: 6)))} - ${formatDate(selectedDate)}",
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.arrow_right, color: Colors.white),
                    onPressed: () {
                      setState(() {
                        final newDate = selectedDate.add(
                          const Duration(days: 7),
                        );
                        DateTime maxDate = DateTime.now();
                        if (newDate.isBefore(maxDate) ||
                            newDate.isAtSameMomentAs(maxDate)) {
                          selectedDate = newDate;
                        }
                      });
                    },
                  ),
                ],
              ),
              const SizedBox(height: 8),
              // 7 tablo yan yana
              Expanded(
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: 7,
                  itemBuilder: (context, index) {
                    DateTime day = selectedDate
                        .subtract(const Duration(days: 6))
                        .add(Duration(days: index));
                    return Container(
                      width: 350,
                      margin: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade900,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.white),
                      ),
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            child: Text(
                              DateFormat('dd MMMM EEEE').format(day),
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const Divider(color: Colors.white),
                          Expanded(
                            child: SingleChildScrollView(
                              child: buildEpisodeTable(day),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),

          Column(
            children: [
              const SizedBox(height: 8),
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: List.generate(7, (index) {
                      String dayName = DateFormat(
                        'EEE',
                      ).format(DateTime.now().add(Duration(days: index)));

                      // 📌 Günlere göre dizi kapakları (assets klasöründen)
                      Map<int, List<String>> dayPosters = {
                        0: [
                          "assets/images/post_sample.jpg",
                          "assets/images/post_sample.jpg",
                        ],
                        1: ["assets/images/post_sample.jpg"],
                        2: [
                          "assets/images/post_sample.jpg",
                          "assets/images/post_sample.jpg",
                          "assets/images/post_sample.jpg",
                        ],
                        3: [],
                        4: ["assets/images/post_sample.jpg"],
                        5: [
                          "assets/images/post_sample.jpg",
                          "assets/images/post_sample.jpg",
                        ],
                        6: [],
                      };

                      List<String> posters = dayPosters[index] ?? [];

                      return Container(
                        width: 160,
                        margin: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.grey[900],
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.white),
                        ),
                        child: Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              child: Text(
                                dayName,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const Divider(color: Colors.white),

                            // 📌 Poster listesi
                            Expanded(
                              child:
                                  posters.isNotEmpty
                                      ? ListView.builder(
                                        itemCount: posters.length,
                                        itemBuilder: (context, i) {
                                          return Padding(
                                            padding: const EdgeInsets.all(6.0),
                                            child: ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                              child: Image.asset(
                                                posters[i],
                                                height: 100,
                                                fit: BoxFit.cover,
                                              ),
                                            ),
                                          );
                                        },
                                      )
                                      : const Center(
                                        child: Text(
                                          "Yayın Yok",
                                          style: TextStyle(color: Colors.white),
                                        ),
                                      ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
