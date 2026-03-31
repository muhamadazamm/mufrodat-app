import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/kamus_provider.dart';
import '../../widgets/word_card.dart';
import '../../widgets/exit_confirm_dialog.dart';
import '../detail_page.dart';

class KamusContent extends StatefulWidget {
  const KamusContent({super.key});

  @override
  State<KamusContent> createState() => _KamusContentState();
}

class _KamusContentState extends State<KamusContent> {
  final TextEditingController _controller = TextEditingController();
  String _selectedCategory = 'Semua';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        showExitConfirmDialog(context);
      },
      child: Consumer<KamusProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(
              child: CircularProgressIndicator(
                color: Color(0xFF059669),
              ),
            );
          }

          final filtered = provider.filteredWords;

          if (filtered.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('🔍', style: TextStyle(fontSize: 64)),
                const SizedBox(height: 16),
                const Text(
                  "Kata tidak ditemukan",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _selectedCategory != 'Semua'
                      ? 'Tidak ada kata dalam kategori "$_selectedCategory"'
                      : 'Coba kata kunci lain',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade500,
                  ),
                ),
              ],
            ),
          );
        }

        return ListView(
          children: [
            // Search Bar
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 4, 8, 2),
              child: TextField(
                controller: _controller,
                decoration: InputDecoration(
                  hintText: "Cari...",
                  hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 11),
                  prefixIcon: const Icon(Icons.search, color: Color(0xFF059669), size: 14),
                  prefixIconConstraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                  suffixIcon: _controller.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, size: 14),
                          onPressed: () {
                            _controller.clear();
                            context.read<KamusProvider>().setSearchQuery('');
                          },
                        )
                      : null,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: Colors.grey.shade100,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
                ),
                onChanged: (value) {
                  context.read<KamusProvider>().setSearchQuery(value);
                },
              ),
            ),

            // Categories
            SizedBox(
              height: 28,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                itemCount: provider.categories.length,
                separatorBuilder: (_, _) => const SizedBox(width: 2),
                itemBuilder: (context, i) {
                  final category = provider.categories[i];
                  final isSelected = category == _selectedCategory;
                  return FilterChip(
                    label: Text(category, style: TextStyle(fontSize: 9)),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() => _selectedCategory = category);
                      provider.setCategory(category);
                    },
                    backgroundColor: Colors.white,
                    selectedColor: Colors.green.shade100,
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.green.shade700 : Colors.grey.shade600,
                      fontSize: 9,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(color: isSelected ? Colors.green.shade700 : Colors.grey.shade300),
                    ),
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    visualDensity: VisualDensity.compact,
                  );
                },
              ),
            ),

            // Result info
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                '${filtered.length} kata',
                style: TextStyle(fontSize: 9, color: Colors.grey.shade500),
              ),
            ),

            // Word Grid
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 1.0,
                mainAxisSpacing: 2,
                crossAxisSpacing: 2,
              ),
              itemCount: filtered.length,
              itemBuilder: (context, index) {
                final word = filtered[index];
                return WordCard(
                  word: word,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => DetailPage(word: word),
                      ),
                    );
                  },
                  onFavorite: () {
                    provider.toggleFavorite(word);
                  },
                  isFavorite: provider.isFavorite(word.key),
                );
              },
            ),
          ],
        );
        },
      ),
    );
  }
}
