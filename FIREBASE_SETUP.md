# 🔥 Configuración de Firebase para SISCAT

## Paso 1: Crear proyecto en Firebase Console

1. Ve a [Firebase Console](https://console.firebase.google.com/)
2. Haz clic en "Crear proyecto"
3. Nombre: `siscat` (o el que prefieras)
4. Desactiva Google Analytics (opcional)
5. Crea el proyecto

## Paso 2: Configurar autenticación

1. En Firebase Console → Autenticación
2. Haz clic en "Comenzar"
3. Habilita:
   - ✅ Email/Contraseña
   - ✅ Google Sign-In

## Paso 3: Crear Firestore Database

1. Firebase Console → Firestore Database
2. Haz clic en "Crear base de datos"
3. Ubicación: Selecciona la más cercana a tu región
4. Modo de seguridad: **Modo de prueba** (para desarrollo)
5. Crea la base de datos

### Reglas de Firestore (Desarrollo)
```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Usuarios solo pueden leer/escribir sus propios datos
    match /users/{userId} {
      allow read, write: if request.auth.uid == userId;
    }
    
    // Predios: solo el propietario puede acceder
    match /predios/{predioId} {
      allow read, write: if request.auth.uid == resource.data.userId;
      allow create: if request.auth.uid == request.resource.data.userId;
    }
    
    // Cálculos: solo el propietario
    match /calculos/{calculoId} {
      allow read, write: if request.auth.uid == resource.data.userId;
      allow create: if request.auth.uid == request.resource.data.userId;
    }
    
    // Impugnaciones: solo el propietario
    match /impugnaciones/{impugnacionId} {
      allow read, write: if request.auth.uid == resource.data.userId;
      allow create: if request.auth.uid == request.resource.data.userId;
    }
  }
}
```

## Paso 4: Crear Storage para archivos

1. Firebase Console → Storage
2. Haz clic en "Comenzar"
3. Ubicación: Misma que Firestore
4. Modo de seguridad: **Modo de prueba**

### Reglas de Storage (Desarrollo)
```
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    // Usuarios pueden subir archivos a su carpeta
    match /users/{userId}/{allPaths=**} {
      allow read, write: if request.auth.uid == userId;
    }
    
    // Evidencias de impugnaciones
    match /impugnaciones/{impugnacionId}/{allPaths=**} {
      allow read, write: if request.auth.uid == resource.metadata.userId;
    }
  }
}
```

## Paso 5: Obtener credenciales

### Para Android:
1. Firebase Console → Configuración del proyecto
2. Haz clic en tu app Android
3. Descarga `google-services.json`
4. Coloca en: `android/app/google-services.json`

### Para iOS:
1. Firebase Console → Configuración del proyecto
2. Haz clic en tu app iOS
3. Descarga `GoogleService-Info.plist`
4. Abre Xcode: `ios/Runner.xcworkspace`
5. Arrastra el archivo a Xcode (asegúrate de marcar "Copy items if needed")

### Para Web:
1. Firebase Console → Configuración del proyecto
2. Copia la configuración de Firebase
3. Actualiza `lib/core/firebase/firebase_options.dart` con tus credenciales

## Paso 6: Actualizar firebase_options.dart

Reemplaza los valores demo con tus credenciales reales:

```dart
static const FirebaseOptions web = FirebaseOptions(
  apiKey: 'TU_API_KEY_AQUI',
  appId: 'TU_APP_ID_AQUI',
  messagingSenderId: 'TU_MESSAGING_SENDER_ID',
  projectId: 'tu-proyecto-id',
  authDomain: 'tu-proyecto.firebaseapp.com',
  databaseURL: 'https://tu-proyecto.firebaseio.com',
  storageBucket: 'tu-proyecto.appspot.com',
  measurementId: 'G-XXXXXXXXXX',
);
```

## Paso 7: Ejecutar la app

```bash
flutter pub get
flutter run
```

## Estructura de Firestore

```
firestore/
├── users/
│   └── {userId}
│       ├── email: string
│       ├── name: string
│       ├── cedula: string
│       ├── municipioId: string
│       ├── role: string (propietario|funcionario_catastral|admin)
│       ├── createdAt: timestamp
│       └── updatedAt: timestamp
│
├── predios/
│   └── {predioId}
│       ├── userId: string
│       ├── nombre: string
│       ├── matricula: string
│       ├── codigoPredial: string
│       ├── municipioId: string
│       ├── municipioNombre: string
│       ├── vereda: string
│       ├── direccion: string
│       ├── areaHectareas: number
│       ├── areaCatastralHectareas: number
│       ├── avaluoCatastral: number
│       ├── usoDeSuelo: string
│       ├── areaConstruida: number
│       ├── tieneConstrucciones: boolean
│       ├── porcentajeBosque: number
│       ├── porcentajeAgricola: number
│       ├── porcentajeZonaAlta: number
│       ├── porcentajeAgua: number
│       ├── poligono: object (GeoJSON)
│       ├── createdAt: timestamp
│       ├── updatedAt: timestamp
│       └── activo: boolean
│
├── calculos/
│   └── {calculoId}
│       ├── userId: string
│       ├── predioId: string
│       ├── avaluoBase: number
│       ├── coeficienteUso: number
│       ├── ajusteZona: number
│       ├── tarifaMunicipal: number
│       ├── impuestoTotal: number
│       ├── discrepancia: number
│       ├── createdAt: timestamp
│       └── updatedAt: timestamp
│
└── impugnaciones/
    └── {impugnacionId}
        ├── userId: string
        ├── predioId: string
        ├── calculoId: string
        ├── tipo: string (area|avaluo|clasificacion|otro)
        ├── descripcion: string
        ├── estado: string (pendiente|respondida|rechazada)
        ├── evidencias: array (URLs de Storage)
        ├── radicado: string
        ├── createdAt: timestamp
        └── updatedAt: timestamp
```

## Próximos pasos

1. ✅ Configurar Firebase
2. ✅ Actualizar `firebase_options.dart`
3. ✅ Ejecutar `flutter pub get`
4. ✅ Ejecutar `flutter run`
5. ⏳ Implementar features de Mapa, Cálculo e Impugnación

## Troubleshooting

### Error: "Firebase app not initialized"
- Asegúrate de que `FirebaseConfig.initialize()` se ejecute en `main()`

### Error: "Permission denied" en Firestore
- Verifica que las reglas de seguridad estén correctas
- En desarrollo, usa "Modo de prueba"

### Error: "Invalid API key"
- Verifica que `firebase_options.dart` tenga las credenciales correctas
- Regenera las credenciales en Firebase Console si es necesario

## Documentación oficial

- [Firebase Flutter Setup](https://firebase.flutter.dev/docs/overview)
- [Firestore Documentation](https://firebase.google.com/docs/firestore)
- [Firebase Authentication](https://firebase.google.com/docs/auth)
- [Firebase Storage](https://firebase.google.com/docs/storage)
