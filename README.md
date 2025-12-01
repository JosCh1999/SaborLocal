# SaborLocal - Restaurante de Comida Típica Regional

Aplicación móvil Flutter para restaurante de comida típica regional con gestión completa de menú, pedidos, reservas e inventario.

## 🎯 Características Principales

### Para Clientes (HU-C)
- ✅ **HU-C1**: Ver platos del día y promociones especiales con banner carousel
- ✅ **HU-C2**: Reservar mesa o pedir para llevar con hora programada
- ✅ **HU-C3**: Ver origen e ingredientes detallados de cada plato
- ✅ **HU-C4**: Repetir pedidos previos con un solo click

### Para Empleados (HU-E)
- ✅ **HU-E1**: Admin - Configurar platos del día y promociones (CRUD completo)
- ✅ **HU-E2**: Cocina - Ver reservas y pedidos simultáneamente en cola unificada
- ✅ **HU-E3**: Empleado - Registrar disponibilidad de ingredientes con alertas de stock bajo
- ✅ **HU-E4**: Gerente - Ver ventas por plato y reportes analíticos

## 🛠️ Tecnologías

- **Framework**: Flutter 3.9.2+
- **Backend**: Firebase (Firestore + Authentication)
- **State Management**: Provider
- **UI**: Material Design con Google Fonts

## 📋 Requisitos Previos

- Flutter SDK 3.9.2 o superior
- Dart SDK
- Android Studio / VS Code
- Cuenta de Firebase

## 🚀 Configuración del Proyecto

### 1. Clonar el repositorio

```bash
cd sabor_local
```

### 2. Instalar dependencias

```bash
flutter pub get
```

### 3. Configurar Firebase

#### Opción A: Usar FlutterFire CLI (Recomendado)

```bash
# Instalar FlutterFire CLI
dart pub global activate flutterfire_cli

# Configurar Firebase
flutterfire configure
```

Selecciona tu proyecto de Firebase y las plataformas (Android/iOS).

#### Opción B: Configuración Manual

1. Crear proyecto en [Firebase Console](https://console.firebase.google.com/)
2. Agregar apps Android e iOS
3. Descargar archivos de configuración:
   - Android: `google-services.json` → `android/app/`
   - iOS: `GoogleService-Info.plist` → `ios/Runner/`

### 4. Configurar Firestore

1. En Firebase Console, habilitar **Cloud Firestore**
2. Copiar las reglas de seguridad desde `firestore.rules`
3. Aplicar las reglas en la consola de Firebase

### 5. Configurar Authentication

1. En Firebase Console, habilitar **Authentication**
2. Activar método de autenticación: **Email/Password**

### 6. Datos de Prueba (Opcional)

Para probar la aplicación, puedes crear usuarios con diferentes roles:

```javascript
// En Firestore, colección 'users'
{
  uid: "user_id_from_auth",
  email: "admin@saborlocal.com",
  name: "Administrador",
  phone: "1234567890",
  role: "admin", // customer, admin, kitchen, employee, manager
  createdAt: Timestamp.now(),
  orderHistory: []
}
```

## 📱 Ejecutar la Aplicación

### Android

```bash
flutter run
```

### iOS

```bash
cd ios
pod install
cd ..
flutter run
```

## 🏗️ Estructura del Proyecto

```
lib/
├── models/              # Modelos de datos
│   ├── user_model.dart
│   ├── dish_model.dart
│   ├── order_model.dart
│   ├── reservation_model.dart
│   ├── promotion_model.dart
│   └── ingredient_model.dart
├── services/            # Servicios de Firebase
│   ├── auth_service.dart
│   └── firestore_service.dart
├── screens/             # Pantallas de la app
│   ├── auth/           # Login y registro
│   ├── customer/       # Pantallas de cliente
│   ├── admin/          # Panel de administración
│   ├── kitchen/        # Panel de cocina
│   ├── employee/       # Gestión de inventario
│   └── manager/        # Reportes y analytics
├── widgets/             # Widgets reutilizables
│   ├── common/         # Botones, loading, etc.
│   └── customer/       # Widgets específicos
└── utils/              # Utilidades
    ├── constants.dart
    └── validators.dart
```

## 👥 Roles de Usuario

### Customer (Cliente)
- Ver menú y promociones
- Realizar pedidos para llevar o comer en el restaurante
- Hacer reservas de mesa
- Ver historial de pedidos
- Repetir pedidos anteriores

### Admin (Administrador)
- Gestionar platos (CRUD)
- Gestionar promociones (CRUD)
- Marcar platos como especiales del día
- Controlar disponibilidad de platos

### Kitchen (Cocina)
- Ver cola unificada de pedidos y reservas
- Actualizar estado de pedidos (pendiente → preparando → listo)
- Confirmar reservas y asignar mesas

### Employee (Empleado)
- Gestionar inventario de ingredientes
- Actualizar stock
- Ver alertas de stock bajo

### Manager (Gerente)
- Ver reportes de ventas
- Analizar ventas por plato
- Ver platos más vendidos
- Filtrar reportes por rango de fechas

## 🔐 Seguridad

Las reglas de Firestore implementan control de acceso basado en roles:
- Clientes solo pueden ver y crear sus propios pedidos/reservas
- Staff tiene acceso a funciones administrativas según su rol
- Datos sensibles protegidos con validación de permisos

## 📦 Dependencias Principales

```yaml
dependencies:
  firebase_core: ^2.24.0
  firebase_auth: ^4.16.0
  cloud_firestore: ^4.14.0
  provider: ^6.1.1
  google_fonts: ^6.1.0
  cached_network_image: ^3.3.0
  carousel_slider: ^4.2.1
  fl_chart: ^0.65.0
  intl: ^0.18.1
```

## 🐛 Solución de Problemas

### Error de compilación en Android
```bash
cd android
./gradlew clean
cd ..
flutter clean
flutter pub get
flutter run
```

### Error de Firebase no inicializado
Asegúrate de que `Firebase.initializeApp()` se ejecute antes de `runApp()` en `main.dart`.

### Problemas con dependencias
```bash
flutter pub cache repair
flutter pub get
```

## 📄 Licencia

Este proyecto es parte de un desarrollo académico/comercial para SaborLocal.

## 👨‍💻 Desarrollo

Desarrollado con Flutter y Firebase para proporcionar una solución completa de gestión de restaurante.

---

**SaborLocal** - Sabor auténtico, servicio digital 🍽️
