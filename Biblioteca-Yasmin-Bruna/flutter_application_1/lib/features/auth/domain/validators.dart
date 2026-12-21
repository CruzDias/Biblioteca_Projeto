// =============================================================================
// validators.dart — as regras dos formulários
// =============================================================================
// Regra do Flutter: um validador recebe o texto e devolve
//   - uma mensagem (String) se estiver mal;
//   - null se estiver bem.
// "Função pura" = só depende do que recebe. É o sítio mais fácil para começares
// os teus testes unitários.
// =============================================================================

/// Validações dos formulários de autenticação. Funções puras, para serem
/// fáceis de testar. Devolvem `null` quando o valor é válido.
class Validators {
  const Validators._();

  /// Tamanho mínimo da palavra-passe (proposta; confirmar com o cliente).
  static const int minPasswordLength = 8;

  // `value ?? ''` troca null por texto vazio; `trim()` ignora espaços nas pontas.
  static String? name(String? value) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return 'Indique o seu nome.';
    if (text.length < 2) return 'O nome é demasiado curto.';
    return null;
  }

  static String? email(String? value) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return 'Indique o seu email.';
    // RegExp (expressão regular) descreve um formato. Aqui: texto sem espaços nem
    // @, depois @, depois texto, um ponto e mais texto.
    final valid = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(text);
    return valid ? null : 'Indique um email válido.';
  }

  static String? phone(String? value) {
    // Apaga tudo o que não é número, para aceitar "912 345 678" ou "+351...".
    final digits = (value ?? '').replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return 'Indique o seu telemóvel.';
    if (digits.length < 9 || digits.length > 15) {
      return 'Indique um telemóvel válido.';
    }
    return null;
  }

  /// Palavra-passe ao criar conta.
  static String? newPassword(String? value) {
    final text = value ?? '';
    if (text.isEmpty) return 'Indique a palavra-passe.';
    if (text.length < minPasswordLength) {
      return 'A palavra-passe deve ter pelo menos $minPasswordLength caracteres.';
    }
    return null;
  }

  /// Palavra-passe ao iniciar sessão: só exige que não esteja vazia.
  static String? existingPassword(String? value) {
    return (value ?? '').isEmpty ? 'Indique a palavra-passe.' : null;
  }

  static String? confirmPassword(String? value, String original) {
    if ((value ?? '').isEmpty) return 'Repita a palavra-passe.';
    return value == original ? null : 'As palavras-passe não coincidem.';
  }
}
