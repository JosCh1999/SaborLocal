# Configuración de Firebase para SaborLocal

## Estado Actual

El código de la aplicación está completo y sin errores de compilación. Sin embargo, **necesitas configurar Firebase** antes de poder ejecutar la aplicación.

## Pasos para Configurar Firebase

### Opción 1: Usar FlutterFire CLI (Recomendado - Más Fácil)

1. **Instalar FlutterFire CLI**:
   ```bash
   dart pub global activate flutterfire_cli
   ```

2. **Configurar Firebase**:
   ```bash
   cd d:\sabor_local
   flutterfire configure
   ```

3. **Seguir las instrucciones**:
   - Selecciona o crea un proyecto de Firebase
   - Selecciona las plataformas (Android, iOS, Web)
   - El CLI generará automáticamente `firebase_options.dart` con tus credenciales

4. **Ejecutar la app**:
   ```bash
   flutter run
   ```

### Opción 2: Configuración Manual

#### A. Crear Proyecto en Firebase Console

1. Ve a [Firebase Console](https://console.firebase.google.com/)
2. Clic en "Agregar proyecto"
3. Nombre: "SaborLocal" (o el que prefieras)
4. Sigue los pasos hasta crear el proyecto

#### B. Habilitar Servicios

1. **Authentication**:
   - En el menú lateral: Authentication → Get Started
   - Habilitar "Email/Password"

2. **Firestore Database**:
   - En el menú lateral: Firestore Database → Create database
   - Modo: "Start in test mode" (luego aplicaremos las reglas de seguridad)
   - Ubicación: Elige la más cercana a tu región

3. **Aplicar Reglas de Seguridad**:
   - En Firestore Database → Rules
   - Copia el contenido de `firestore.rules` y pégalo
   - Publicar

#### C. Configurar Android

1. En Firebase Console → Project Settings → Add app → Android
2. Package name: `com.example.sabor_local` (o el que prefieras)
3. Descargar `google-services.json`
4. Copiar a: `android/app/google-services.json`

5. Editar `android/build.gradle`:
   ```gradle
   dependencies {
       classpath 'com.google.gms:google-services:4.3.15'
   }
   ```

6. Editar `android/app/build.gradle`:
   ```gradle
   apply plugin: 'com.google.gms.google-services'
   
   android {
       defaultConfig {
           applicationId "com.example.sabor_local"
           minSdkVersion 21  // Importante para Firebase
       }
   }
   ```

#### D. Actualizar firebase_options.dart

1. Abre `lib/firebase_options.dart`
2. Reemplaza los valores `YOUR_*` con los de tu proyecto Firebase
3. Encuentra estos valores en: Firebase Console → Project Settings → Your apps

**Ejemplo**:
```dart
static const FirebaseOptions android = FirebaseOptions(
  apiKey: 'AIzaSyAbc123...',  // De Firebase Console
  appId: '1:123456789:android:abc123...',
  messagingSenderId: '123456789',
  projectId: 'saborlocal-12345',
  storageBucket: 'saborlocal-12345.appspot.com',
);
```

## Verificar Configuración

Una vez configurado Firebase, ejecuta:

```bash
flutter clean
flutter pub get
flutter run
```

## Datos de Prueba

Para probar la aplicación, crea usuarios en Firebase Console → Authentication:

### Usuario Administrador
- Email: `admin@saborlocal.com`
- Password: `admin123`
- Luego en Firestore, crea documento en colección `users`:
  ```json
  {
    "uid": "uid_del_usuario_creado",
    "email": "admin@saborlocal.com",
    "name": "Administrador",
    "phone": "1234567890",
    "role": "admin",
    "createdAt": "timestamp_actual",
    "orderHistory": []
  }
  ```

### Usuario Cliente
- Email: `cliente@test.com`
- Password: `cliente123`
- Rol: `customer` (por defecto)

### Otros Roles
- `kitchen` - Personal de cocina
- `employee` - Empleado (inventario)
- `manager` - Gerente (reportes)

## Solución de Problemas

### Error: "No Firebase App '[DEFAULT]' has been created"
- Verifica que `firebase_options.dart` tenga las credenciales correctas
- Asegúrate de que `Firebase.initializeApp()` se ejecute en `main()`

### Error de compilación en Android
```bash
cd android
./gradlew clean
cd ..
flutter clean
flutter pub get
```

### Problemas con dependencias
```bash
flutter pub cache repair
flutter pub get
```

## Próximos Pasos Después de Configurar

1. **Agregar Platos de Ejemplo**: Como admin, agrega algunos platos
2. **Crear Promociones**: Configura promociones para probar el banner
3. **Probar Flujos**: Prueba pedidos, reservas, etc.
4. **Personalizar**: Ajusta colores, logos, etc. según tu marca

## Contacto

Si tienes problemas con la configuración, revisa:
- [Documentación de FlutterFire](https://firebase.flutter.dev/)
- [Firebase Console](https://console.firebase.google.com/)
