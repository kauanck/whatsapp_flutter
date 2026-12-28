// ignore_for_file: unnecessary_getters_setters, prefer_final_fields

class Conversa {
  String _nome;
  String _mensagem;
  String _caminhoFoto;

  Conversa(this._nome, this._mensagem, this._caminhoFoto);

  String get nome => _nome;
  String get mensagem => _mensagem;
  String get caminhoFoto => _caminhoFoto;
  set caminhoFoto(String caminhoFoto) => _caminhoFoto = caminhoFoto;
}