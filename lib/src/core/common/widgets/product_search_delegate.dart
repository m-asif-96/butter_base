import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../constants/app_colors.dart';
import '../../models/product_model.dart';
import '../../routes/app_pages.dart';
import '../../services/api_client/repository/i_api_repository.dart';
import '../../utils/formatters.dart';
import 'bakery_image.dart';

/// Full-screen product search with live suggestions (name, category, flavour).
class ProductSearchDelegate extends SearchDelegate<ProductModel?> {
  ProductSearchDelegate() : super(searchFieldLabel: 'Search cakes, brownies, cookies…');

  static List<ProductModel>? _cache;
  static DateTime? _cachedAt;

  static Future<void> open(BuildContext context) async {
    final picked = await showSearch<ProductModel?>(
      context: context,
      delegate: ProductSearchDelegate(),
    );
    if (picked != null) {
      Get.toNamed('${AppRoutes.product}/${picked.slug}', arguments: picked);
    }
  }

  Future<List<ProductModel>> _products() async {
    final fresh = _cachedAt != null &&
        DateTime.now().difference(_cachedAt!) < const Duration(minutes: 5);
    if (_cache != null && fresh) return _cache!;
    _cache = await Get.find<IApiRepository>().getAllProducts();
    _cachedAt = DateTime.now();
    return _cache!;
  }

  static List<ProductModel> _filter(List<ProductModel> all, String query) {
    final terms = query.toLowerCase().split(RegExp(r'\s+')).where((t) => t.isNotEmpty);
    if (terms.isEmpty) return const [];
    return all.where((p) {
      final hay = [
        p.name,
        p.categoryName,
        p.description,
        ...p.flavours,
      ].join(' ').toLowerCase();
      return terms.every(hay.contains);
    }).toList()
      ..sort((a, b) {
        // Name matches first.
        final q = query.toLowerCase();
        final an = a.name.toLowerCase().contains(q) ? 0 : 1;
        final bn = b.name.toLowerCase().contains(q) ? 0 : 1;
        return an.compareTo(bn);
      });
  }

  @override
  List<Widget>? buildActions(BuildContext context) => [
        if (query.isNotEmpty)
          IconButton(
            tooltip: 'Clear',
            icon: const Icon(Icons.close_rounded),
            onPressed: () => query = '',
          ),
      ];

  @override
  Widget? buildLeading(BuildContext context) => IconButton(
        tooltip: 'Back',
        icon: const Icon(Icons.arrow_back_rounded),
        onPressed: () => close(context, null),
      );

  @override
  Widget buildResults(BuildContext context) => _list(context);

  @override
  Widget buildSuggestions(BuildContext context) => _list(context);

  Widget _list(BuildContext context) {
    if (query.trim().isEmpty) {
      return const _Hint('Type to search our menu');
    }
    return FutureBuilder<List<ProductModel>>(
      future: _products(),
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.butterGold),
          );
        }
        if (snap.hasError) {
          return const _Hint('Could not load products. Please try again.');
        }
        final results = _filter(snap.data ?? const [], query);
        if (results.isEmpty) {
          return _Hint('No treats found for "$query"');
        }
        return ListView.separated(
          itemCount: results.length,
          separatorBuilder: (_, _) => const Divider(height: 1),
          itemBuilder: (context, i) {
            final p = results[i];
            return ListTile(
              leading: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: BakeryImage(source: p.imageUrl, width: 52, height: 52),
              ),
              title: Text(
                p.name,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.espresso,
                ),
              ),
              subtitle: Text(p.categoryName),
              trailing: Text(
                p.hasVariants
                    ? 'From ${AppFormatters.price(p.fromPrice)}'
                    : AppFormatters.price(p.effectivePrice),
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: AppColors.espresso,
                ),
              ),
              onTap: () => close(context, p),
            );
          },
        );
      },
    );
  }
}

class _Hint extends StatelessWidget {
  const _Hint(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.textSecondary),
          ),
        ),
      );
}
