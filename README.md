# Fidelitity

App Flutter (dos modos: **negocio** y **cliente**) para cupones ligados a factura. **No usa red ni ERP**: franquicias, cupones y canjes se guardan solo en el dispositivo (`SharedPreferences`).

## Requisitos

- [Flutter](https://docs.flutter.dev/get-started/install) instalado y `flutter doctor` sin bloqueos críticos.

## Limitación importante

Los datos **no se sincronizan** entre teléfonos. Un cupón creado en un dispositivo no existirá en otro salvo que copies datos por tu cuenta.

## Ejecutar Flutter

```powershell
cd C:\src\fidelitity_app
flutter pub get
flutter run
```

Elige dispositivo o emulador cuando lo pida el comando.

## Probar el flujo

1. En **Ajustes**: crea al menos una franquicia, define contraseña de modo negocio y elige la franquicia para cupones.
2. **Modo negocio**: **Nuevo cupón con factura** → completa factura y descuento o regalía → **Generar cupón y QR**.
3. **Modo cliente**: **Escanear código QR del cupón** y luego **Canjear ahora**.

Para probar el escaneo necesitas ver el QR en una pantalla y la cámara en otra (por ejemplo dos dispositivos).

## Comandos útiles

```powershell
flutter analyze
flutter test
```
