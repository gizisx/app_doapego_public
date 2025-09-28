// Enums do Backend - USAR EXATAMENTE COMO ESPECIFICADO

class BackendEnums {
  // StatusOng
  static const String statusOngAtivo = 'ATIVO';
  static const String statusOngInativo = 'INATIVO';
  static const String statusOngPendente = 'PENDENTE';

  // StatusDoacao
  static const String statusDoacaoColetada = 'COLETADA';
  static const String statusDoacaoPendente = 'PENDENTE';
  static const String statusDoacaoCancelada = 'CANCELADA';
  static const String statusDoacaoRecusada = 'RECUSADA';
  static const String statusDoacaoAnalise = 'ANALISE'; // Usar para novas doações

  // TipoArquivo
  static const String tipoArquivoFoto = 'FOTO';
  static const String tipoArquivoVideo = 'VIDEO'; // Não usar - apenas FOTO
}