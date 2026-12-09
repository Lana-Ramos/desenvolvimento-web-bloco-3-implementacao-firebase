import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/evento_de_calendario.dart';
import '../../domain/entities/importancia.dart';
import '../../domain/entities/tarefa.dart';

// Tradução entre as entidades do domínio e os documentos do Firestore.
// Datas viram Timestamp; campos opcionais ausentes simplesmente não são gravados.

Timestamp _ts(DateTime d) => Timestamp.fromDate(d);

DateTime? _data(Object? valor) => valor is Timestamp ? valor.toDate() : null;

Map<String, Object?> tarefaParaMapa(Tarefa t) => {
      'titulo': t.titulo,
      'descricao': t.descricao,
      'importancia': t.importancia.name,
      'criadaEm': _ts(t.criadaEm),
      'prazo': t.prazo == null ? null : _ts(t.prazo!),
      'turma': t.turma,
      'concluida': t.concluida,
      'concluidaEm': t.concluidaEm == null ? null : _ts(t.concluidaEm!),
      'minutosEstimados': t.minutosEstimados,
      'minutosRealizados': t.minutosRealizados,
    };

Tarefa tarefaDoDocumento(String id, Map<String, dynamic> m) => Tarefa(
      id: id,
      titulo: (m['titulo'] as String?) ?? '',
      descricao: (m['descricao'] as String?) ?? '',
      importancia: Importancia.values.firstWhere(
        (i) => i.name == m['importancia'],
        orElse: () => Importancia.media,
      ),
      criadaEm: _data(m['criadaEm']) ?? DateTime.now(),
      prazo: _data(m['prazo']),
      turma: m['turma'] as String?,
      concluida: (m['concluida'] as bool?) ?? false,
      concluidaEm: _data(m['concluidaEm']),
      minutosEstimados: (m['minutosEstimados'] as num?)?.toInt(),
      minutosRealizados: (m['minutosRealizados'] as num?)?.toInt(),
    );

Map<String, Object?> eventoParaMapa(EventoDeCalendario e) => {
      'titulo': e.titulo,
      'inicio': _ts(e.inicio),
      'fim': _ts(e.fim),
      'turma': e.turma,
      'local': e.local,
    };

EventoDeCalendario eventoDoDocumento(String id, Map<String, dynamic> m) {
  final inicio = _data(m['inicio']) ?? DateTime.now();
  return EventoDeCalendario(
    id: id,
    titulo: (m['titulo'] as String?) ?? '',
    inicio: inicio,
    fim: _data(m['fim']) ?? inicio.add(const Duration(hours: 1)),
    turma: m['turma'] as String?,
    local: m['local'] as String?,
  );
}
