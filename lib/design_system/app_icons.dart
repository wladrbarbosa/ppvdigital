import 'package:material_ui/material_ui.dart';
import 'package:ppvdigital/design_system/material_icons_catalog.g.dart';

/// Estilos visuais disponíveis no catálogo completo do Material Icons.
enum AppIconStyle {
  all('Todos'),
  filled('Padrão'),
  outlined('Contorno'),
  rounded('Arredondado'),
  sharp('Afiado');

  AppIconStyle(this.label);

  /// Rótulo exibido na interface do seletor de ícones.
  final String label;
}

/// Catálogo completo e utilitários de resolução e busca para os ícones Material
/// usados nas categorias de Finanças e Tarefas/Hábitos.
abstract final class AppIcons {
  /// Mapa completo de todos os ícones Material (padrão, contorno, arredondado e afiado).
  static const Map<String, IconData> allIcons = kMaterialIconsMap;

  /// Quantidade total de ícones disponíveis no catálogo.
  static int get totalCount => kMaterialIconsMap.length;

  /// Ícones sugeridos em destaque para categorias financeiras.
  static const List<String> featuredFinanceIcons = <String>[
    'monetization_on',
    'shopping_cart',
    'restaurant',
    'directions_car',
    'home',
    'medical_services',
    'school',
    'work',
    'account_balance',
    'category',
    'savings',
    'credit_card',
    'payments',
    'receipt_long',
    'local_gas_station',
    'flight',
  ];

  /// Ícones sugeridos em destaque para categorias de tarefas e hábitos.
  static const List<String> featuredTaskHabitIcons = <String>[
    'category',
    'task_alt',
    'star',
    'fitness_center',
    'menu_book',
    'work',
    'home',
    'self_improvement',
    'water_drop',
    'bedtime',
    'restaurant',
    'directions_run',
    'code',
    'music_note',
    'favorite',
    'school',
  ];

  static final Map<AppIconStyle, List<MapEntry<String, IconData>>> _styleCache =
      <AppIconStyle, List<MapEntry<String, IconData>>>{};

  static const Map<String, List<String>> _ptBrSynonyms = <String, List<String>>{
    'agua': <String>['water', 'drop', 'local_drink'],
    'alimento': <String>['restaurant', 'food', 'lunch', 'dinner', 'fastfood'],
    'alimentacao': <String>['restaurant', 'food', 'lunch', 'dinner', 'fastfood'],
    'aluguel': <String>['home', 'apartment', 'house', 'key'],
    'animal': <String>['pets', 'cruelty_free'],
    'ar': <String>['air', 'ac_unit', 'wind'],
    'arte': <String>['palette', 'brush', 'color_lens', 'draw'],
    'aviao': <String>['flight', 'airplanemode'],
    'banco': <String>['account_balance', 'savings', 'assured_workload'],
    'banho': <String>['shower', 'bathtub'],
    'bebida': <String>['local_bar', 'local_cafe', 'wine', 'liquor', 'drink'],
    'beleza': <String>['spa', 'face', 'content_cut', 'brush'],
    'bicicleta': <String>['pedal_bike', 'directions_bike', 'bike'],
    'cafe': <String>['coffee', 'local_cafe', 'free_breakfast'],
    'calendario': <String>['calendar', 'event', 'date_range', 'today'],
    'caminhada': <String>['directions_walk', 'hiking'],
    'carro': <String>['directions_car', 'car', 'local_taxi', 'commute'],
    'cartao': <String>['credit_card', 'card', 'payment'],
    'casa': <String>['home', 'house', 'cottage', 'apartment', 'living'],
    'celular': <String>['smartphone', 'phone_android', 'phone_iphone'],
    'chave': <String>['key', 'vpn_key'],
    'cinema': <String>['movie', 'theaters', 'local_movies'],
    'clima': <String>['wb_sunny', 'cloud', 'umbrella', 'thermostat'],
    'codigo': <String>['code', 'terminal', 'developer_mode'],
    'combustivel': <String>['local_gas_station', 'ev_station', 'oil'],
    'comida': <String>['restaurant', 'fastfood', 'lunch_dining', 'food'],
    'compra': <String>['shopping', 'store', 'local_mall'],
    'compras': <String>['shopping_cart', 'shopping_bag', 'storefront'],
    'computador': <String>['computer', 'laptop', 'desktop_windows'],
    'conta': <String>['receipt', 'payments', 'account_balance_wallet'],
    'contas': <String>['receipt_long', 'payments', 'request_quote'],
    'coracao': <String>['favorite', 'heart'],
    'corrida': <String>['directions_run', 'sprint'],
    'cozinha': <String>['kitchen', 'cooking', 'blender', 'microwave'],
    'crianca': <String>['child_care', 'stroller', 'toys'],
    'curso': <String>['school', 'menu_book', 'cast_for_education'],
    'dinheiro': <String>['monetization_on', 'attach_money', 'payments', 'money'],
    'doacao': <String>['volunteer_activism', 'favorite', 'handshake'],
    'dormir': <String>['bedtime', 'hotel', 'bed', 'nights_stay'],
    'economia': <String>['savings', 'piggy', 'trending_up'],
    'educacao': <String>['school', 'menu_book', 'library_books'],
    'energia': <String>['bolt', 'electric_bolt', 'flash_on', 'power'],
    'escola': <String>['school', 'backpack', 'class'],
    'esporte': <String>['sports', 'fitness_center', 'directions_run'],
    'estrela': <String>['star', 'grade', 'auto_awesome'],
    'estudo': <String>['school', 'menu_book', 'auto_stories', 'book'],
    'estudos': <String>['school', 'menu_book', 'auto_stories', 'library_books'],
    'exercicio': <String>['fitness_center', 'directions_run', 'sports'],
    'faculdade': <String>['school', 'history_edu'],
    'familia': <String>['family_restroom', 'groups', 'home', 'child_care'],
    'farmacia': <String>['medication', 'local_pharmacy', 'vaccines'],
    'ferramenta': <String>['build', 'handyman', 'construction'],
    'festa': <String>['celebration', 'cake', 'party'],
    'filme': <String>['movie', 'theaters', 'live_tv'],
    'financas': <String>['monetization_on', 'account_balance', 'payments', 'savings'],
    'fogo': <String>['local_fire_department', 'whatshot'],
    'foto': <String>['photo_camera', 'camera', 'image'],
    'fute': <String>['sports_soccer'],
    'futebol': <String>['sports_soccer'],
    'gas': <String>['local_gas_station', 'propane'],
    'gasolina': <String>['local_gas_station', 'ev_station'],
    'gasto': <String>['shopping_cart', 'payments', 'money_off', 'receipt'],
    'habito': <String>['task_alt', 'repeat', 'star', 'self_improvement'],
    'hospital': <String>['local_hospital', 'medical_services', 'emergency'],
    'igreja': <String>['church', 'temple'],
    'imposto': <String>['receipt_long', 'request_quote', 'gavel', 'account_balance'],
    'internet': <String>['wifi', 'router', 'public', 'language'],
    'investimento': <String>['trending_up', 'show_chart', 'candlestick_chart', 'savings'],
    'jantar': <String>['dinner_dining', 'restaurant'],
    'jogo': <String>['sports_esports', 'videogame_asset', 'casino'],
    'jogos': <String>['sports_esports', 'videogame_asset'],
    'lazer': <String>['weekend', 'sports_esports', 'movie', 'beach_access'],
    'leitura': <String>['menu_book', 'auto_stories', 'chrome_reader_mode'],
    'limpeza': <String>['cleaning_services', 'dry_cleaning', 'wash'],
    'livro': <String>['menu_book', 'book', 'library_books', 'auto_stories'],
    'loja': <String>['store', 'storefront', 'local_mall'],
    'luz': <String>['lightbulb', 'wb_incandescent', 'bolt'],
    'manutencao': <String>['build', 'handyman', 'plumbing', 'engineering'],
    'medico': <String>['medical_services', 'local_hospital', 'stethoscope', 'healing'],
    'meditacao': <String>['self_improvement', 'spa'],
    'mercado': <String>['shopping_cart', 'local_grocery_store', 'store'],
    'meta': <String>['flag', 'track_changes', 'emoji_events', 'star'],
    'moradia': <String>['home', 'house', 'apartment'],
    'moto': <String>['two_wheeler', 'motorcycle'],
    'musica': <String>['music_note', 'headphones', 'album', 'piano'],
    'natureza': <String>['park', 'forest', 'eco', 'spa'],
    'nota': <String>['note', 'receipt', 'description', 'sticky_note_2'],
    'onibus': <String>['directions_bus', 'departure_board'],
    'pagamento': <String>['payments', 'payment', 'credit_card', 'paid'],
    'pao': <String>['bakery_dining', 'breakfast_dining'],
    'passeio': <String>['park', 'directions_walk', 'attractions'],
    'pet': <String>['pets', 'cruelty_free'],
    'pets': <String>['pets'],
    'pizza': <String>['local_pizza'],
    'planta': <String>['yard', 'local_florist', 'spa', 'eco'],
    'praia': <String>['beach_access', 'surfing'],
    'presente': <String>['card_giftcard', 'redeem'],
    'projeto': <String>['work', 'folder', 'rocket_launch', 'architecture'],
    'receita': <String>['trending_up', 'attach_money', 'monetization_on', 'payments'],
    'relogio': <String>['schedule', 'access_time', 'timer', 'alarm', 'watch'],
    'remedio': <String>['medication', 'healing', 'vaccines'],
    'restaurante': <String>['restaurant', 'restaurant_menu', 'dining'],
    'roupa': <String>['checkroom', 'dry_cleaning'],
    'roupas': <String>['checkroom', 'dry_cleaning', 'shopping_bag'],
    'salario': <String>['payments', 'monetization_on', 'account_balance_wallet', 'work'],
    'saude': <String>['medical_services', 'favorite', 'health_and_safety', 'healing', 'monitor_heart'],
    'seguro': <String>['shield', 'verified_user', 'security', 'health_and_safety'],
    'sol': <String>['wb_sunny', 'light_mode'],
    'sono': <String>['bedtime', 'hotel', 'bed'],
    'supermercado': <String>['shopping_cart', 'local_grocery_store'],
    'tarefa': <String>['task_alt', 'check_circle', 'assignment', 'checklist'],
    'tarefas': <String>['checklist', 'task_alt', 'assignment'],
    'tecnologia': <String>['devices', 'computer', 'memory', 'smartphone'],
    'telefone': <String>['phone', 'call', 'smartphone'],
    'tempo': <String>['schedule', 'timer', 'hourglass', 'access_time'],
    'trabalho': <String>['work', 'business_center', 'laptop', 'badge'],
    'transporte': <String>['directions_car', 'directions_bus', 'train', 'commute'],
    'treino': <String>['fitness_center', 'sports_gymnastics', 'directions_run'],
    'trem': <String>['train', 'directions_railway', 'subway'],
    'uber': <String>['local_taxi', 'directions_car'],
    'viagem': <String>['flight', 'luggage', 'card_travel', 'explore', 'beach_access'],
    'vida': <String>['favorite', 'eco', 'self_improvement'],
  };

  /// Resolve um nome de ícone para o [IconData] correspondente no catálogo,
  /// retornando [fallback] caso [name] seja nulo, vazio ou desconhecido.
  static IconData resolve(
    String? name, {
    IconData fallback = Icons.category,
  }) {
    if (name == null || name.isEmpty) {
      return fallback;
    }
    return kMaterialIconsMap[name] ?? fallback;
  }

  /// Tenta resolver [name] retornando `null` se não existir no catálogo.
  static IconData? tryResolve(String? name) {
    if (name == null || name.isEmpty) {
      return null;
    }
    return kMaterialIconsMap[name];
  }

  /// Verifica se [name] existe no catálogo completo de ícones.
  static bool contains(String? name) {
    return name != null && kMaterialIconsMap.containsKey(name);
  }

  /// Identifica o estilo visual de um ícone a partir do seu identificador.
  static AppIconStyle styleOf(String name) {
    if (name.endsWith('_outlined')) {
      return AppIconStyle.outlined;
    }
    if (name.endsWith('_rounded')) {
      return AppIconStyle.rounded;
    }
    if (name.endsWith('_sharp')) {
      return AppIconStyle.sharp;
    }
    return AppIconStyle.filled;
  }

  /// Formata o identificador técnico do ícone para exibição amigável na UI.
  static String formatLabel(String name) {
    if (name.endsWith('_outlined')) {
      final base = name.substring(0, name.length - '_outlined'.length);
      return '${base.replaceAll('_', ' ')} (contorno)';
    }
    if (name.endsWith('_rounded')) {
      final base = name.substring(0, name.length - '_rounded'.length);
      return '${base.replaceAll('_', ' ')} (arredondado)';
    }
    if (name.endsWith('_sharp')) {
      final base = name.substring(0, name.length - '_sharp'.length);
      return '${base.replaceAll('_', ' ')} (afiado)';
    }
    return name.replaceAll('_', ' ');
  }

  /// Retorna a lista em cache de pares `(nome, IconData)` filtrada por [style].
  static List<MapEntry<String, IconData>> entriesForStyle(AppIconStyle style) {
    return _styleCache.putIfAbsent(style, () {
      if (style == AppIconStyle.all) {
        return List<MapEntry<String, IconData>>.unmodifiable(
          kMaterialIconsMap.entries,
        );
      }
      return List<MapEntry<String, IconData>>.unmodifiable(
        kMaterialIconsMap.entries.where((entry) => styleOf(entry.key) == style),
      );
    });
  }

  /// Pesquisa ícones no catálogo por [query] (suporta termos em inglês, PT-BR,
  /// acentos opcionais e múltiplos tokens) e filtra por [style].
  static List<MapEntry<String, IconData>> search({
    String query = '',
    AppIconStyle style = AppIconStyle.all,
  }) {
    final entries = entriesForStyle(style);
    final normalizedQuery = _normalize(query);
    if (normalizedQuery.isEmpty) {
      return entries;
    }

    final tokens = normalizedQuery
        .split(RegExp(r'[\s_]+'))
        .where((t) => t.isNotEmpty)
        .toList(growable: false);
    if (tokens.isEmpty) {
      return entries;
    }

    final List<List<String>> tokenCandidates = tokens
        .map(_expandTokenCandidates)
        .toList(growable: false);

    return entries.where((entry) {
      final keyLower = entry.key.toLowerCase();
      final keySpaced = keyLower.replaceAll('_', ' ');
      for (final candidates in tokenCandidates) {
        bool matchedToken = false;
        for (final candidate in candidates) {
          if (keyLower.contains(candidate) || keySpaced.contains(candidate)) {
            matchedToken = true;
            break;
          }
        }
        if (!matchedToken) {
          return false;
        }
      }
      return true;
    }).toList(growable: false);
  }

  static List<String> _expandTokenCandidates(String token) {
    final Set<String> candidates = <String>{token};
    final exactSynonyms = _ptBrSynonyms[token];
    if (exactSynonyms != null) {
      candidates.addAll(exactSynonyms);
    } else if (token.length >= 3) {
      for (final entry in _ptBrSynonyms.entries) {
        if (entry.key.startsWith(token)) {
          candidates.addAll(entry.value);
        }
      }
    }
    return candidates.toList(growable: false);
  }

  static String _normalize(String input) {
    final lower = input.trim().toLowerCase();
    if (lower.isEmpty) {
      return '';
    }
    const Map<String, String> replacements = <String, String>{
      'á': 'a',
      'à': 'a',
      'â': 'a',
      'ã': 'a',
      'ä': 'a',
      'é': 'e',
      'è': 'e',
      'ê': 'e',
      'ë': 'e',
      'í': 'i',
      'ì': 'i',
      'î': 'i',
      'ï': 'i',
      'ó': 'o',
      'ò': 'o',
      'ô': 'o',
      'õ': 'o',
      'ö': 'o',
      'ú': 'u',
      'ù': 'u',
      'û': 'u',
      'ü': 'u',
      'ç': 'c',
      'ñ': 'n',
    };
    final buffer = StringBuffer();
    for (int i = 0; i < lower.length; i++) {
      final ch = lower[i];
      buffer.write(replacements[ch] ?? ch);
    }
    return buffer.toString();
  }
}
