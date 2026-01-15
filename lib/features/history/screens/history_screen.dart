import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final supabase = Supabase.instance.client;
  String _filter = 'All';
  String _searchQuery = '';

  // Stream untuk mengambil data history secara real-time
  Stream<List<Map<String, dynamic>>> _getHistoryStream() {
    final userId = supabase.auth.currentUser?.id;
    var query = supabase
        .from('analysis_history')
        .stream(primaryKey: ['id'])
        .eq('user_id', userId!)
        .order('created_at', ascending: false);

    return query;
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF101822) : const Color(0xFFF6F7F8),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            _buildHeader(isDark),
            
            // Search Bar
            _buildSearchBar(isDark),

            // Filter Chips
            _buildFilterChips(isDark),

            // Stats Card (Average Score)
            _buildStatsCard(),

            // List History
            Expanded(
              child: StreamBuilder<List<Map<String, dynamic>>>(
                stream: _getHistoryStream(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return _buildEmptyState(isDark);
                  }

                  // Logika Filter & Search di sisi Client
                  final filteredData = snapshot.data!.where((item) {
                    final typeMatch = _filter == 'All' || 
                        item['analysis_type'].toString().toLowerCase() == _filter.toLowerCase().replaceAll(' only', '');
                    final searchMatch = item['input_data'].toString().toLowerCase().contains(_searchQuery.toLowerCase());
                    return typeMatch && searchMatch;
                  }).toList();

                  return ListView.builder(
                    padding: const EdgeInsets.only(bottom: 100),
                    itemCount: filteredData.length,
                    itemBuilder: (context, index) {
                      final data = filteredData[index];
                      return _buildHistoryItem(data, isDark);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Text(
            "Analysis History",
            style: GoogleFonts.inter(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : const Color(0xFF111418),
            ),
          ),
          const Spacer(),
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.filter_list),
            color: isDark ? Colors.white : Colors.black,
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar(bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: TextField(
        onChanged: (value) => setState(() => _searchQuery = value),
        decoration: InputDecoration(
          hintText: "Search previous analyses...",
          prefixIcon: const Icon(Icons.search, color: Color(0xFF9DA8B9)),
          filled: true,
          fillColor: isDark ? const Color(0xFF1C2430) : Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  Widget _buildFilterChips(bool isDark) {
    final filters = ['All', 'Text Only', 'Image Only', 'Combined'];
    return SizedBox(
      height: 50,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: filters.map((f) {
          final isSelected = _filter == f;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(f),
              selected: isSelected,
              onSelected: (val) => setState(() => _filter = f),
              selectedColor: isDark ? Colors.white : Colors.black,
              labelStyle: TextStyle(
                color: isSelected 
                    ? (isDark ? Colors.black : Colors.white) 
                    : (isDark ? Colors.white : Colors.black),
                fontSize: 12,
              ),
              backgroundColor: isDark ? const Color(0xFF1C2430) : Colors.white,
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildStatsCard() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF136DEC), Color(0xFF4A90E2)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF136DEC).withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Average Context Score", style: TextStyle(color: Colors.white70, fontSize: 12)),
                const SizedBox(height: 4),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    const Text("72%", style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(4)),
                      child: const Row(
                        children: [
                          Icon(Icons.trending_up, color: Colors.white, size: 14),
                          Text("+5%", style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    )
                  ],
                )
              ],
            ),
            const Icon(Icons.insights, color: Colors.white, size: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildHistoryItem(Map<String, dynamic> data, bool isDark) {
    final DateTime createdAt = DateTime.parse(data['created_at']).toLocal();
    final String dateStr = DateFormat('MMM dd • h:mm a').format(createdAt);
    final double score = (data['clarity_score'] as num).toDouble();
    final String type = data['analysis_type'];
    
    // Tentukan Warna Progress Bar
    Color progressColor = Colors.red;
    if (score >= 75) progressColor = const Color(0xFF0BDA5E);
    else if (score >= 50) progressColor = Colors.yellow[700]!;

    // Tentukan Icon
    IconData iconData = Icons.description;
    if (type == 'image') iconData = Icons.image;
    if (type == 'combined') iconData = Icons.layers;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: isDark ? Colors.white10 : Colors.black12)),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0xFF136DEC).withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(iconData, color: const Color(0xFF136DEC)),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  data['input_data'] ?? "Unnamed Analysis",
                  style: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 15),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  "$dateStr • ${type[0].toUpperCase()}${type.substring(1)}",
                  style: const TextStyle(color: Color(0xFF637588), fontSize: 12),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text("${score.toInt()}%", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              const SizedBox(height: 4),
              SizedBox(
                width: 60,
                height: 6,
                child: LinearProgressIndicator(
                  value: score / 100,
                  backgroundColor: isDark ? Colors.white10 : Colors.black12,
                  valueColor: AlwaysStoppedAnimation<Color>(progressColor),
                  borderRadius: BorderRadius.circular(10),
                ),
              )
            ],
          )
        ],
      ),
    );
  }

  Widget _buildEmptyState(bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.history_outlined, size: 64, color: isDark ? Colors.white24 : Colors.black12),
          const SizedBox(height: 16),
          const Text("No history found", style: TextStyle(color: Colors.grey, fontSize: 16)),
        ],
      ),
    );
  }
}