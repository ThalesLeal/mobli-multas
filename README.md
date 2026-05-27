# Mobli Multas (Flutter)

App mobile para agente registrar auto de infração com foto e consultar placa no DETRAN.

Repositório do app (separado do backend).

Backend (API): repositório `sistema de multas backend` — contrato em `docs/API_MOBILE.md`.

## Estrutura

```
lib/
├── core/          # HTTP, tema, storage, UI compartilhada
├── features/      # auth, veiculo, auto
└── main.dart
```

## Pré-requisitos

- [Flutter SDK](https://docs.flutter.dev/get-started/install)
- Backend rodando: `python3 manage.py runserver 0.0.0.0:8000`

## Rodar

```bash
flutter pub get

# Chrome
flutter run -d chrome

# Android emulador
flutter emulators --launch Pixel_7_API_35
flutter run -d emulator-5554

# iOS simulador
flutter run -d ios
```

## URL da API (automática)

Não aparece na tela de login. Por plataforma:

| Ambiente | URL |
|----------|-----|
| Chrome / iOS simulador | `http://127.0.0.1:8000` |
| Emulador Android | `http://10.0.2.2:8000` |

Produção ou celular físico:

```bash
flutter run --dart-define=API_BASE_URL=https://sua-api.exemplo.gov.br
```

## Build

```bash
./scripts/build_apk.sh    # Android APK
./scripts/build_ios.sh    # iOS IPA (Mac + Xcode)
```

## Fluxo

1. Login JWT  
2. Consultar placa (DETRAN)  
3. Registrar auto + foto  
4. Listar registros do agente  
