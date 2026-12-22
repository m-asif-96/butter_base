import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/common/widgets/bakery_image.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/models/product_model.dart';
import '../../../core/utils/formatters.dart';
import '../controller/admin_controller.dart';

/// Admin Products management tab (Search, Add, Edit, Delete) matching shopify-custom.
class AdminProductsTab extends StatelessWidget {
  const AdminProductsTab({super.key, required this.controller});

  final AdminController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final list = controller.filteredProducts;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 14,
            runSpacing: 12,
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 320),
                child: TextField(
                  onChanged: (v) => controller.productSearch.value = v,
                  decoration: const InputDecoration(
                    hintText: 'Search by name, SKU, or category...',
                    isDense: true,
                    prefixIcon: Icon(Icons.search_rounded, size: 20),
                  ),
                ),
              ),
              Wrap(
                spacing: 10,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: controller.isImporting.value
                        ? null
                        : () => _confirmImport(context),
                    icon: const Icon(Icons.download_rounded, size: 18),
                    label: Text(controller.isImporting.value
                        ? 'Importing…'
                        : 'Import sample menu'),
                  ),
                  ElevatedButton.icon(
                    onPressed: () => _openProductDialog(context, null),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('Add Product'),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 18),
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
            ),
            child: list.isEmpty
                ? const Padding(
                    padding: EdgeInsets.all(40),
                    child: Center(
                      child: Text(
                        'No products found.',
                        style: TextStyle(color: AppColors.textMuted),
                      ),
                    ),
                  )
                : SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      dataRowMinHeight: 62,
                      dataRowMaxHeight: 72,
                      columns: const [
                        DataColumn(label: Text('Product')),
                        DataColumn(label: Text('Category')),
                        DataColumn(label: Text('Price')),
                        DataColumn(label: Text('Stock')),
                        DataColumn(label: Text('Flags')),
                        DataColumn(label: Text('Actions')),
                      ],
                      rows: list.map((p) {
                        return DataRow(
                          cells: [
                            DataCell(
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: BakeryImage(
                                      source: p.imageUrl,
                                      width: 44,
                                      height: 44,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        p.name,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.espresso,
                                        ),
                                      ),
                                      Text(
                                        p.sku,
                                        style: const TextStyle(
                                          fontSize: 11.5,
                                          color: AppColors.textMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            DataCell(Text(p.categoryName)),
                            DataCell(
                              p.isOnSale
                                  ? Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          AppFormatters.price(p.salePrice!),
                                          style: const TextStyle(
                                            color: AppColors.cherryRed,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        Text(
                                          AppFormatters.price(p.price),
                                          style: const TextStyle(
                                            fontSize: 11,
                                            color: AppColors.textMuted,
                                            decoration:
                                                TextDecoration.lineThrough,
                                          ),
                                        ),
                                      ],
                                    )
                                  : Text(AppFormatters.price(p.price)),
                            ),
                            DataCell(
                              Text(
                                '${p.stock}',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: p.stock < 5
                                      ? AppColors.warning
                                      : AppColors.espresso,
                                ),
                              ),
                            ),
                            DataCell(
                              Wrap(
                                spacing: 4,
                                children: [
                                  if (p.isFeatured)
                                    _flagChip('Featured', AppColors.butterTint),
                                  if (p.isNewArrival)
                                    _flagChip('New', AppColors.successSoft),
                                ],
                              ),
                            ),
                            DataCell(
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  TextButton(
                                    onPressed: () =>
                                        _openProductDialog(context, p),
                                    child: const Text('Edit'),
                                  ),
                                  TextButton(
                                    onPressed: () =>
                                        controller.deleteProduct(p),
                                    style: TextButton.styleFrom(
                                      foregroundColor: AppColors.error,
                                    ),
                                    child: const Text('Delete'),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
          ),
        ],
      );
    });
  }

  Widget _flagChip(String text, Color bg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
          color: AppColors.espresso,
        ),
      ),
    );
  }

  Future<void> _openProductDialog(
    BuildContext context,
    ProductModel? existing,
  ) async {
    final cats = controller.categories;
    var selectedCatId =
        existing?.categoryId ?? (cats.isNotEmpty ? cats.first.id : '');
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final skuCtrl = TextEditingController(text: existing?.sku ?? '');
    final priceCtrl = TextEditingController(
      text: existing != null ? existing.price.round().toString() : '',
    );
    final saleCtrl = TextEditingController(
      text: existing?.salePrice != null
          ? existing!.salePrice!.round().toString()
          : '',
    );
    final stockCtrl = TextEditingController(
      text: existing != null ? existing.stock.toString() : '10',
    );
    final servingsCtrl = TextEditingController(text: existing?.servings ?? '');
    final imageCtrl = TextEditingController(
      text: existing?.imageUrl ?? 'assets/images/cat_cupcakes.jpg',
    );
    final descCtrl = TextEditingController(text: existing?.description ?? '');
    final sizesCtrl = TextEditingController(
      text: (existing?.variants ?? [])
          .map(
            (v) =>
                '${v.label} = ${v.price.round()}'
                '${v.isOnSale ? ' / ${v.salePrice!.round()}' : ''}',
          )
          .join(', '),
    );
    final flavoursCtrl = TextEditingController(
      text: (existing?.flavours ?? []).join(', '),
    );
    var allowsCakeMessage = existing?.allowsCakeMessage ?? false;
    final occasions = <String>{...?existing?.occasions};
    final paired = <String>{...?existing?.pairedProductIds};
    final pairCandidates = controller.products
        .where((x) => x.id != existing?.id && !x.hasVariants)
        .toList();
    var isFeatured = existing?.isFeatured ?? false;
    var isNewArrival = existing?.isNewArrival ?? true;

    await showDialog<void>(
      context: context,
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              backgroundColor: AppColors.surface,
              title: Text(existing == null ? 'Add Product' : 'Edit Product'),
              content: SizedBox(
                width: 480,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      DropdownButtonFormField<String>(
                        initialValue: cats.any((c) => c.id == selectedCatId)
                            ? selectedCatId
                            : (cats.isNotEmpty ? cats.first.id : null),
                        decoration: const InputDecoration(
                          labelText: 'Category',
                        ),
                        items: cats
                            .map(
                              (c) => DropdownMenuItem(
                                value: c.id,
                                child: Text(c.name),
                              ),
                            )
                            .toList(),
                        onChanged: (v) {
                          if (v != null) {
                            setDialogState(() => selectedCatId = v);
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: nameCtrl,
                        decoration: const InputDecoration(labelText: 'Name *'),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: skuCtrl,
                              decoration: const InputDecoration(
                                labelText: 'SKU',
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              controller: stockCtrl,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Stock',
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: priceCtrl,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Price (Rs.) *',
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              controller: saleCtrl,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Sale Price (optional)',
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: servingsCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Servings (e.g. Box of 6)',
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: imageCtrl,
                              decoration: const InputDecoration(
                                labelText:
                                    'Image URL (Firebase Storage / asset)',
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          OutlinedButton.icon(
                            onPressed: () async {
                              final url = await controller.pickAndUploadImage(
                                'products',
                              );
                              if (url != null) {
                                setDialogState(() => imageCtrl.text = url);
                              }
                            },
                            icon: const Icon(
                              Icons.cloud_upload_outlined,
                              size: 17,
                            ),
                            label: const Text('Upload'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: descCtrl,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: 'Description',
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: sizesCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Sizes (optional)',
                          hintText: '1 lb = 2500, 2 lb = 4500 / 4200',
                          helperText:
                              'Format: label = price (or label = price / sale price), comma separated',
                          helperMaxLines: 2,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: flavoursCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Flavours (optional)',
                          hintText: 'Chocolate, Vanilla, Red Velvet, Eggless',
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Occasions',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          for (final o in AppConstants.occasions)
                            FilterChip(
                              label: Text('${o.emoji} ${o.label}'),
                              selected: occasions.contains(o.slug),
                              onSelected: (on) => setDialogState(() => on
                                  ? occasions.add(o.slug)
                                  : occasions.remove(o.slug)),
                            ),
                        ],
                      ),
                      if (pairCandidates.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        const Text(
                          'Frequently bought together (up to 3)',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        const Text(
                          'Leave empty to suggest items from the "Add-ons" category.',
                          style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            for (final x in pairCandidates)
                              FilterChip(
                                label: Text(x.name),
                                selected: paired.contains(x.id),
                                onSelected: (on) => setDialogState(() {
                                  if (!on) {
                                    paired.remove(x.id);
                                  } else if (paired.length < 3) {
                                    paired.add(x.id);
                                  }
                                }),
                              ),
                          ],
                        ),
                      ],
                      CheckboxListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        title: const Text(
                          'Customer can add a message on the cake',
                        ),
                        value: allowsCakeMessage,
                        onChanged: (v) => setDialogState(
                          () => allowsCakeMessage = v ?? false,
                        ),
                      ),
                      CheckboxListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Featured (Bestseller)'),
                        value: isFeatured,
                        onChanged: (v) =>
                            setDialogState(() => isFeatured = v ?? false),
                      ),
                      CheckboxListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        title: const Text('New Arrival'),
                        value: isNewArrival,
                        onChanged: (v) =>
                            setDialogState(() => isNewArrival = v ?? false),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogCtx).pop(),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    final name = nameCtrl.text.trim();
                    final variants = _parseSizes(sizesCtrl.text);
                    var price = double.tryParse(priceCtrl.text.trim()) ?? 0;
                    // With sizes, the base price defaults to the smallest size.
                    if (price <= 0 && variants.isNotEmpty) {
                      price = variants
                          .map((v) => v.price)
                          .reduce((a, b) => a < b ? a : b);
                    }
                    if (name.isEmpty || price <= 0) return;

                    final cat = cats.firstWhere(
                      (c) => c.id == selectedCatId,
                      orElse: () => cats.first,
                    );
                    final slug =
                        existing?.slug ??
                        name.toLowerCase().replaceAll(
                          RegExp(r'[^a-z0-9]+'),
                          '-',
                        );

                    controller.saveProduct(
                      ProductModel(
                        id:
                            existing?.id ??
                            'p-${DateTime.now().millisecondsSinceEpoch}',
                        categoryId: cat.id,
                        categorySlug: cat.slug,
                        categoryName: cat.name,
                        name: name,
                        slug: slug,
                        sku: skuCtrl.text.trim().isEmpty
                            ? 'BB-NEW'
                            : skuCtrl.text.trim(),
                        price: price,
                        salePrice: double.tryParse(saleCtrl.text.trim()),
                        stock: int.tryParse(stockCtrl.text.trim()) ?? 0,
                        imageUrl: imageCtrl.text.trim(),
                        galleryUrls: existing?.galleryUrls ?? const [],
                        variants: variants,
                        flavours: flavoursCtrl.text
                            .split(',')
                            .map((f) => f.trim())
                            .where((f) => f.isNotEmpty)
                            .toList(),
                        allowsCakeMessage: allowsCakeMessage,
                        occasions: occasions.toList(),
                        pairedProductIds: paired.toList(),
                        description: descCtrl.text.trim(),
                        isFeatured: isFeatured,
                        isNewArrival: isNewArrival,
                        servings: servingsCtrl.text.trim(),
                        rating: existing?.rating ?? 5.0,
                        reviewCount: existing?.reviewCount ?? 0,
                      ),
                    );
                    Navigator.of(dialogCtx).pop();
                  },
                  child: const Text('Save Product'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _confirmImport(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Import sample menu?'),
        content: const Text(
          'This adds the built-in Butter Base categories and products '
          '(cupcakes, brownies, cakes, cookies, desserts) to your store. '
          'Sample items with the same ID will be overwritten; your own '
          'products are kept. You can edit or delete anything afterwards.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Import'),
          ),
        ],
      ),
    );
    if (ok == true) await controller.importSampleMenu();
  }

  /// Parses "1 lb = 2500, 2 lb = 4500 / 4200" into variants; skips bad entries.
  static List<ProductVariant> _parseSizes(String raw) {
    final out = <ProductVariant>[];
    for (final part in raw.split(',')) {
      final kv = part.split('=');
      if (kv.length != 2) continue;
      final label = kv[0].trim();
      final prices = kv[1]
          .split('/')
          .map((x) => double.tryParse(x.trim()))
          .toList();
      final price = prices.isNotEmpty ? prices[0] : null;
      if (label.isEmpty || price == null || price <= 0) continue;
      out.add(
        ProductVariant(
          label: label,
          price: price,
          salePrice: prices.length > 1 ? prices[1] : null,
        ),
      );
    }
    return out;
  }
}
