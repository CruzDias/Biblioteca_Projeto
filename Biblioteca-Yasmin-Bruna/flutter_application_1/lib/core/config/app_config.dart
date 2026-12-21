// =============================================================================
// app_config.dart — as definições do Supabase
// =============================================================================
// As chaves ficam fora do código. Assim cada pessoa do grupo usa o seu
// `env.json` e nada disso vai parar ao GitHub.
// =============================================================================

/// Configuração da app, lida em tempo de compilação.
///
/// Os valores são passados com `--dart-define-from-file=env.json`
/// (ver `env.example.json`). O ficheiro `env.json` não vai para o Git.
class AppConfig {
  // Construtor privado: ninguém cria objetos desta classe. Serve só para agrupar
  // valores `static` (pertencem à classe, não a um objeto).
  const AppConfig._();

  // `String.fromEnvironment` lê o valor passado com --dart-define. Se não for
  // passado, fica uma String vazia.
  static const String supabaseUrl = String.fromEnvironment('SUPABASE_URL');

  /// Chave pública ("publishable" ou "anon") do projeto Supabase.
  static const String supabasePublishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
  );

  // Um `get` é uma função que se usa como se fosse uma variável:
  // `AppConfig.isConfigured`, sem parênteses.
  /// Verdadeiro quando o URL e a chave pública do Supabase foram fornecidos.
  /// Os valores de exemplo de `env.example.json` não contam: sem isto, a app
  /// tentava ligar a um projeto que não existe e o registo falhava sem
  /// explicar porquê.
  static bool get isConfigured =>
      isFilledIn(supabaseUrl, supabasePublishableKey);

  /// Verifica se os dois valores foram mesmo preenchidos.
  static bool isFilledIn(String url, String key) =>
      url.isNotEmpty && key.isNotEmpty && !url.contains('O-SEU-PROJETO');
}
