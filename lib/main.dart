// coverage:ignore-file
// The only place that wires the layers together. It opens the real database,
// so it is checked by the integration test, not by unit tests.
import 'package:etc_meisai/application/usecase/route_map/list_operator_colors_uc.dart';
import 'package:etc_meisai/application/usecase/route_map/list_route_map_layers_uc.dart';
import 'package:etc_meisai/application/usecase/route_map/list_route_map_options_uc.dart';
import 'package:etc_meisai/application/usecase/route_map/save_route_map_option_uc.dart';
import 'package:etc_meisai/application/usecase/route_map/list_route_network_uc.dart';
import 'package:etc_meisai/application/usecase/route_map/save_route_map_layer_uc.dart';
import 'package:etc_meisai/application/usecase/route_map/reset_operator_colors_uc.dart';
import 'package:etc_meisai/application/usecase/route_map/save_operator_color_uc.dart';
import 'package:etc_meisai/userinterface/route_map/operator_color_providers.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:etc_meisai/application/usecase/ic_mapping/delete_ic_mapping_uc.dart';
import 'package:etc_meisai/application/usecase/ic_mapping/list_ic_matches_uc.dart';
import 'package:etc_meisai/application/usecase/ic_mapping/save_ic_mapping_uc.dart';
import 'package:etc_meisai/application/usecase/ic_mapping/search_ic_points_uc.dart';
import 'package:etc_meisai/application/usecase/aggregation/aggregate_statements_uc.dart';
import 'package:etc_meisai/application/usecase/route_map/delete_ic_position_uc.dart';
import 'package:etc_meisai/application/usecase/route_map/get_line_route_uc.dart';
import 'package:etc_meisai/application/usecase/route_map/list_route_map_uc.dart';
import 'package:etc_meisai/application/usecase/route_map/save_ic_position_uc.dart';
import 'package:etc_meisai/application/usecase/settings/delete_all_data_uc.dart';
import 'package:etc_meisai/application/usecase/settings/delete_all_statement_lines_uc.dart';
import 'package:etc_meisai/application/usecase/settings/export_data_uc.dart';
import 'package:etc_meisai/application/usecase/settings/import_data_uc.dart';
import 'package:etc_meisai/application/usecase/settings/import_statement_uc.dart';
import 'package:etc_meisai/application/usecase/statements/list_entrance_candidates_uc.dart';
import 'package:etc_meisai/application/usecase/statements/list_statement_lines_uc.dart';
import 'package:etc_meisai/application/usecase/statements/estimate_entrance_at_uc.dart';
import 'package:etc_meisai/application/usecase/statements/save_entrance_uc.dart';
import 'package:etc_meisai/application/usecase/statements/save_line_note_uc.dart';
import 'package:etc_meisai/application/usecase/statements/save_vehicle_number_uc.dart';
import 'package:etc_meisai/infrastructure/repository/database/app_database.dart';
import 'package:etc_meisai/infrastructure/repository/ic_mapping/ic_mapping_repo.dart';
import 'package:etc_meisai/infrastructure/repository/ic_mapping/ic_master_repo.dart';
import 'package:etc_meisai/infrastructure/repository/ic_mapping/vehicle_type_master_repo.dart';
import 'package:etc_meisai/infrastructure/repository/ic_position/ic_position_repo.dart';
import 'package:etc_meisai/infrastructure/repository/operator_color/operator_color_repo.dart';
import 'package:etc_meisai/infrastructure/repository/route_map_layer/route_map_layer_repo.dart';
import 'package:etc_meisai/infrastructure/repository/route_map_option/route_map_option_repo.dart';
import 'package:etc_meisai/infrastructure/repository/settings/app_data_repo.dart';
import 'package:etc_meisai/infrastructure/repository/settings/backup_repo.dart';
import 'package:etc_meisai/infrastructure/repository/settings/statement_repo.dart';
import 'package:etc_meisai/infrastructure/repository/statements/statement_line_repo.dart';
import 'package:etc_meisai/userinterface/app.dart';
import 'package:etc_meisai/userinterface/ic_mapping/ic_mapping_providers.dart';
import 'package:etc_meisai/userinterface/aggregation/aggregation_providers.dart';
import 'package:etc_meisai/userinterface/route_map/route_map_layer_providers.dart';
import 'package:etc_meisai/userinterface/route_map/route_map_providers.dart';
import 'package:etc_meisai/userinterface/route_map/tile_cache.dart';
import 'package:etc_meisai/userinterface/settings/tile_cache_providers.dart';
import 'package:etc_meisai/infrastructure/repository/tile_cache/tile_cache_repo.dart';
import 'package:etc_meisai/application/usecase/settings/clear_tile_cache_uc.dart';
import 'package:etc_meisai/application/usecase/settings/get_tile_cache_size_uc.dart';
import 'package:etc_meisai/userinterface/statements/statement_detail_providers.dart';
import 'package:etc_meisai/userinterface/settings/settings_providers.dart';
import 'package:etc_meisai/userinterface/statements/statement_list_providers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final ios = defaultTargetPlatform == TargetPlatform.iOS;
  if (ios) await LiquidGlassWidgets.initialize();
  final supportPath = await findApplicationSupportPath();
  final tileCache = supportPath == null
      ? null
      : await createTileCache(directory: () async => supportPath);
  final tileCacheRepo = TileCacheRepo(
    directory: supportPath == null ? null : tileCacheFolderOf(supportPath),
  );
  final database = AppDatabase(driftDatabase(name: 'etc_meisai'));
  final statementLines = StatementLineRepo(database);
  final icMaster = IcMasterRepo(
    loadJson: () => rootBundle.loadString('assets/ic_master.json'),
  );
  final vehicleTypes = VehicleTypeMasterRepo(
    loadJson: () => rootBundle.loadString('assets/vehicle_type_master.json'),
  );
  final icMappings = IcMappingRepo(database);
  final icPositions = IcPositionRepo(database);
  final operatorColors = OperatorColorRepo(database);
  final routeMapLayers = RouteMapLayerRepo(database);
  final routeMapOptions = RouteMapOptionRepo(database);
  final appData = AppDataRepo(database);
  final backup = const BackupRepo();

  final app = ProviderScope(
    overrides: [
      tileCacheProvider.overrideWithValue(tileCache),
      getTileCacheSizeUCProvider.overrideWithValue(
        GetTileCacheSizeUC(tileCache: tileCacheRepo),
      ),
      clearTileCacheUCProvider.overrideWithValue(
        ClearTileCacheUC(tileCache: tileCacheRepo),
      ),
      importStatementUCProvider.overrideWithValue(
        ImportStatementUC(
          statement: const StatementRepo(),
          statementLines: statementLines,
        ),
      ),
      deleteAllStatementLinesUCProvider.overrideWithValue(
        DeleteAllStatementLinesUC(statementLines: statementLines),
      ),
      listStatementLinesUCProvider.overrideWithValue(
        ListStatementLinesUC(
          statementLines: statementLines,
          icMaster: icMaster,
          icMappings: icMappings,
          icPositions: icPositions,
          vehicleTypes: vehicleTypes,
        ),
      ),
      listRouteMapUCProvider.overrideWithValue(
        ListRouteMapUC(
          statementLines: statementLines,
          icMaster: icMaster,
          icMappings: icMappings,
          icPositions: icPositions,
          vehicleTypes: vehicleTypes,
        ),
      ),
      listRouteMapOptionsUCProvider.overrideWithValue(
        ListRouteMapOptionsUC(routeMapOptions: routeMapOptions),
      ),
      saveRouteMapOptionUCProvider.overrideWithValue(
        SaveRouteMapOptionUC(routeMapOptions: routeMapOptions),
      ),
      listRouteMapLayersUCProvider.overrideWithValue(
        ListRouteMapLayersUC(routeMapLayers: routeMapLayers),
      ),
      saveRouteMapLayerUCProvider.overrideWithValue(
        SaveRouteMapLayerUC(routeMapLayers: routeMapLayers),
      ),
      listRouteNetworkUCProvider.overrideWithValue(
        ListRouteNetworkUC(icMaster: icMaster),
      ),
      listOperatorColorsUCProvider.overrideWithValue(
        ListOperatorColorsUC(operatorColors: operatorColors),
      ),
      saveOperatorColorUCProvider.overrideWithValue(
        SaveOperatorColorUC(operatorColors: operatorColors),
      ),
      resetOperatorColorsUCProvider.overrideWithValue(
        ResetOperatorColorsUC(operatorColors: operatorColors),
      ),
      saveIcPositionUCProvider.overrideWithValue(
        SaveIcPositionUC(icPositions: icPositions),
      ),
      deleteIcPositionUCProvider.overrideWithValue(
        DeleteIcPositionUC(icPositions: icPositions),
      ),
      aggregateStatementsUCProvider.overrideWithValue(
        AggregateStatementsUC(
          statementLines: statementLines,
          icMaster: icMaster,
          icMappings: icMappings,
          icPositions: icPositions,
        ),
      ),
      estimateEntranceAtUCProvider.overrideWithValue(
        EstimateEntranceAtUC(
          icMaster: icMaster,
          icMappings: icMappings,
          icPositions: icPositions,
        ),
      ),
      exportDataUCProvider.overrideWithValue(
        ExportDataUC(appData: appData, backup: backup),
      ),
      importDataUCProvider.overrideWithValue(
        ImportDataUC(appData: appData, backup: backup),
      ),
      deleteAllDataUCProvider.overrideWithValue(
        DeleteAllDataUC(appData: appData),
      ),
      saveEntranceUCProvider.overrideWithValue(
        SaveEntranceUC(statementLines: statementLines),
      ),
      saveVehicleNumberUCProvider.overrideWithValue(
        SaveVehicleNumberUC(statementLines: statementLines),
      ),
      saveLineNoteUCProvider.overrideWithValue(
        SaveLineNoteUC(statementLines: statementLines),
      ),
      listEntranceCandidatesUCProvider.overrideWithValue(
        ListEntranceCandidatesUC(
          statementLines: statementLines,
          icMaster: icMaster,
          icMappings: icMappings,
          icPositions: icPositions,
        ),
      ),
      getLineRouteUCProvider.overrideWithValue(
        GetLineRouteUC(
          icMaster: icMaster,
          icMappings: icMappings,
          icPositions: icPositions,
        ),
      ),
      listIcMatchesUCProvider.overrideWithValue(
        ListIcMatchesUC(
          statementLines: statementLines,
          icMaster: icMaster,
          icMappings: icMappings,
        ),
      ),
      searchIcPointsUCProvider.overrideWithValue(
        SearchIcPointsUC(icMaster: icMaster),
      ),
      saveIcMappingUCProvider.overrideWithValue(
        SaveIcMappingUC(icMaster: icMaster, icMappings: icMappings),
      ),
      deleteIcMappingUCProvider.overrideWithValue(
        DeleteIcMappingUC(icMappings: icMappings),
      ),
    ],
    child: const EtcMeisaiApp(),
  );
  runApp(ios ? LiquidGlassWidgets.wrap(child: app) : app);
}
