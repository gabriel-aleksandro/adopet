# Configuração do Firebase para o AdoPet

## 1. Criar o projeto no Firebase

1. Acesse https://console.firebase.google.com e clique em "Adicionar projeto".
2. Nomeie o projeto (ex.: `adopet-si700`) e conclua a criação.
3. Dentro do projeto, ative os seguintes produtos:
   - **Authentication** → aba "Sign-in method" → ative **E-mail/senha**.
   - **Firestore Database** → "Criar banco de dados" → modo de produção → escolha a região mais próxima (ex.: `southamerica-east1`).

## 2. Conectar o Flutter ao projeto

No terminal, dentro da pasta do projeto Flutter:

```
dart pub global activate flutterfire_cli
flutterfire configure
```

Selecione o projeto Firebase criado e as plataformas que for usar (Android/Web). Isso gera automaticamente o arquivo `lib/firebase_options.dart`, que o `main.dart` já importa.

## 3. Adicionar as dependências no pubspec.yaml

```yaml
dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.8
  firebase_core: ^3.6.0
  firebase_auth: ^5.3.1
  cloud_firestore: ^5.4.4
  flutter_bloc: ^8.1.6
  equatable: ^2.0.5
  http: ^1.2.2
```

Depois rode `flutter pub get`.

## 4. Regras do Firestore

No console, em Firestore Database → Regras, use como ponto de partida:

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && request.auth.uid == userId;
    }
    match /animals/{animalId} {
      allow read: if true;
      allow create: if request.auth != null;
      allow update, delete: if request.auth != null
        && request.auth.uid == resource.data.protetorId;
    }
    match /adoption_requests/{requestId} {
      allow read: if request.auth != null
        && (request.auth.uid == resource.data.userId || request.auth.uid == resource.data.protetorId);
      allow create: if request.auth != null;
      allow update, delete: if request.auth != null
        && (request.auth.uid == resource.data.userId || request.auth.uid == resource.data.protetorId);
    }
  }
}
```

Essas regras garantem o item "Autenticação" do enunciado: cada protetor só edita/remove os próprios animais, e cada adotante só vê/edita os próprios pedidos (o protetor vê os pedidos recebidos para os animais dele).

## 5. Estrutura de dados criada automaticamente

O app cria estas coleções sozinho, conforme o uso:

- `users/{uid}`: `email`, `displayName`, `role` (`adotante` ou `protetor`), `favoriteAnimalIds`.
- `animals/{id}`: dados do animal + `protetorId` (dono) + `imageUrl`.
- `adoption_requests/{id}`: pedido de adoção, vinculado a `userId` e `protetorId`.

## 6. O que mostrar na apresentação

- Abra o **console do Firestore** na web, lado a lado com o app, e mostre os documentos sendo criados/alterados/removidos em tempo real conforme você interage com o app (isso é exigido explicitamente no item 3 do enunciado).
- Mostre a aba "Authentication" do console com os usuários cadastrados.
- Explique que a URL de imagem vem de uma chamada HTTP real (`dog.ceo` ou `thecatapi.com`) — é o requisito de "Internet" via WebService de terceiros.
