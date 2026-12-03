# Diário de Plantas

Aplicativo Flutter (Android) para quem esquece quando regou cada planta. Depois
de entrar, a pessoa cadastra plantas, registra regas, consulta a previsão do dia
e pode guardar uma foto privada no aparelho.

Trabalho final de Desenvolvimento Mobile II, Unilavras, 2º semestre de 2026.

## Arquitetura

`View -> ViewModel -> Repository -> Service/Source`. As Views não importam
Firebase, HTTP nem plugins nativos. `lib/main.dart` monta as dependências.

| Pasta | Responsabilidade |
| --- | --- |
| `lib/core` | configuração, falhas de domínio e estados de tela |
| `lib/features/auth` | login, cadastro, sessão e logout (Firebase Auth) |
| `lib/features/plants` | CRUD no Firestore, cache local, lista e formulário |
| `lib/features/weather` | previsão da API Open-Meteo |
| `lib/features/photo` | câmera e galeria |
| `firestore.rules` | autorização por `ownerId` |

## Decisões

- **Offline:** a última lista fica em `shared_preferences`, separada por UID, e
  aparece com data e hora. Uma leitura bem-sucedida substitui o cache e o logout
  o apaga. Acesso negado nunca é escondido pelo cache.
- **Gravações:** usam transação, que falha sem rede em vez de entrar na fila
  offline do SDK.
- **Privacidade:** a foto fica só na área privada do app, não vai para o
  Firestore e é apagada junto com a planta. Ela permanece após o logout, para
  não ser perdida. A previsão usa a coordenada fixa de Lavras.

## Backend de teste

O padrão é o Firebase Emulator Suite com o projeto `demo-diario-plantas`, sem
credenciais. O app acessa o computador pelo endereço `10.0.2.2`, que só existe no
emulador Android. Requer Node e Java 21 ou superior:

    npm install -g firebase-tools
    firebase emulators:start --only auth,firestore --project demo-diario-plantas

Para usar um projeto Firebase próprio, passe `--dart-define=USE_EMULATOR=false`
e os valores `FB_API_KEY`, `FB_APP_ID`, `FB_SENDER_ID` e `FB_PROJECT_ID`.

## Verificação

Com Flutter 3.50.1:

    flutter pub get
    dart format --output=none --set-exit-if-changed lib test integration_test
    flutter analyze
    flutter test
    flutter test integration_test/app_test.dart -d <emulador>

O teste de integração precisa do Emulator Suite ativo. Para as regras, com o
Emulator Suite parado:

    npm --prefix rules_test ci
    firebase emulators:exec --only auth,firestore --project demo-diario-plantas "npm --prefix rules_test test"

## Release

Crie uma chave própria com `keytool` e o arquivo `android/key.properties` com
`storeFile`, `storePassword`, `keyAlias` e `keyPassword`. O caminho de
`storeFile` é relativo a `android/`. Ambos estão no `.gitignore`. Sem esse
arquivo, o release é gerado sem assinatura.

    flutter build apk --release
    flutter build appbundle --release

## Recursos externos

Flutter, Firebase, Open-Meteo e os pacotes declarados em `pubspec.yaml`. O código
e os testes foram desenvolvidos com assistência do Claude (Anthropic).
