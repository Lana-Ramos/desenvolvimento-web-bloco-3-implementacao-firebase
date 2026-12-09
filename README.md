# Ritmo
 
Aplicativo web para a **gestão integrada da rotina docente**: tarefas priorizadas pela matriz urgente/importante, calendário de compromissos e gráficos de acompanhamento, tudo em um só lugar.
 
Projeto da disciplina de **Desenvolvimento Web**.
 
**Demo online:** https://ritmo-ca85b.web.app/
 
## Funcionalidades
 
- **Login e cadastro** com validação dos campos.
- **Dashboard** com o que o professor precisa ver primeiro: tarefas prioritárias, próximo compromisso e progresso da semana.
- **Tarefas pela matriz de Covey** (urgente × importante), com pontuação de prioridade e filtro por turma.
- **Calendário** em que um compromisso pode ser arrastado para outro dia para reagendar.
- **Gráficos** de tarefas por semana e de tempo estimado × realizado.
- **Responsivo**: funciona no celular e no computador.
 
## Tecnologias
 
| Camada | Tecnologia |
|---|---|
| Interface | Flutter (web) |
| Estado | Riverpod |
| Gráficos | fl_chart |
| Autenticação e banco | Firebase Authentication e Cloud Firestore |
| Hospedagem | Firebase Hosting |
 
## Como rodar
 
Pré-requisitos: [Flutter SDK](https://docs.flutter.dev/get-started/install) 3.x e Google Chrome.
 
```bash
cd ritmo
flutter pub get
flutter run -d chrome
```
 
Na tela de login, clique em **Usar conta de demonstração** (`professora@ritmo.app` / `ritmo123`).
 
O app tem dois modos, escolhidos na hora de compilar:
 
| Modo | Comando | Dados |
|---|---|---|
| Demonstração (padrão) | `flutter run -d chrome` | em memória, somem ao recarregar a página |
| Firebase | `flutter run -d chrome --dart-define=USE_FIREBASE=true` | persistentes, por usuário |
 
Para usar o modo Firebase é preciso configurar o projeto antes. Veja [PASSO_A_PASSO_FIREBASE_E_PUBLICACAO.md](./PASSO_A_PASSO_FIREBASE_E_PUBLICACAO.md).
 
## Testes
 
```bash
cd ritmo
flutter test
```
 
- `test/domain/`: testes unitários da regra de priorização e das métricas semanais.
- `test/presentation/`: testes de interface que simulam o uso real (login, criação, conclusão, filtro e exclusão de tarefas).
 
Os testes rodam sempre no modo em memória, sem depender do Firebase.
 
## Publicação
 
```bash
cd ritmo
flutter build web --release --dart-define=USE_FIREBASE=true
firebase deploy --only firestore:rules,hosting
```
 
Há também um fluxo opcional de publicação automática pelo GitHub em `.github/workflows/deploy.yml`. O passo a passo completo está no guia de Firebase e publicação.
 
## Arquitetura
 
O código é organizado em camadas, e o domínio não conhece Flutter nem Firebase:
 
```
ritmo/lib/
  app/            tema e widget raiz
  config/         escolha do modo (memória ou Firebase)
  core/           formatação de datas e validação de formulários
  domain/         entidades, regras de negócio e contratos dos repositórios (Dart puro)
  data/
    memoria/      repositórios em memória e dados de demonstração
    firebase/     repositórios sobre Firebase Auth e Firestore
  state/          providers Riverpod (ligam domínio, dados e telas)
  presentation/   telas e widgets
```
 
A troca entre memória e Firebase acontece em um único lugar, `lib/state/providers.dart`, sem mexer em telas nem em regras de negócio.
 
### Segurança dos dados
 
Cada professor grava seus dados em `usuarios/{uid}/...`. As regras em `ritmo/firestore.rules` permitem leitura e escrita apenas para o próprio usuário autenticado.
 
## Documentação
 
- [Bloco 3: Implementação, Testes, Handoff e Pitch](./Bloco_3_Implementacao_Ritmo.md)
- [Firebase e publicação: passo a passo](./PASSO_A_PASSO_FIREBASE_E_PUBLICACAO.md)
 
## Próximos passos
 
- Notificações de prazos e compromissos (Firebase Cloud Messaging).
- Publicar a versão de produção com domínio próprio.
 
## Autores

Lana Gomes
Pedro Gabriel Ferraz
Davi Cabral
Beatriz Farias
 
Beatriz Farias
 
