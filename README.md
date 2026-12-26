<div align="center">
  <img src="assets/images/cadeado.png" alt="Ícone do More Devs E-commerce" width="120">

  # More Devs E-commerce

  Aplicativo de e-commerce em Flutter, integrado a uma API REST e ao Firebase.

  ![Flutter](https://img.shields.io/badge/Flutter-3.44%2B-02569B?logo=flutter&logoColor=white)
  ![Dart](https://img.shields.io/badge/Dart-3.12%2B-0175C2?logo=dart&logoColor=white)
  ![Firebase](https://img.shields.io/badge/Firebase-Analytics%20%7C%20Remote%20Config%20%7C%20Firestore-DD2C00?logo=firebase&logoColor=white)
</div>

## Sobre o projeto

O More Devs E-commerce é um projeto de estudo criado durante o curso **+DEVS2BLU**. Ele começou com dados mockados e hoje tem cadastro, login, produtos e carrinho integrados a uma API, categorias no Cloud Firestore e comportamento configurável pelo Firebase Remote Config.

> **Status:** em desenvolvimento. A recuperação de senha e a confirmação do pedido ainda são apenas visuais.

## Funcionalidades

| Funcionalidade | Situação | Origem dos dados |
| --- | --- | --- |
| Cadastro com validação de senha | Integrado | API |
| Login com token de acesso | Integrado | API |
| Produtos e produtos por categoria | Integrado | API |
| Carrinho: adicionar, alterar quantidade e remover | Integrado | API |
| Categorias | Integrado | Cloud Firestore |
| Mensagem de boas-vindas, exibição do carrinho e bloqueio por IP | Integrado | Remote Config |
| Registro de telas e eventos | Integrado | Firebase Analytics |
| Busca por nome e filtro por marca | Pronto | Local, sobre os produtos da categoria |
| Carrossel da página inicial | Mockado | `home_data.dart` |
| Resumo do pedido | Parcial | O botão "Confirmar Pedido" ainda não envia o pedido |
| Recuperação de senha | Apenas visual | Nenhuma |
| "Lembrar-me" no login | Apenas visual | A sessão não é salva ao fechar o app |

## Como executar

### Pré-requisitos

- Flutter 3.44 ou superior (Dart 3.12.2 ou superior)
- Um dispositivo ou emulador Android ou iOS. O Firebase não está configurado para web e desktop
- Conexão com a internet

### Passo a passo

```bash
git clone https://github.com/LucasRDS2007/more_devs_ecommerce.git
cd more_devs_ecommerce
flutter pub get
flutter run
```

O login exige uma conta, que pode ser criada na tela de cadastro do próprio app.

### Usando o seu próprio Firebase

O repositório já aponta para o projeto Firebase original. Para usar outro:

1. Instale a [FlutterFire CLI](https://firebase.google.com/docs/flutter/setup) e execute `flutterfire configure`. O comando recria o `lib/firebase_options.dart` e o `google-services.json`.

2. No Remote Config, crie os parâmetros abaixo. Sem eles, o app usa os valores padrão.

   | Parâmetro | Tipo | Padrão | Efeito |
   | --- | --- | --- | --- |
   | `cart_enabled` | Booleano | `false` | Mostra ou esconde o botão do carrinho |
   | `welcome_message` | Texto | `Seja bem-vindo,` | Saudação exibida antes do nome do usuário |
   | `black_list` | JSON | `{"blocked_ips": []}` | IPs que abrem a tela de bloqueio |

3. No Firestore, crie a coleção `categories`. Cada documento tem os campos `name` e `imageUrl`, e o ID dele precisa ser igual ao `categoryId` dos produtos na API.

## Integração com a API

O endereço base fica em `lib/shared/network/http_client.dart`.

| Método | Rota | Ação |
| --- | --- | --- |
| `POST` | `/auth/register` | Cria uma conta |
| `POST` | `/auth/login` | Autentica e devolve o token |
| `GET` | `/products` | Lista produtos, com `categoryId` e `sort` opcionais |
| `GET` | `/cart` | Busca o carrinho |
| `POST` | `/cart/items` | Adiciona um item |
| `PATCH` | `/cart/items/{productId}` | Altera a quantidade |
| `DELETE` | `/cart/items/{productId}` | Remove um item |

As rotas do carrinho exigem o token, enviado como `Authorization: Bearer <token>`.

## Firebase

- **Analytics:** o `AnalyticsMixin` registra a abertura das telas que o utilizam. Também há eventos de login, cadastro, busca e botões como `add_to_cart`, `begin_checkout` e `purchase`.
- **Remote Config:** é carregado antes da primeira tela. Se a busca falhar, valem os últimos valores ativados ou os padrões.
- **Bloqueio por IP:** ao abrir, o app compara o IP do dispositivo na rede Wi-Fi com a `black_list`. Esse é o IP local, e não o IP público da conexão, então o recurso é um exercício e não uma medida de segurança.
- **Firestore:** o acesso passa pela interface `IFirestoreService`, com criação e leitura genéricas.

## Arquitetura

O código é organizado por funcionalidade, e o que é comum fica em `shared`.

```text
lib/
├── features/
│   ├── block/        # Tela de rede bloqueada
│   ├── cart/         # Carrinho e resumo do pedido
│   ├── home/         # Página inicial, categorias e produtos
│   ├── login/        # Autenticação
│   ├── recover/      # Recuperação de senha
│   └── signup/       # Cadastro
├── shared/
│   ├── network/      # Cliente HTTP e exceções
│   ├── services/     # Analytics, Firestore e Remote Config
│   ├── widgets/      # Componentes reutilizáveis
│   └── ...           # Cores, estilos, modais, SnackBars e utilitários
├── firebase_options.dart
├── initializer.dart  # Define a rota inicial (login ou bloqueio)
├── main.dart
└── routes.dart
```

As telas observam controllers baseados em `ChangeNotifier`, fornecidos com `provider`. Os controllers chamam os serviços, que acessam a API ou o Firebase e convertem as falhas em mensagens para o usuário.

## Principais pacotes

| Pacote | Uso |
| --- | --- |
| `provider` | Gerenciamento de estado |
| `dio` | Requisições HTTP |
| `firebase_core`, `firebase_analytics`, `firebase_remote_config`, `cloud_firestore` | Serviços do Firebase |
| `skeletonizer` | Estados de carregamento |
| `carousel_slider`, `smooth_page_indicator` | Carrossel e indicadores |
| `animated_snack_bar` | Mensagens de retorno |
| `easy_debounce` | Atraso no registro de buscas no Analytics |
| `network_info_plus` | Leitura do IP na rede Wi-Fi |
| `wakelock_plus` | Mantém a tela ligada com o app aberto |
| `intl` | Formatação |

## Próximos passos

- [ ] Enviar o pedido ao confirmar a compra
- [ ] Integrar a recuperação de senha
- [ ] Salvar a sessão e fazer o "Lembrar-me" funcionar
- [ ] Trocar o carrossel mockado por dados remotos
- [ ] Adicionar testes automatizados

## Autores

Desenvolvido por [Lucas Ramos dos Santos](https://github.com/LucasRDS2007), com contribuições de [vitor-dms](https://github.com/vitor-dms), durante o curso **+DEVS2BLU**.
