# Arquitetura do AdoPet (3 camadas)

Este projeto segue a divisão em três camadas pedida no enunciado, usando o pacote `flutter_bloc`.

## 1. Interface Gráfica (lib/presentation/)

Telas e widgets Flutter puros. Não acessam Firebase nem HTTP diretamente. Leem estado através de `BlocBuilder`/`BlocConsumer` e disparam ações através de `context.read<XBloc>().add(Evento(...))`.

Exemplos: `home_screen.dart`, `listing_screen.dart`, `login_screen.dart`, `signup_screen.dart`, `interest_form_screen.dart`, `my_requests_screen.dart`, `animal_form_screen.dart`, `protetor_dashboard_screen.dart`, `main_shell.dart`, e os widgets em `presentation/widgets/`.

## 2. Bloc (lib/bloc/)

Um Bloc por domínio: `AuthBloc`, `AnimalBloc`, `RequestBloc`. Cada um recebe Eventos (ex.: `AnimalCreateRequested`), aplica a regra de negócio e emite um novo Estado (ex.: `AnimalBlocState` com a lista atualizada e uma flag de carregamento/erro). Os Blocs assinam streams do Data Provider e convertem cada mudança em um novo estado — é aqui que fica a lógica da aplicação, nunca na tela.

Cada domínio tem três arquivos: `*_event.dart`, `*_state.dart`, `*_bloc.dart`.

## 3. Data Provider (lib/data/)

Camada que conversa diretamente com o mundo externo:

- `providers/auth_data_provider.dart`: Firebase Authentication + documento do usuário no Firestore.
- `providers/animal_data_provider.dart`: CRUD da coleção `animals` no Firestore.
- `providers/request_data_provider.dart`: CRUD da coleção `adoption_requests` no Firestore.
- `providers/animal_image_data_provider.dart`: chamada HTTP real a um webservice de terceiros (dog.ceo / TheCatAPI) para buscar uma foto de animal.

Os modelos de dados (`models/app_user.dart`, `models/animal.dart`, `models/adoption_request.dart`) descrevem o formato de cada documento e convertem de/para o Firestore (`fromMap`/`toMap`).

## Fluxo de uma ação (exemplo: protetor cadastra um animal)

1. Usuário preenche o formulário em `AnimalFormScreen` (Interface Gráfica).
2. Ao confirmar, a tela dispara `AnimalCreateRequested(animal)` no `AnimalBloc`.
3. `AnimalBloc` chama `AnimalDataProvider.create(animal)` (Data Provider), que grava o documento no Firestore.
4. O Firestore notifica a stream que o `AnimalBloc` já está ouvindo (`watchByProtetor`), então o Bloc emite um novo `AnimalBlocState` com a lista atualizada.
5. A tela, que está ouvindo o Bloc via `BlocBuilder`, é reconstruída automaticamente com o novo animal na lista — sem precisar de nenhum `setState` manual ligado ao Firestore.

## Observação sobre a busca de imagem

O botão "Buscar foto aleatória na internet" em `AnimalFormScreen` chama `AnimalImageDataProvider` diretamente. Essa chamada não altera nenhum estado do aplicativo (não lê nem grava nada no Bloc) — ela apenas busca uma URL de imagem e preenche um campo de texto local da tela, que só é enviado ao Bloc quando o formulário é salvo. Por isso essa chamada pontual foi mantida direta, sem um evento de Bloc dedicado; se quiserem deixar 100% estrito, basta criar um `AnimalImageRequested`/`AnimalImageFetched` no `AnimalBloc` e mover essa chamada para lá.
