# Plataforma educacional gamificada de conceitos fitness

Protótipo do TCC de Ciência da Computação (UTFPR, Medianeira): um aplicativo
Flutter que organiza conceitos fitness em trilhas de aprendizagem.

O conteúdo é introdutório e não substitui a orientação de profissionais
habilitados.

## Como rodar

Versões usadas: Flutter 3.47.9 e Dart 3.13.7.

```
flutter pub get
flutter run -d chrome
```

Testes:

```
flutter test
```

## Organização

- `lib/interface`: telas e tema
- `lib/dominio`: modelos e regras de negócio
- `lib/dados`: conteúdo da trilha (futuramente, o banco local)

## Estado atual

- Entrada local pelo nome, sem senha e sem servidor
- Trilha com o módulo 1 aberto e o módulo 2 bloqueado ("Lança em breve")
- Ainda não há quizzes, progresso nem dados salvos entre sessões
