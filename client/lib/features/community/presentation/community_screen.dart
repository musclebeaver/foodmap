import 'package:client/core/exceptions/data_exception.dart';
import 'package:client/core/widgets/error_view.dart';
import 'package:client/features/community/data/community_repository.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CommunityScreen extends ConsumerWidget {
  const CommunityScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedCategory = ref.watch(selectedCategoryProvider);
    final restaurantsAsync = ref.watch(communityRestaurantsProvider);

    return Scaffold(
      appBar: AppBar(
        title:
            const Text('커뮤니티', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(icon: const Icon(Icons.search), onPressed: () {}),
          IconButton(
              icon: const Icon(Icons.notifications_none), onPressed: () {}),
        ],
      ),
      body: Column(
        children: [
          // 카테고리 필터 칩
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                _buildCategoryChip(ref, '전체', selectedCategory),
                _buildCategoryChip(ref, '한식', selectedCategory),
                _buildCategoryChip(ref, '일식', selectedCategory),
                _buildCategoryChip(ref, '중식', selectedCategory),
                _buildCategoryChip(ref, '양식', selectedCategory),
                _buildCategoryChip(ref, '카페', selectedCategory),
                _buildCategoryChip(ref, '기타', selectedCategory),
              ],
            ),
          ),
          const Divider(height: 1),
          // 맛집 피드 리스트
          Expanded(
            child: restaurantsAsync.when(
              data: (restaurants) {
                if (restaurants.isEmpty) {
                  return const Center(child: Text('해당 카테고리의 맛집이 없습니다.'));
                }
                return RefreshIndicator(
                  onRefresh: () =>
                      ref.refresh(communityRestaurantsProvider.future),
                  child: ListView.separated(
                    itemCount: restaurants.length,
                    separatorBuilder: (context, index) =>
                        const Divider(height: 1),
                    itemBuilder: (context, index) {
                      return _buildRestaurantItem(restaurants[index]);
                    },
                  ),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) {
                final message = err is DioException
                    ? DataException.fromDioError(err).message
                    : '맛집 정보를 불러올 수 없습니다.';
                return ErrorView(
                  message: message,
                  onRetry: () => ref.refresh(communityRestaurantsProvider),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showCreateRestaurantDialog(context, ref),
        backgroundColor: Colors.orange,
        child: const Icon(Icons.edit, color: Colors.white),
      ),
    );
  }

  void _showCreateRestaurantDialog(BuildContext context, WidgetRef ref) {
    final nameController = TextEditingController();
    final addressController = TextEditingController();
    String selectedCategory = '한식';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
              left: 20,
              right: 20,
              top: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('새 맛집 등록',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                    labelText: '식당 이름', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: addressController,
                decoration: const InputDecoration(
                    labelText: '주소', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: selectedCategory,
                decoration: const InputDecoration(
                    labelText: '카테고리', border: OutlineInputBorder()),
                items: ['한식', '일식', '중식', '양식', '카페', '기타']
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (val) =>
                    setModalState(() => selectedCategory = val!),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () async {
                  if (nameController.text.isNotEmpty &&
                      addressController.text.isNotEmpty) {
                    try {
                      await ref
                          .read(communityRepositoryProvider)
                          .createRestaurant(
                            name: nameController.text,
                            address: addressController.text,
                            category: selectedCategory,
                          );
                      if (context.mounted) {
                        Navigator.pop(context);
                        ref.invalidate(communityRestaurantsProvider);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('맛집이 등록되었습니다!')),
                        );
                      }
                    } catch (e) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('등록 실패: $e')),
                        );
                      }
                    }
                  }
                },
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(56),
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                ),
                child: const Text('등록하기'),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryChip(
      WidgetRef ref, String label, String selectedCategory) {
    final isSelected = label == selectedCategory;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (selected) {
          if (selected) {
            ref.read(selectedCategoryProvider.notifier).state = label;
          }
        },
        selectedColor: Colors.orange,
        labelStyle: TextStyle(
          color: isSelected ? Colors.white : Colors.black,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
    );
  }

  Widget _buildRestaurantThumbnail(CommunityRestaurantModel restaurant) {
    IconData icon;
    Color bgColor;

    switch (restaurant.category) {
      case '한식':
        icon = Icons.rice_bowl_outlined;
        bgColor = Colors.orange[50]!;
        break;
      case '일식':
        icon = Icons.set_meal_outlined;
        bgColor = Colors.blue[50]!;
        break;
      case '중식':
        icon = Icons.ramen_dining_outlined;
        bgColor = Colors.red[50]!;
        break;
      case '양식':
        icon = Icons.local_pizza_outlined;
        bgColor = Colors.yellow[50]!;
        break;
      case '카페':
        icon = Icons.local_cafe_outlined;
        bgColor = Colors.brown[50]!;
        break;
      default:
        icon = Icons.restaurant_menu;
        bgColor = Colors.grey[100]!;
    }

    return Container(
      width: 100,
      height: 100,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.black12, width: 0.5),
      ),
      child: Icon(icon, color: Colors.black54, size: 40),
    );
  }

  Widget _buildRestaurantItem(CommunityRestaurantModel restaurant) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildRestaurantThumbnail(restaurant),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  restaurant.name,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  '${restaurant.address} · ${restaurant.creatorNickname}',
                  style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                ),
                const SizedBox(height: 4),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    restaurant.category,
                    style: const TextStyle(
                        color: Colors.orange,
                        fontSize: 11,
                        fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Icon(Icons.favorite_border,
                        size: 16, color: Colors.grey[600]),
                    const SizedBox(width: 2),
                    Text('0', style: TextStyle(color: Colors.grey[600])),
                    const SizedBox(width: 8),
                    Icon(Icons.comment_outlined,
                        size: 16, color: Colors.grey[600]),
                    const SizedBox(width: 2),
                    Text('0', style: TextStyle(color: Colors.grey[600])),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
