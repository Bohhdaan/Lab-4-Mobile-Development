import 'package:flutter/material.dart';

import '../data/sample_data.dart';
import '../models/clothing_item.dart';
import '../services/app_state.dart';
import '../widgets/category_selector.dart';
import '../widgets/clothing_card.dart';
import '../widgets/search_bar.dart';

enum SortOption {
  newest('Newest'),
  priceLow('Price: low to high'),
  priceHigh('Price: high to low');

  const SortOption(this.label);
  final String label;
}

const double kMaxPrice = 1000;

class ExploreScreen extends StatefulWidget {
  final String? initialCategory;
  final String? initialQuery;

  const ExploreScreen({super.key, this.initialCategory, this.initialQuery});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  late final TextEditingController _searchController;
  String _query = '';
  String? _category;
  Set<String> _sizes = {};
  Set<String> _conditions = {};
  RangeValues _priceRange = const RangeValues(0, kMaxPrice);
  SortOption _sort = SortOption.newest;

  @override
  void initState() {
    super.initState();
    _query = widget.initialQuery ?? '';
    _category = widget.initialCategory;
    _searchController = TextEditingController(text: _query);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool get _priceFilterActive =>
      _priceRange.start > 0 || _priceRange.end < kMaxPrice;

  int get _activeFilterCount =>
      _sizes.length + _conditions.length + (_priceFilterActive ? 1 : 0);

  List<ClothingItem> _filter(List<ClothingItem> all) {
    final q = _query.toLowerCase().trim();
    final result = all.where((item) {
      if (q.isNotEmpty &&
          !item.title.toLowerCase().contains(q) &&
          !item.brand.toLowerCase().contains(q)) {
        return false;
      }
      if (_category != null && item.category != _category) return false;
      if (_sizes.isNotEmpty && !_sizes.contains(item.size)) return false;
      if (_conditions.isNotEmpty && !_conditions.contains(item.condition)) return false;
      if (_priceFilterActive) {
        final price = item.price;
        if (price == null) return false;
        if (price < _priceRange.start) return false;
        if (_priceRange.end < kMaxPrice && price > _priceRange.end) return false;
      }
      return true;
    }).toList();

    switch (_sort) {
      case SortOption.newest:
        result.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      case SortOption.priceLow:
        result.sort((a, b) => (a.price ?? 0).compareTo(b.price ?? 0));
      case SortOption.priceHigh:
        result.sort((a, b) => (b.price ?? 0).compareTo(a.price ?? 0));
    }
    return result;
  }

  void _clearAll() {
    setState(() {
      _searchController.clear();
      _query = '';
      _category = null;
      _sizes = {};
      _conditions = {};
      _priceRange = const RangeValues(0, kMaxPrice);
    });
  }

  Future<void> _openFilters() async {
    var selectedSizes = {..._sizes};
    var selectedConditions = {..._conditions};
    var range = _priceRange;

    final apply = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setSheetState) => SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Filters',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                const SizedBox(height: 16),
                const Text('Size', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: sizes.map((s) {
                    return FilterChip(
                      label: Text(s),
                      selected: selectedSizes.contains(s),
                      onSelected: (on) => setSheetState(() =>
                          on ? selectedSizes.add(s) : selectedSizes.remove(s)),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                const Text('Condition', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: conditions.map((c) {
                    return FilterChip(
                      label: Text(c),
                      selected: selectedConditions.contains(c),
                      onSelected: (on) => setSheetState(() => on
                          ? selectedConditions.add(c)
                          : selectedConditions.remove(c)),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                Text(
                  'Price: ${range.start.round()} – '
                  '${range.end >= kMaxPrice ? '${kMaxPrice.round()}+' : range.end.round()} zł',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                RangeSlider(
                  values: range,
                  min: 0,
                  max: kMaxPrice,
                  divisions: 20,
                  onChanged: (v) => setSheetState(() => range = v),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => setSheetState(() {
                          selectedSizes = {};
                          selectedConditions = {};
                          range = const RangeValues(0, kMaxPrice);
                        }),
                        child: const Text('Reset'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text('Apply'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (apply == true) {
      setState(() {
        _sizes = selectedSizes;
        _conditions = selectedConditions;
        _priceRange = range;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Explore')),
      body: ListenableBuilder(
        listenable: appState,
        builder: (context, _) {
          final results = _filter(appState.marketItems);

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
                child: ReWearSearchBar(
                  controller: _searchController,
                  onChanged: (text) => setState(() => _query = text),
                ),
              ),
              CategorySelector(
                selected: _category,
                onSelected: (c) => setState(() => _category = c),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 8, 0),
                child: Row(
                  children: [
                    Text('${results.length} ${results.length == 1 ? 'item' : 'items'}',
                        style: TextStyle(color: Colors.grey.shade700)),
                    const Spacer(),
                    PopupMenuButton<SortOption>(
                      initialValue: _sort,
                      onSelected: (s) => setState(() => _sort = s),
                      itemBuilder: (_) => SortOption.values
                          .map((s) => PopupMenuItem(value: s, child: Text(s.label)))
                          .toList(),
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: Row(
                          children: [
                            const Icon(Icons.sort, size: 20),
                            const SizedBox(width: 4),
                            Text(_sort.label),
                          ],
                        ),
                      ),
                    ),
                    TextButton.icon(
                      onPressed: _openFilters,
                      icon: const Icon(Icons.tune, size: 20),
                      label: Text(_activeFilterCount == 0
                          ? 'Filters'
                          : 'Filters ($_activeFilterCount)'),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: results.isEmpty
                    ? _EmptyResults(onClear: _clearAll)
                    : GridView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 0.68,
                        ),
                        itemCount: results.length,
                        itemBuilder: (context, index) =>
                            ClothingCard(item: results[index]),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _EmptyResults extends StatelessWidget {
  final VoidCallback onClear;

  const _EmptyResults({required this.onClear});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search_off, size: 56, color: Colors.grey.shade400),
            const SizedBox(height: 12),
            const Text('No items match your search',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            Text('Try a different keyword or clear the filters.',
                style: TextStyle(color: Colors.grey.shade600)),
            const SizedBox(height: 16),
            OutlinedButton(onPressed: onClear, child: const Text('Clear filters')),
          ],
        ),
      ),
    );
  }
}
