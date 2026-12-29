// ignore_for_file: unnecessary_this, prefer_initializing_formals, unnecessary_getters_setters

class Usuario {

  String _idUsuario;
  String _nome;
  String _email;
  String _senha;
  String _imagem;

  Usuario({
    String idUsuario = "",
    String nome = "",
    String email = "",
    String senha = "",
    String imagem = "",
  })  : _idUsuario = idUsuario,
        _nome = nome,
        _email = email,
        _senha = senha,
        _imagem = imagem;

  Map<String, dynamic> toMap() {
    Map<String, dynamic> map = {
      "nome": this.nome,
      "email": this.email,
    };

    return map;
  }

  String get idUsuario => _idUsuario;
  set idUsuario(String idUsuario) => _idUsuario = idUsuario;

  String get nome => _nome;
  set nome(String nome) => _nome = nome;

  String get email => _email;
  set email(String email) => _email = email;

  String get senha => _senha;
  set senha(String senha) => _senha = senha;

  String get imagem => _imagem;
  set imagem(String imagem) => _imagem = imagem;
}