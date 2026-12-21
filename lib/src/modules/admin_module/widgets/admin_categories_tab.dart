import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/common/widgets/bakery_image.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/models/category_model.dart';
import '../controller/admin_controller.dart';

/// Admin Categories management tab matching shopify-custom admin/categories.blade.php.
class AdminCategoriesTab extends StatelessWidget {
  const AdminCategoriesTab({super.key, required this.controller});

  final AdminController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final list = controller.categories;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: ElevatedButton.icon(
              onPressed: () => _openCategoryDialog(context, null),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Add Category'),
            ),
          ),
          const SizedBox(height: 18),
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
            ),
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: list.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final c = list[index];
                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 10,
                  ),
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: BakeryImage(
                      source: c.imageUrl,
                      width: 52,
                      height: 52,
                    ),
                  ),
                  title: Text(
                    c.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.espresso,
                    ),
                  ),
                  subtitle: Text(
                    '/${c.slug}  •  ${c.description}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12.5),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextButton(
                        onPressed: () => _openCategoryDialog(context, c),
                        child: const Text('Edit'),
                      ),
                      TextButton(
                        onPressed: () => controller.deleteCategory(c),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.error,
                        ),
                        child: const Text('Delete'),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      );
    });
  }

  Future<void> _openCategoryDialog(
    BuildContext context,
    CategoryModel? existing,
  ) async {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final slugCtrl = TextEditingController(text: existing?.slug ?? '');
    final imageCtrl = TextEditingController(
      text: existing?.imageUrl ?? 'assets/images/cat_cakes.jpg',
    );
    final descCtrl = TextEditingController(text: existing?.description ?? '');

    await showDialog<void>(
      context: context,
      builder: (dialogCtx) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          title: Text(existing == null ? 'Add Category' : 'Edit Category'),
          content: SizedBox(
            width: 420,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Name *'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: slugCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Slug (e.g. macarons)',
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: imageCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Image URL (Firebase Storage / asset)',
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton.icon(
                      onPressed: () async {
                        final url =
                            await controller.pickAndUploadImage('categories');
                        if (url != null) {
                          imageCtrl.text = url;
                        }
                      },
                      icon: const Icon(Icons.cloud_upload_outlined, size: 17),
                      label: const Text('Upload'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: descCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(labelText: 'Description'),
                ),
              ],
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
                if (name.isEmpty) return;
                final slug = slugCtrl.text.trim().isEmpty
                    ? name.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '-')
                    : slugCtrl.text.trim();
                controller.saveCategory(
                  CategoryModel(
                    id: existing?.id ??
                        'cat-${DateTime.now().millisecondsSinceEpoch}',
                    name: name,
                    slug: slug,
                    imageUrl: imageCtrl.text.trim(),
                    description: descCtrl.text.trim(),
                    sortOrder:
                        existing?.sortOrder ?? controller.categories.length + 1,
                  ),
                );
                Navigator.of(dialogCtx).pop();
              },
              child: const Text('Save Category'),
            ),
          ],
        );
      },
    );
  }
}
