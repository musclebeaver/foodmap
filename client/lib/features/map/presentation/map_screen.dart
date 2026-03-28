import 'dart:async';
import 'package:client/features/group/data/group_repository.dart';
import 'package:client/features/group/domain/group_model.dart';
import 'package:client/features/map/data/naver_map_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:client/features/auth/presentation/auth_provider.dart';
import 'package:flutter_naver_map/flutter_naver_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({super.key});

  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen> {
  late NaverMapController _mapController;
  final Completer<NaverMapController> _controllerCompleter = Completer();
  final TextEditingController _searchController = TextEditingController();
  List<Map<String, dynamic>> _searchResults = [];
  GroupModel? _selectedGroup;
  final Set<NMarker> _markers = {};

  void _loadGroupMarkers() async {
    if (_selectedGroup == null || _selectedGroup!.id == null) return;

    final restaurants = await ref
        .read(naverMapRepositoryProvider)
        .getGroupRestaurants(_selectedGroup!.id!);

    setState(() {
      _markers.clear();
      for (var res in restaurants) {
        final marker = NMarker(
          id: 'res_${res['id']}',
          position: NLatLng(res['latitude'], res['longitude']),
          caption: NOverlayCaption(text: res['name']),
        );
        marker.setOnTapListener((_) {
          final infoWindow = NInfoWindow.onMarker(
              id: marker.info.id, text: '${res['name']}\n${res['address']}');
          marker.openInfoWindow(infoWindow);
        });
        _markers.add(marker);
      }
    });

    if (_markers.isNotEmpty && !kIsWeb) {
      final controller = await _controllerCompleter.future;
      controller.addOverlayAll(_markers);

      // 마커들이 다 보이도록 카메라 이동
      List<NLatLng> points = _markers.map((m) => m.position).toList();
      NLatLng min = points.reduce((a, b) => NLatLng(
          a.latitude < b.latitude ? a.latitude : b.latitude,
          a.longitude < b.longitude ? a.longitude : b.longitude));
      NLatLng max = points.reduce((a, b) => NLatLng(
          a.latitude > b.latitude ? a.latitude : b.latitude,
          a.longitude > b.longitude ? a.longitude : b.longitude));

      final bounds = NLatLngBounds(southWest: min, northEast: max);
      controller.updateCamera(
          NCameraUpdate.fitBounds(bounds, padding: const EdgeInsets.all(50)));
    }
  }

  void _onSearch(String query) async {
    if (query.isEmpty) return;
    final results =
        await ref.read(naverMapRepositoryProvider).searchPlaces(query);
    setState(() {
      _searchResults = results;
    });
  }

  @override
  Widget build(BuildContext context) {
    final groupsAsync = ref.watch(myGroupsProvider);

    return Scaffold(
      appBar: AppBar(
        title: _selectedGroup == null
            ? const Text('맛집 지도', style: TextStyle(fontWeight: FontWeight.bold))
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_selectedGroup!.name,
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold)),
                  const Text('그룹 맛집 보기',
                      style: TextStyle(fontSize: 12, color: Colors.grey)),
                ],
              ),
        actions: [
          groupsAsync.when(
            data: (groups) => PopupMenuButton<GroupModel>(
              icon: const Icon(Icons.filter_list, color: Colors.orange),
              onSelected: (group) {
                setState(() {
                  _selectedGroup = group;
                  _loadGroupMarkers();
                });
              },
              itemBuilder: (context) => groups
                  .map((g) => PopupMenuItem(value: g, child: Text(g.name)))
                  .toList(),
            ),
            loading: () => const SizedBox(),
            error: (_, __) => const SizedBox(),
          ),
          IconButton(
            onPressed: () => ref.read(authProvider.notifier).logout(),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: Column(
        children: [
          // 검색창 영역
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: '맛집 검색 및 그룹 등록...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    setState(() => _searchResults = []);
                  },
                ),
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: Colors.grey[100],
              ),
              onSubmitted: _onSearch,
            ),
          ),
          Expanded(
            child: Stack(
              children: [
                kIsWeb
                    ? const Center(child: Text('지도는 모바일에서만 지원됩니다.'))
                    : NaverMap(
                        options: const NaverMapViewOptions(
                          initialCameraPosition: NCameraPosition(
                            target: NLatLng(37.5665, 126.9780),
                            zoom: 14,
                          ),
                        ),
                        onMapReady: (controller) {
                          _mapController = controller;
                          if (!_controllerCompleter.isCompleted) {
                            _controllerCompleter.complete(controller);
                          }
                          if (_selectedGroup != null) _loadGroupMarkers();
                        },
                      ),
                if (_searchResults.isNotEmpty)
                  Container(
                    color: Colors.white,
                    child: ListView.builder(
                      itemCount: _searchResults.length,
                      itemBuilder: (context, index) {
                        final place = _searchResults[index];
                        final name = place['title']
                            .replaceAll(RegExp(r'<[^>]*>|&[^;]+;'), '');
                        return ListTile(
                          title: Text(name),
                          subtitle: Text(place['address']),
                          trailing: const Icon(Icons.add_circle_outline,
                              color: Colors.orange),
                          onTap: () async {
                            if (_selectedGroup == null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                    content: Text('먼저 상단 필터에서 그룹을 선택해주세요!')),
                              );
                              return;
                            }
                            try {
                              await ref
                                  .read(naverMapRepositoryProvider)
                                  .registerToGroup(_selectedGroup!.id!, place);
                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                      content: Text(
                                          '$name 이(가) ${_selectedGroup!.name}에 등록되었습니다.')),
                                );
                                setState(() => _searchResults = []);
                                _loadGroupMarkers(); // 지도 갱신
                              }
                            } catch (e) {
                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('등록 실패: $e')),
                                );
                              }
                            }
                          },
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
