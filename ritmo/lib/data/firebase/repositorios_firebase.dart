import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../domain/entities/evento_de_calendario.dart';
import '../../domain/entities/tarefa.dart';
import '../../domain/entities/usuario.dart';
import '../../domain/repositories/repositorios.dart';
import '../memoria/dados_de_exemplo.dart';
import 'conversores.dart';

// Implementações dos contratos de lib/domain/repositories/repositorios.dart
// sobre Firebase Authentication e Cloud Firestore.
//
// Modelo de dados (cada professor só enxerga o que está sob o próprio uid):
//   usuarios/{uid}/tarefas/{tarefaId}
//   usuarios/{uid}/eventos/{eventoId}

CollectionReference<Map<String, dynamic>> _tarefasDe(
        FirebaseFirestore db, String uid) =>
    db.collection('usuarios').doc(uid).collection('tarefas');

CollectionReference<Map<String, dynamic>> _eventosDe(
        FirebaseFirestore db, String uid) =>
    db.collection('usuarios').doc(uid).collection('eventos');

Usuario _paraUsuario(User u) {
  final email = (u.email ?? '').toLowerCase();
  final nome = (u.displayName ?? '').trim();
  return Usuario(
    id: u.uid,
    nome: nome.isNotEmpty
        ? nome
        : (email.contains('@') ? email.split('@').first : 'Professor(a)'),
    email: email,
  );
}

class AutenticacaoRepositoryFirebase implements AutenticacaoRepository {
  AutenticacaoRepositoryFirebase({
    required FirebaseAuth auth,
    required FirebaseFirestore firestore,
    required DateTime Function() agora,
  })  : _auth = auth,
        _db = firestore,
        _agora = agora;

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;
  final DateTime Function() _agora;

  @override
  Stream<Usuario?> observarUsuario() =>
      _auth.userChanges().map((u) => u == null ? null : _paraUsuario(u));

  @override
  Future<void> entrar({required String email, required String senha}) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: senha,
      );
      if (email.trim().toLowerCase() == emailDemo && cred.user != null) {
        await _semearDemonstracao(cred.user!.uid);
      }
    } on FirebaseAuthException catch (e) {
      throw FalhaDeAutenticacao(_traduzir(e));
    }
  }

  @override
  Future<void> cadastrar({
    required String nome,
    required String email,
    required String senha,
  }) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: senha,
      );
      await cred.user?.updateDisplayName(nome.trim());
      await cred.user?.reload();
    } on FirebaseAuthException catch (e) {
      throw FalhaDeAutenticacao(_traduzir(e));
    }
  }

  @override
  Future<void> sair() => _auth.signOut();

  /// Na conta de demonstração, se ainda não há tarefas, grava a rotina de
  /// exemplo para o pitch ter conteúdo. Nunca mexe em contas de verdade.
  Future<void> _semearDemonstracao(String uid) async {
    final existentes = await _tarefasDe(_db, uid).limit(1).get();
    if (existentes.docs.isNotEmpty) return;
    final agora = _agora();
    final lote = _db.batch();
    for (final t in tarefasDeExemplo(agora)) {
      lote.set(_tarefasDe(_db, uid).doc(t.id), tarefaParaMapa(t));
    }
    for (final e in eventosDeExemplo(agora)) {
      lote.set(_eventosDe(_db, uid).doc(e.id), eventoParaMapa(e));
    }
    await lote.commit();
  }

  String _traduzir(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-credential':
      case 'user-not-found':
      case 'wrong-password':
        return 'E-mail ou senha incorretos.';
      case 'email-already-in-use':
        return 'Já existe uma conta com este e-mail.';
      case 'invalid-email':
        return 'E-mail inválido.';
      case 'weak-password':
        return 'Senha muito fraca. Use pelo menos 6 caracteres.';
      case 'too-many-requests':
        return 'Muitas tentativas. Aguarde um pouco e tente de novo.';
      case 'network-request-failed':
        return 'Sem conexão. Verifique a internet e tente de novo.';
      case 'operation-not-allowed':
        return 'Login por e-mail e senha não está ativado no Firebase.';
      default:
        return 'Não foi possível concluir. Tente novamente.';
    }
  }
}

class TarefaRepositoryFirebase implements TarefaRepository {
  TarefaRepositoryFirebase({
    required FirebaseAuth auth,
    required FirebaseFirestore firestore,
  })  : _auth = auth,
        _db = firestore;

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;

  String get _uid {
    final u = _auth.currentUser;
    if (u == null) throw StateError('Nenhum usuário autenticado.');
    return u.uid;
  }

  @override
  Stream<List<Tarefa>> observarTarefas() =>
      _auth.authStateChanges().asyncExpand((u) {
        if (u == null) return Stream.value(const <Tarefa>[]);
        return _tarefasDe(_db, u.uid).snapshots().map((snap) => [
              for (final d in snap.docs) tarefaDoDocumento(d.id, d.data()),
            ]);
      });

  @override
  Future<void> salvar(Tarefa tarefa) =>
      _tarefasDe(_db, _uid).doc(tarefa.id).set(tarefaParaMapa(tarefa));

  @override
  Future<void> excluir(String id) => _tarefasDe(_db, _uid).doc(id).delete();
}

class EventoRepositoryFirebase implements EventoRepository {
  EventoRepositoryFirebase({
    required FirebaseAuth auth,
    required FirebaseFirestore firestore,
  })  : _auth = auth,
        _db = firestore;

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;

  String get _uid {
    final u = _auth.currentUser;
    if (u == null) throw StateError('Nenhum usuário autenticado.');
    return u.uid;
  }

  @override
  Stream<List<EventoDeCalendario>> observarEventos() =>
      _auth.authStateChanges().asyncExpand((u) {
        if (u == null) return Stream.value(const <EventoDeCalendario>[]);
        return _eventosDe(_db, u.uid).snapshots().map((snap) => [
              for (final d in snap.docs) eventoDoDocumento(d.id, d.data()),
            ]);
      });

  @override
  Future<void> salvar(EventoDeCalendario evento) =>
      _eventosDe(_db, _uid).doc(evento.id).set(eventoParaMapa(evento));

  @override
  Future<void> excluir(String id) => _eventosDe(_db, _uid).doc(id).delete();
}
