import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/ambiente.dart';
import '../data/firebase/repositorios_firebase.dart';
import '../data/memoria/dados_de_exemplo.dart';
import '../data/memoria/repositorios_em_memoria.dart';
import '../domain/entities/evento_de_calendario.dart';
import '../domain/entities/tarefa.dart';
import '../domain/entities/usuario.dart';
import '../domain/repositories/repositorios.dart';
import '../domain/usecases/calcular_metricas.dart';
import '../domain/usecases/priorizador_de_tarefas.dart';

// Camada de gerenciamento de estado. Expõe streams e valores derivados para
// as telas, sem regra de negócio própria: ordenar e calcular métricas é
// trabalho do domínio; aqui só se conecta domínio, dados e interface.

/// Relógio injetável. Nos testes é substituído por uma data fixa.
final relogioProvider = Provider<DateTime Function()>((ref) => DateTime.now);

// ---------------------------------------------------------------------------
// Repositórios — ponto único de troca da fonte de dados.
// Para usar o Firebase basta devolver aqui as implementações de
// lib/data/firebase, sem mexer em telas nem no domínio.
// ---------------------------------------------------------------------------

// A escolha é feita por --dart-define=USE_FIREBASE=true (ver config/ambiente.dart).
// Sem a flag, tudo roda em memória, como no modo demonstração e nos testes.

final autenticacaoRepositoryProvider = Provider<AutenticacaoRepository>(
  (ref) => usarFirebase
      ? AutenticacaoRepositoryFirebase(
          auth: FirebaseAuth.instance,
          firestore: FirebaseFirestore.instance,
          agora: ref.read(relogioProvider),
        )
      : AutenticacaoRepositoryEmMemoria(contas: {
          emailDemo: (nome: nomeDemo, senha: senhaDemo),
        }),
);

final tarefaRepositoryProvider = Provider<TarefaRepository>(
  (ref) => usarFirebase
      ? TarefaRepositoryFirebase(
          auth: FirebaseAuth.instance,
          firestore: FirebaseFirestore.instance,
        )
      : TarefaRepositoryEmMemoria(tarefasDeExemplo(ref.read(relogioProvider)())),
);

final eventoRepositoryProvider = Provider<EventoRepository>(
  (ref) => usarFirebase
      ? EventoRepositoryFirebase(
          auth: FirebaseAuth.instance,
          firestore: FirebaseFirestore.instance,
        )
      : EventoRepositoryEmMemoria(eventosDeExemplo(ref.read(relogioProvider)())),
);

/// Texto exibido no indicador de sincronização (heurística de Nielsen:
/// visibilidade do estado do sistema).
final origemDosDadosProvider = Provider<String>(
  (ref) => usarFirebase
      ? 'Sincronizado · Firebase'
      : 'Dados locais · modo demonstração',
);

// ---------------------------------------------------------------------------
// Casos de uso
// ---------------------------------------------------------------------------

final priorizadorProvider = Provider((ref) => const PriorizadorDeTarefas());
final calcularMetricasProvider = Provider((ref) => const CalcularMetricas());

// ---------------------------------------------------------------------------
// Fluxos de dados (Stream -> AsyncValue)
// ---------------------------------------------------------------------------

final usuarioProvider = StreamProvider<Usuario?>(
  (ref) => ref.watch(autenticacaoRepositoryProvider).observarUsuario(),
);

final tarefasProvider = StreamProvider<List<Tarefa>>(
  (ref) => ref.watch(tarefaRepositoryProvider).observarTarefas(),
);

final eventosProvider = StreamProvider<List<EventoDeCalendario>>((ref) {
  return ref.watch(eventoRepositoryProvider).observarEventos().map(
        (eventos) => [...eventos]..sort((a, b) => a.inicio.compareTo(b.inicio)),
      );
});

// ---------------------------------------------------------------------------
// Valores derivados
// ---------------------------------------------------------------------------

/// Turma selecionada no filtro da tela de tarefas (null = todas).
final filtroTurmaProvider = StateProvider<String?>((ref) => null);

/// Tarefas já ordenadas pela matriz urgente/importante.
final tarefasOrdenadasProvider = Provider<AsyncValue<List<Tarefa>>>((ref) {
  final priorizador = ref.watch(priorizadorProvider);
  final agora = ref.watch(relogioProvider)();
  return ref
      .watch(tarefasProvider)
      .whenData((tarefas) => priorizador.ordenar(tarefas, agora));
});

/// Mesma lista, respeitando o filtro de turma.
final tarefasFiltradasProvider = Provider<AsyncValue<List<Tarefa>>>((ref) {
  final turma = ref.watch(filtroTurmaProvider);
  return ref.watch(tarefasOrdenadasProvider).whenData((tarefas) => turma == null
      ? tarefas
      : tarefas.where((t) => t.turma == turma).toList());
});

/// Turmas existentes, para montar os chips de filtro.
final turmasProvider = Provider<List<String>>((ref) {
  final tarefas = ref.watch(tarefasProvider).valueOrNull ?? const [];
  final turmas = {
    for (final t in tarefas)
      if (t.turma != null && t.turma!.isNotEmpty) t.turma!,
  }.toList()
    ..sort();
  return turmas;
});

final metricasProvider = Provider<AsyncValue<MetricasDeRotina>>((ref) {
  final calcular = ref.watch(calcularMetricasProvider);
  final agora = ref.watch(relogioProvider)();
  return ref.watch(tarefasProvider).whenData((t) => calcular(t, agora));
});
