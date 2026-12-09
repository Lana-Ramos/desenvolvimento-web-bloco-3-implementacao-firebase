# Ritmo — Firebase e publicação online (passo a passo)

## O que já está pronto no código

- `ritmo/lib/data/firebase/`: repositórios de autenticação, tarefas e eventos sobre Firebase Auth e Firestore.
- `ritmo/lib/state/providers.dart`: troca automática entre memória e Firebase com `--dart-define=USE_FIREBASE=true`.
- `ritmo/firestore.rules`: cada professora só lê e escreve os próprios dados.
- `ritmo/firebase.json` e `ritmo/.firebaserc`: configuração de Hosting e Firestore.
- `.github/workflows/deploy.yml`: publicação automática opcional a cada push na `main`.
- A conta de demonstração recebe as tarefas e compromissos de exemplo sozinha no primeiro login.

Sem a flag `USE_FIREBASE`, tudo continua funcionando como antes (em memória) e os testes não mudam.

## O que precisa de uma pessoa com conta Google

Uma pessoa do grupo, a "dona" do projeto, faz as partes 1 a 4 e 7. Depois, adicione as colegas em **Configurações do projeto > Usuários e permissões**.

### Parte 1 — Criar o projeto
1. Acesse https://console.firebase.google.com e entre com a conta Google.
2. Clique em **Criar um projeto**, dê o nome `ritmo` e anote o **ID do projeto** que aparece embaixo do nome (ex.: `ritmo-a1b2c`).
3. Pode desativar o Google Analytics (não é usado).

### Parte 2 — Ativar o login
1. Menu **Build > Authentication > Vamos começar**.
2. Aba **Método de login > E-mail/senha > Ativar > Salvar**.
3. Aba **Usuários > Adicionar usuário** e crie a conta de demonstração:
   - e-mail: `professora@ritmo.app`
   - senha: `ritmo123`

### Parte 3 — Criar o banco (Firestore)
1. Menu **Build > Firestore Database > Criar banco de dados**.
2. Escolha o modo **produção** e o local `southamerica-east1` (São Paulo). O local não pode ser mudado depois.
3. Aba **Regras**, apague o conteúdo e cole o de `ritmo/firestore.rules`, depois clique em **Publicar**.

### Parte 4 — Registrar o app web e copiar a configuração
1. Na tela inicial do projeto, clique no ícone **</>** (Web) e dê o apelido `ritmo-web`.
2. Não precisa marcar "Firebase Hosting" agora.
3. Copie os valores do `firebaseConfig` que aparecem (`apiKey`, `appId`, `messagingSenderId`, `projectId`, `authDomain`, `storageBucket`).
4. Cole nos campos de `ritmo/lib/data/firebase/firebase_options.dart`, no lugar de `COLE_AQUI`. Esses valores não são segredo, quem protege os dados são as regras da parte 3.
5. Em `ritmo/.firebaserc`, troque `COLE_AQUI_O_ID_DO_PROJETO` pelo ID do projeto.

### Parte 5 — Testar localmente com Firebase
```bash
cd ritmo
flutter pub get
flutter test
flutter run -d chrome --dart-define=USE_FIREBASE=true
```
Teste: "Usar conta de demonstração" > entrar > as tarefas de exemplo aparecem > crie uma tarefa > recarregue a página (F5) > a tarefa deve continuar lá. Em **Configurações**, o texto deve dizer "Sincronizado · Firebase". Confira também em Firestore Database > Dados: deve existir `usuarios/{uid}/tarefas`.

### Parte 6 — Publicar online (Firebase Hosting)
Precisa de Node.js instalado.
```bash
npm install -g firebase-tools
firebase login

cd ritmo
flutter build web --release --dart-define=USE_FIREBASE=true
firebase deploy --only firestore:rules,hosting
```
No fim, o terminal mostra a URL, no formato `https://ID-DO-PROJETO.web.app`. Abra no celular e no computador. O domínio `.web.app` já entra automaticamente na lista de domínios autorizados do Authentication.

Para atualizar depois, rode de novo o `flutter build web ...` e o `firebase deploy --only hosting`.

### Parte 7 — Publicação automática pelo GitHub (opcional)
O jeito mais simples: dentro de `ritmo/`, rode `firebase init hosting:github`, escolha o repositório e responda as perguntas. Ele cria o segredo na conta do GitHub sozinho. Depois, mantenha o `.github/workflows/deploy.yml` deste pacote e apague o arquivo que o comando gerar, ou use o gerado e acrescente `--dart-define=USE_FIREBASE=true` ao passo de build.

Jeito manual, se preferir:
1. Firebase Console > Configurações do projeto > **Contas de serviço > Gerar nova chave privada** (baixa um `.json`).
2. GitHub > repositório > **Settings > Secrets and variables > Actions**.
3. Em *Secrets*, crie `FIREBASE_SERVICE_ACCOUNT` com o conteúdo inteiro do `.json`. Em *Variables*, crie `FIREBASE_PROJECT_ID` com o ID do projeto.
4. Dê push na `main`. Acompanhe na aba **Actions**.
5. Apague o `.json` baixado do computador e nunca o coloque no repositório.

## Checklist antes do Demo Day
- [ ] Abrir a URL pública em uma aba anônima e entrar com a conta de demonstração
- [ ] Cadastrar uma conta nova e ver se o nome aparece no dashboard
- [ ] Criar, concluir e excluir uma tarefa; recarregar e conferir que persistiu
- [ ] Arrastar um compromisso no calendário, recarregar e conferir
- [ ] Abrir no celular
- [ ] Ter a versão em memória como plano B: `flutter run -d chrome`

## Problemas comuns
- **"Firebase não configurado" na tela:** faltou preencher `firebase_options.dart` (parte 4).
- **`permission-denied` / nada carrega:** as regras da parte 3 não foram publicadas, ou o login não está ativo.
- **"Login por e-mail e senha não está ativado":** parte 2, passo 2.
- **Demo entra, mas vem vazia:** o usuário foi criado com outro e-mail. A carga de exemplo só roda para `professora@ritmo.app`.
- **Página antiga depois do deploy:** recarregue com Ctrl+Shift+R. O Flutter usa service worker e pode demorar um recarregamento para atualizar.
- **Erro de compilação ao rodar:** rode `flutter pub upgrade` e, se continuar, envie a mensagem completa. As versões do Firebase estão sem trava em `pubspec.yaml`, e o `pubspec.lock` as fixa depois do primeiro `flutter pub get`.

## Cuidados
- O plano gratuito (Spark) é suficiente para a demonstração.
- A senha da conta de demonstração é pública no README. Depois do Demo Day, desative ou apague essa conta no Authentication.
- Todos os integrantes que forem mexer no projeto precisam ser adicionados no Firebase Console.
