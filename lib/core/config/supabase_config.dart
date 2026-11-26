import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Ponto único de inicialização e acesso ao cliente Supabase.
class SupabaseConfig {
  SupabaseConfig._();

  static bool _initialized = false;

  /// Inicializa o cliente uma única vez. Seguro chamar novamente (ex.: testes).
  ///
  /// [authOptions] permite substituir o armazenamento de sessão em testes
  /// (ex.: `EmptyLocalStorage()` + um `GotrueAsyncStorage` em memória),
  /// evitando dependência de plugins de plataforma.
  static Future<void> initialize({
    FlutterAuthClientOptions? authOptions,
  }) async {
    if (_initialized) return;

    await dotenv.load(fileName: '.env');

    final url = dotenv.env['SUPABASE_URL'];
    final key = dotenv.env['SUPABASE_PUBLISHABLE_KEY'];

    if (url == null || url.isEmpty || key == null || key.isEmpty) {
      throw StateError(
        'Configure SUPABASE_URL e SUPABASE_PUBLISHABLE_KEY no .env.',
      );
    }

    await Supabase.initialize(
      url: url,
      publishableKey: key,
      authOptions: authOptions ?? const FlutterAuthClientOptions(),
    );
    _initialized = true;
  }

  /// Cliente usado por data sources/repositories.
  static SupabaseClient get client {
    if (!_initialized) {
      throw StateError(
        'SupabaseConfig.initialize() precisa ser chamado antes de usar o cliente.',
      );
    }
    return Supabase.instance.client;
  }

  /// Smoke test de conectividade: consulta a tabela `teste_conexao`.
  ///
  /// Lança uma exceção se a URL/chave estiverem erradas, se o serviço estiver
  /// fora do ar ou se a tabela/RLS não permitir a leitura anônima.
  static Future<void> testConnection() async {
    await client.from('teste_conexao').select().limit(1);
  }
}
