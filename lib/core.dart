import 'package:appwrite/appwrite.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ppvdigital/app/capacitacao/financas/financas_controller.dart';
import 'package:ppvdigital/app/capacitacao/tarefas_habitos/calendario_controller.dart';
import 'package:ppvdigital/app/capacitacao/tarefas_habitos/categorias_controller.dart';
import 'package:ppvdigital/app/capacitacao/tarefas_habitos/historico_controller.dart';
import 'package:ppvdigital/app/capacitacao/tarefas_habitos/tarefas_habitos_controller.dart';
import 'package:ppvdigital/app/capacitacao/tarefas_habitos/tarefas_habitos_layout.dart';
import 'package:ppvdigital/app/login/login_controller.dart';
import 'package:ppvdigital/controllers/backup_controller.dart';
import 'package:ppvdigital/controllers/theme_controller.dart';
import 'package:ppvdigital/models/local/app_database.dart';
import 'package:ppvdigital/repositories/appwrite_financas_repository.dart';
import 'package:ppvdigital/repositories/appwrite_tarefa_habito_repository.dart';
import 'package:ppvdigital/repositories/drift_financas_repository.dart';
import 'package:ppvdigital/repositories/drift_tarefa_habito_repository.dart';
import 'package:ppvdigital/repositories/financas_repository.dart';
import 'package:ppvdigital/repositories/tarefa_habito_repository.dart';
import 'package:ppvdigital/services/appwrite_realtime_service.dart';
import 'package:ppvdigital/services/backup/backup_service.dart';
import 'package:ppvdigital/services/backup/google_drive_backup_service.dart';
import 'package:ppvdigital/services/backup/restore_service.dart';

extension HexColor on Color {
  /// String is in the format "aabbcc" or "ffaabbcc" with an optional leading "#".
  static Color fromHex(String hexString) {
    final buffer = StringBuffer();
    if (hexString.length == 6 || hexString.length == 7) buffer.write('ff');
    buffer.write(hexString.replaceFirst('#', ''));
    return Color(int.parse(buffer.toString(), radix: 16));
  }

  /// Prefixes a hash sign if [leadingHashSign] is set to `true` (default is `true`).
  String toHex({bool leadingHashSign = true}) =>
      '${leadingHashSign ? '#' : ''}'
      '${(a * 255.0).round().clamp(0, 255).toRadixString(16).padLeft(2, '0')}'
      '${(r * 255.0).round().clamp(0, 255).toRadixString(16).padLeft(2, '0')}'
      '${(g * 255.0).round().clamp(0, 255).toRadixString(16).padLeft(2, '0')}'
      '${(b * 255.0).round().clamp(0, 255).toRadixString(16).padLeft(2, '0')}';
}

class Core {
  factory Core() {
    return instance;
  }
  Core._internal();

  static final Core instance = Core._internal();

  // Appwrite Connection parameters
  static const String endpoint = 'https://appwrite.wladapps.com/v1';
  static const String projectId = '6a46a08b0009901f8788';

  // Google Drive OAuth Configuration
  static const String defaultGoogleClientId = String.fromEnvironment(
    'GOOGLE_CLIENT_ID',
  );

  // Appwrite Database parameters
  static const String databaseId = '671f6e1600022832cba5';

  // Appwrite Collection / Table IDs
  static const String tableTransacoes = '671f7a6f000cb3ab17b9';
  static const String tableContas = '671f7aa70014dda7507c';
  static const String tableTarefasEHabitos = '671f864f0023d1c27de8';
  static const String tableCategoriasTarefasHabitos = '671f8803003d7d827ea8';
  static const String tableHistoricoTarefasHabitos = '6741f10d000d985e4af9';
  static const String tableTarefasHabitosQtds = '674cfd5e001a6582741e';
  static const String tableCategoriasTransacoes = 'categorias_transacoes';
  static const String tableTransacaoRecorrencias = 'transacao_recorrencia';
  static const String tableDivisaoTransacoes = 'divisao_transacoes';
  static const String tableContatos = 'contatos';
  static const String tableCartoesCredito = 'cartoes_credito';
  static const String tableFaturas = 'faturas';

  static Client client = Client().setEndpoint(endpoint).setProject(projectId);
  static Databases databases = Databases(client);
  static TablesDB tablesDB = TablesDB(client);

  static GetIt get getIt => GetIt.instance;

  static AppDatabase get database => getIt<AppDatabase>();
  static TarefaHabitoRepository get tarefaHabitoRepository =>
      getIt<TarefaHabitoRepository>();
  static TarefasHabitosController get tarefasHabitosController =>
      getIt<TarefasHabitosController>();
  static FinancasRepository get financasRepository =>
      getIt<FinancasRepository>();
  static FinancasController get financasController =>
      getIt<FinancasController>();

  static LoginController get loginController => getIt<LoginController>();
  static LoginController? get maybeLoginController =>
      getIt.isRegistered<LoginController>() ? getIt<LoginController>() : null;
  static HistoricoController get historicoController =>
      getIt<HistoricoController>();
  static CalendarioController get calendarioController =>
      getIt<CalendarioController>();
  static CategoriasController get categoriasController =>
      getIt<CategoriasController>();
  static ThemeController get themeController => getIt<ThemeController>();
  static CategoriasController? get maybeCategoriasController =>
      getIt.isRegistered<CategoriasController>()
      ? getIt<CategoriasController>()
      : null;

  static TarefasHabitosController? get maybeTarefasHabitosController =>
      getIt.isRegistered<TarefasHabitosController>()
      ? getIt<TarefasHabitosController>()
      : null;

  static TarefaHabitoRepository? get maybeTarefaHabitoRepository =>
      getIt.isRegistered<TarefaHabitoRepository>()
      ? getIt<TarefaHabitoRepository>()
      : null;
  static AppwriteRealtimeService get realtimeService =>
      getIt<AppwriteRealtimeService>();
  static AppwriteRealtimeService? get maybeRealtimeService =>
      getIt.isRegistered<AppwriteRealtimeService>()
      ? getIt<AppwriteRealtimeService>()
      : null;

  static BackupController get backupController => getIt<BackupController>();
  static BackupService get backupService => getIt<BackupService>();
  static RestoreService get restoreService => getIt<RestoreService>();
  static GoogleDriveBackupService get googleDriveBackupService =>
      getIt<GoogleDriveBackupService>();

  static void initialize(AppDatabase dbInstance) {
    if (!getIt.isRegistered<AppDatabase>()) {
      getIt.registerSingleton<AppDatabase>(dbInstance);

      getIt.registerSingleton<AppwriteRealtimeService>(
        AppwriteRealtimeService(client),
      );

      getIt.registerSingleton<TarefaHabitoRepository>(
        DriftTarefaHabitoRepository(
          database: dbInstance,
          remoteRepository: AppwriteTarefaHabitoRepository(databases),
        ),
      );
      getIt.registerSingleton<TarefasHabitosController>(
        TarefasHabitosController(getIt<TarefaHabitoRepository>()),
      );

      getIt.registerSingleton<FinancasRepository>(
        DriftFinancasRepository(
          database: dbInstance,
          remoteRepository: AppwriteFinancasRepository(databases),
        ),
      );
      getIt.registerSingleton<FinancasController>(
        FinancasController(getIt<FinancasRepository>()),
      );

      getIt.registerSingleton<LoginController>(LoginController());
      getIt.registerSingleton<HistoricoController>(HistoricoController());
      getIt.registerSingleton<CalendarioController>(CalendarioController());
      getIt.registerSingleton<CategoriasController>(CategoriasController());

      final themeCtrl = ThemeController(dbInstance);
      themeCtrl.loadSettings();
      getIt.registerSingleton<ThemeController>(themeCtrl);

      getIt.registerSingleton<BackupService>(
        BackupService(tablesDB: tablesDB, localDatabase: dbInstance),
      );
      getIt.registerSingleton<RestoreService>(
        RestoreService(tablesDB: tablesDB, localDatabase: dbInstance),
      );
      getIt.registerSingleton<GoogleDriveBackupService>(
        GoogleDriveBackupService(
          clientId: defaultGoogleClientId.isNotEmpty
              ? defaultGoogleClientId
              : null,
        ),
      );

      final backupCtrl = BackupController(
        backupService: getIt<BackupService>(),
        restoreService: getIt<RestoreService>(),
        googleDriveService: getIt<GoogleDriveBackupService>(),
        database: dbInstance,
        loginController: getIt<LoginController>(),
      );
      backupCtrl.loadSettings();
      getIt.registerSingleton<BackupController>(backupCtrl);
    }
  }

  static void resetAllControllers() {
    if (getIt.isRegistered<AppwriteRealtimeService>()) {
      getIt<AppwriteRealtimeService>().stopSubscription();
    }
    if (getIt.isRegistered<FinancasController>()) {
      getIt<FinancasController>().reset();
    }
    if (getIt.isRegistered<TarefasHabitosController>()) {
      getIt<TarefasHabitosController>().reset();
    }
    if (getIt.isRegistered<HistoricoController>()) {
      getIt<HistoricoController>().reset();
    }
    if (getIt.isRegistered<CalendarioController>()) {
      getIt<CalendarioController>().reset();
    }
    if (getIt.isRegistered<CategoriasController>()) {
      getIt<CategoriasController>().reset();
    }
    if (getIt.isRegistered<BackupController>()) {
      getIt<BackupController>().reset();
    }
  }

  static GlobalKey<TarefasPageState> globalKey = GlobalKey<TarefasPageState>();
  static const String appVersion = 'b0.36.0+1';
}
