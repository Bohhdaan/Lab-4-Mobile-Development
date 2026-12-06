import 'package:flutter/material.dart';

import '../data/sample_data.dart';
import '../models/clothing_item.dart';
import '../services/app_state.dart';
import '../widgets/clothing_card.dart';

/// Used both for adding a new listing (Sell tab) and editing an existing one.
class SellScreen extends StatefulWidget {
  final ClothingItem? item;

  /// Set when the screen is shown as a bottom navigation tab.
  final VoidCallback? onSaved;

  const SellScreen({super.key, this.item, this.onSaved});

  @override
  State<SellScreen> createState() => _SellScreenState();
}

class _SellScreenState extends State<SellScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _brandController = TextEditingController();
  final _priceController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _imageController = TextEditingController();

  String? _category;
  String? _size;
  String? _condition;
  ListingType _type = ListingType.sale;

  bool get _isEditing => widget.item != null;

  @override
  void initState() {
    super.initState();
    final item = widget.item;
    if (item != null) {
      _titleController.text = item.title;
      _brandController.text = item.brand;
      _priceController.text = item.price == null ? '' : _priceText(item.price!);
      _descriptionController.text = item.description;
      _imageController.text = item.imageUrl;
      _category = item.category;
      _size = item.size;
      _condition = item.condition;
      _type = item.type;
    }
  }

  String _priceText(double price) =>
      price == price.roundToDouble() ? price.toStringAsFixed(0) : price.toString();

  @override
  void dispose() {
    _titleController.dispose();
    _brandController.dispose();
    _priceController.dispose();
    _descriptionController.dispose();
    _imageController.dispose();
    super.dispose();
  }

  double? _parsePrice(String text) =>
      double.tryParse(text.trim().replaceAll(',', '.'));

  String? _validatePrice(String? value) {
    if (!_type.allowsSale) return null;
    final price = _parsePrice(value ?? '');
    if (price == null) return 'Enter a valid price';
    if (price <= 0) return 'Price must be greater than 0';
    if (price > 100000) return 'Price is too high';
    return null;
  }

  String? _validateUrl(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return null;
    final uri = Uri.tryParse(text);
    if (uri == null || !(uri.scheme == 'http' || uri.scheme == 'https') || uri.host.isEmpty) {
      return 'Enter a valid http(s) link or leave empty';
    }
    return null;
  }

  void _resetForm() {
    _formKey.currentState?.reset();
    _titleController.clear();
    _brandController.clear();
    _priceController.clear();
    _descriptionController.clear();
    _imageController.clear();
    setState(() {
      _category = null;
      _size = null;
      _condition = null;
      _type = ListingType.sale;
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final price = _type.allowsSale ? _parsePrice(_priceController.text) : null;
    final messenger = ScaffoldMessenger.of(context);

    if (_isEditing) {
      await appState.updateItem(widget.item!.copyWith(
        title: _titleController.text.trim(),
        brand: _brandController.text.trim(),
        category: _category,
        size: _size,
        condition: _condition,
        description: _descriptionController.text.trim(),
        price: price,
        clearPrice: price == null,
        type: _type,
        imageUrl: _imageController.text.trim(),
      ));
    } else {
      await appState.addItem(ClothingItem(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        title: _titleController.text.trim(),
        brand: _brandController.text.trim(),
        category: _category!,
        size: _size!,
        condition: _condition!,
        description: _descriptionController.text.trim(),
        price: price,
        type: _type,
        imageUrl: _imageController.text.trim(),
        sellerName: appState.username,
        sellerCity: 'Lublin',
        createdAt: DateTime.now(),
        isMine: true,
      ));
    }
    if (!mounted) return;

    messenger.showSnackBar(SnackBar(
      content: Text(_isEditing ? 'Listing updated' : 'Listing published'),
    ));

    if (widget.onSaved != null) {
      _resetForm();
      widget.onSaved!();
    } else {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final canPop = Navigator.of(context).canPop();

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit listing' : 'Sell an item'),
        automaticallyImplyLeading: canPop,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _ImagePreview(
              controller: _imageController,
              category: _category ?? 'Jackets',
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _imageController,
              keyboardType: TextInputType.url,
              decoration: const InputDecoration(
                labelText: 'Image URL (optional)',
                prefixIcon: Icon(Icons.link),
              ),
              validator: _validateUrl,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _titleController,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Listing title *'),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Title cannot be empty';
                if (v.trim().length < 3) return 'Title is too short';
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _brandController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Brand *'),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Enter the brand (or "No brand")' : null,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _category,
              decoration: const InputDecoration(labelText: 'Category *'),
              items: categories
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (v) => setState(() => _category = v),
              validator: (v) => v == null ? 'Choose a category' : null,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _size,
                    decoration: const InputDecoration(labelText: 'Size *'),
                    items: sizes
                        .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                        .toList(),
                    onChanged: (v) => setState(() => _size = v),
                    validator: (v) => v == null ? 'Choose a size' : null,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _condition,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Condition *'),
                    items: conditions
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: (v) => setState(() => _condition = v),
                    validator: (v) => v == null ? 'Choose condition' : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Text('Listing type', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            SegmentedButton<ListingType>(
              segments: ListingType.values
                  .map((t) => ButtonSegment(value: t, label: Text(t.label)))
                  .toList(),
              selected: {_type},
              showSelectedIcon: false,
              onSelectionChanged: (s) => setState(() => _type = s.first),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _priceController,
              enabled: _type.allowsSale,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: _type.allowsSale ? 'Price *' : 'Price (not needed for swap)',
                suffixText: 'zł',
              ),
              validator: _validatePrice,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _descriptionController,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Description',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 20),
            FilledButton(
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50)),
              onPressed: _save,
              child: Text(_isEditing ? 'Save changes' : 'Publish listing'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ImagePreview extends StatelessWidget {
  final TextEditingController controller;
  final String category;

  const _ImagePreview({required this.controller, required this.category});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: SizedBox(
        height: 180,
        child: networkOrPlaceholder(controller.text.trim(), category),
      ),
    );
  }
}
