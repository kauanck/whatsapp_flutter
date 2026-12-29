// ignore_for_file: unnecessary_getters_setters

class Mensagem {

  String _idUsuario = '';
  String _textoMensagem = '';
  String _urlImagem = '';
  String _tipo = '';

  Mensagem();

  Map<String, dynamic> toMap() {
    Map<String, dynamic> map = {
      "idUsuario": idUsuario,
      "mensagem": textoMensagem,
      "imagem": urlImagem,
      "tipo": tipo,
    };

    return map;
  }

  String get idUsuario => _idUsuario;
  set idUsuario(String idUsuario) => _idUsuario = idUsuario;

  String get textoMensagem => _textoMensagem;
  set textoMensagem(String textoMensagem) => _textoMensagem = textoMensagem;

  String get urlImagem => _urlImagem;
  set urlImagem(String urlImagem) => _urlImagem = urlImagem;

  String get tipo => _tipo;
  set tipo(String tipo) => _tipo = tipo;
}