// Verificação real de conectividade com o Supabase.
//
// Uso: dart run tool/verify_supabase_connection.dart
//
// Consulta a tabela `teste_conexao` com a chave publishable do `.env`.
// Distingue "sem conexão" de "conectado, mas 0 linhas visíveis por RLS".
import 'dart:io';

import 'package:supabase/supabase.dart';

Map<String, String> _loadEnv(String path) {
  final values = <String, String>{};
  for (final raw in File(path).readAsLinesSync()) {
    final line = raw.trim();
    if (line.isEmpty || line.startsWith('#')) continue;
    final index = line.indexOf('=');
    if (index < 0) continue;
    final key = line.substring(0, index).trim();
    var value = line.substring(index + 1).trim();
    if ((value.startsWith('"') && value.endsWith('"')) ||
        (value.startsWith("'") && value.endsWith("'"))) {
      value = value.substring(1, value.length - 1);
    }
    values[key] = value;
  }
  return values;
}

Future<void> main() async {
  final env = _loadEnv('.env');
  final url = env['SUPABASE_URL'];
  final key = env['SUPABASE_PUBLISHABLE_KEY'];

  if (url == null || url.isEmpty || key == null || key.isEmpty) {
    stderr.writeln(
      'FALHA: SUPABASE_URL / SUPABASE_PUBLISHABLE_KEY ausentes no .env.',
    );
    exitCode = 1;
    return;
  }

  final client = SupabaseClient(url, key);
  try {
    final response = await client
        .from('teste_conexao')
        .select()
        .count(CountOption.exact);

    final rows = response.data;
    final total = response.count;

    stdout.writeln('OK: conectado ao Supabase (${Uri.parse(url).host}).');
    stdout.writeln(
      'Consulta em teste_conexao: ${rows.length} linha(s) retornada(s), '
      'total visível pela chave publishable = $total.',
    );

    if (total == 0) {
      stdout.writeln(
        'ATENÇÃO: a conexão funcionou, mas nenhuma linha é visível. '
        'Se a tabela tem dados, a causa provável é RLS sem política de SELECT '
        'para anon — aplique supabase/migrations/202611170005_teste_conexao.sql '
        'no SQL Editor.',
      );
    } else {
      stdout.writeln('Dados: $rows');
    }
  } catch (error) {
    stderr.writeln('FALHA ao consultar teste_conexao: $error');
    exitCode = 1;
  } finally {
    await client.dispose();
  }
}
