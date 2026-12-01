import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:runmares/app/theme/app_colors.dart';
import 'package:runmares/core/constants/app_spacing.dart';
import 'package:runmares/core/widgets/map_style.dart';
import 'package:runmares/core/widgets/route_map.dart';
import 'package:runmares/features/smart_routes/data/repositories/smart_route_repository_impl.dart';
import 'package:runmares/features/smart_routes/domain/smart_route.dart';
import 'package:runmares/features/smart_routes/domain/usecases/generate_smart_routes_usecase.dart';
import 'package:runmares/features/smart_routes/presenter/widgets/smart_route_card.dart';

class SmartRouteSelectionPage extends StatefulWidget {
  const SmartRouteSelectionPage({super.key});

  @override
  State<SmartRouteSelectionPage> createState() =>
      _SmartRouteSelectionPageState();
}

class _SmartRouteSelectionPageState extends State<SmartRouteSelectionPage> {
  final GenerateSmartRoutesUseCase _useCase =
      GenerateSmartRoutesUseCase(SmartRouteRepositoryImpl());

  static const LatLng _defaultCenter = LatLng(-23.587, -46.657);

  double _selectedDistanceKm = 5.0;
  bool _isNightMode = false;
  bool _isLoading = false;
  List<SmartRoute> _routes = [];
  SmartRoute? _selectedRoute;

  @override
  void initState() {
    super.initState();
    _generateRoutes();
  }

  Future<void> _generateRoutes() async {
    setState(() => _isLoading = true);
    try {
      final routes = await _useCase(
        startLatitude: _defaultCenter.latitude,
        startLongitude: _defaultCenter.longitude,
        targetDistanceKm: _selectedDistanceKm,
        isNightMode: _isNightMode,
      );
      if (mounted) {
        setState(() {
          _routes = routes;
          _selectedRoute = routes.isNotEmpty ? routes.first : null;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gerar Rota Inteligente & Segura'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.screenPadding,
              vertical: 8,
            ),
            child: Row(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [3.0, 5.0, 10.0].map((dist) {
                        final isSel = _selectedDistanceKm == dist;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text('${dist.round()} km'),
                            selected: isSel,
                            onSelected: (selected) {
                              if (selected) {
                                setState(() => _selectedDistanceKm = dist);
                                _generateRoutes();
                              }
                            },
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
                IconButton.filledTonal(
                  icon: Icon(
                    _isNightMode
                        ? Icons.nightlight_round
                        : Icons.wb_sunny_rounded,
                  ),
                  tooltip: _isNightMode ? 'Modo Noturno' : 'Modo Diurno',
                  onPressed: () {
                    setState(() => _isNightMode = !_isNightMode);
                    _generateRoutes();
                  },
                ),
              ],
            ),
          ),
          Expanded(
            child: Stack(
              children: [
                RouteMap(
                  segments: _selectedRoute != null
                      ? [_selectedRoute!.waypoints]
                      : const [],
                  fitRoute: true,
                  style: MapStyle.dark,
                ),
                if (_isLoading)
                  Container(
                    color: Colors.black45,
                    child: const Center(
                      child: CircularProgressIndicator(),
                    ),
                  ),
              ],
            ),
          ),
          if (_routes.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(AppSpacing.screenPadding),
              color: theme.colorScheme.surface,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final route in _routes) ...[
                    SmartRouteCard(
                      route: route,
                      isSelected: _selectedRoute?.id == route.id,
                      onTap: () => setState(() => _selectedRoute = route),
                    ),
                    const SizedBox(height: 8),
                  ],
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 52,
                    child: FilledButton.icon(
                      onPressed: () {
                        context.go('/recording');
                      },
                      icon: const Icon(Icons.play_arrow_rounded),
                      label: const Text(
                        'Iniciar Treino nesta Rota',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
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
