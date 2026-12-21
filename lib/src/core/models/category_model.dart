/// Bakery category DTO (matches Firestore `categories` schema and shopify-custom).
class CategoryModel {
  const CategoryModel({
    required this.id,
    required this.name,
    required this.slug,
    required this.imageUrl,
    this.description = '',
    this.sortOrder = 0,
    this.parentId,
    this.isActive = true,
  });

  final String id;
  final String name;
  final String slug;
  final String imageUrl;
  final String description;
  final int sortOrder;
  final String? parentId;
  final bool isActive;

  factory CategoryModel.fromMap(Map<String, dynamic> map, {String? id}) {
    return CategoryModel(
      id: id ?? (map['id']?.toString() ?? ''),
      name: map['name']?.toString() ?? '',
      slug: map['slug']?.toString() ?? '',
      imageUrl: map['imageUrl']?.toString() ?? '',
      description: map['description']?.toString() ?? '',
      sortOrder: (map['sortOrder'] as num?)?.toInt() ?? 0,
      parentId: map['parentId']?.toString(),
      isActive: map['isActive'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'slug': slug,
        'imageUrl': imageUrl,
        'description': description,
        'sortOrder': sortOrder,
        'parentId': parentId,
        'isActive': isActive,
      };
}
