// Ilustrações dos exercícios: pictogramas SVG empacotados em
// `assets/exercises/<chave>.svg`, todos no mesmo traço.

const _accents = {
  'á': 'a', 'à': 'a', 'â': 'a', 'ã': 'a', 'é': 'e', 'ê': 'e', 'í': 'i',
  'ó': 'o', 'ô': 'o', 'õ': 'o', 'ú': 'u', 'ü': 'u', 'ç': 'c',
};

/// Chave do arquivo a partir do nome: "Tríceps na polia" → `triceps_na_polia`.
String exerciseImageKey(String name) {
  final lower = name.toLowerCase().trim();
  final buf = StringBuffer();
  for (final ch in lower.split('')) {
    buf.write(_accents[ch] ?? ch);
  }
  return buf
      .toString()
      .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
      .replaceAll(RegExp(r'^_+|_+$'), '');
}

String exerciseImageAsset(String key) => 'assets/exercises/$key.svg';

/// Ícone genérico por grupo muscular (quando o exercício não tem desenho).
String groupImageAsset(String? group) =>
    'assets/exercises/_grupo_${exerciseImageKey(group ?? 'corpo todo')}.svg';
