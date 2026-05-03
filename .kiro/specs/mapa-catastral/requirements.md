# Documento de Requisitos - Mapa Feature (SISCAT)

## Introducción

La Mapa Feature es un componente central del Sistema Catastral Digital Multiplataforma (SISCAT) que permite a los usuarios visualizar, explorar e interactuar con predios en un mapa catastral interactivo. Esta feature integra capacidades de geolocalización, visualización de datos geoespaciales y búsqueda avanzada para proporcionar una experiencia intuitiva en la gestión catastral.

La feature se construye sobre la arquitectura Clean Architecture + BLoC existente en SISCAT, utilizando flutter_map como motor de mapas y Firebase Firestore como fuente de datos de predios.

---

## Glosario

- **Mapa_Catastral**: Interfaz visual interactiva que muestra predios georreferenciados en un mapa base
- **Predio**: Unidad de tierra identificada por coordenadas geográficas, polígono y atributos catastrales
- **Marcador**: Representación visual de un predio en el mapa (punto, polígono o ícono)
- **Polígono**: Geometría GeoJSON que define los límites de un predio
- **Zoom**: Nivel de ampliación del mapa (rango 0-18)
- **Pan**: Movimiento lateral del mapa sin cambiar el nivel de zoom
- **Rotación**: Giro del mapa alrededor de su centro
- **Geolocalización**: Determinación de la ubicación actual del dispositivo usando GPS
- **Ubicación_Actual**: Coordenadas (latitud, longitud) del dispositivo del usuario
- **Filtro_Zona**: Criterio de búsqueda que limita predios por municipio, vereda o región
- **Búsqueda_Predio**: Proceso de localizar un predio específico por nombre, matrícula o código predial
- **Información_Predio**: Panel que muestra detalles del predio seleccionado
- **Capa_Base**: Mapa de fondo (OpenStreetMap, satélite, etc.)
- **Capa_Predios**: Capa que contiene todos los marcadores de predios
- **Rendimiento**: Capacidad del mapa de mantener fluidez con múltiples predios (>100)
- **Accesibilidad**: Capacidad de usar la feature con lectores de pantalla y navegación por teclado
- **Persistencia**: Almacenamiento local de preferencias de visualización (zoom, centro, filtros)

---

## Requisitos Funcionales

### Requisito 1: Visualización Inicial del Mapa

**Historia de Usuario:** Como usuario de SISCAT, quiero ver un mapa interactivo al abrir la feature de Mapa, para poder visualizar mis predios georreferenciados.

#### Criterios de Aceptación

1. WHEN the Mapa_Feature is opened, THE Mapa_Catastral SHALL display a map centered at the user's municipality with zoom level 12
2. WHEN the Mapa_Catastral is displayed, THE Capa_Base SHALL show OpenStreetMap tiles
3. WHEN the Mapa_Catastral is displayed, THE Capa_Predios SHALL load and display all active predios belonging to the current user as markers
4. WHEN a Predio has a valid poligono, THE Mapa_Catastral SHALL render the polygon boundary on the map
5. WHEN a Predio has no poligono, THE Mapa_Catastral SHALL display a point marker at the predio's approximate center coordinates

---

### Requisito 2: Interacción Básica del Mapa

**Historia de Usuario:** Como usuario, quiero poder hacer zoom, pan y rotar el mapa, para explorar diferentes áreas y niveles de detalle.

#### Criterios de Aceptación

1. WHEN the user performs a pinch gesture on the map, THE Mapa_Catastral SHALL zoom in or out (zoom range 3-18)
2. WHEN the user performs a drag gesture on the map, THE Mapa_Catastral SHALL pan to the dragged location
3. WHEN the user performs a two-finger rotation gesture, THE Mapa_Catastral SHALL rotate the map
4. WHEN the user double-taps the map, THE Mapa_Catastral SHALL zoom in by one level
5. WHEN the user performs a long-press on the map, THE Mapa_Catastral SHALL display the coordinates of the pressed location

---

### Requisito 3: Visualización de Información del Predio

**Historia de Usuario:** Como usuario, quiero ver detalles de un predio al hacer clic en su marcador, para acceder a información catastral completa.

#### Criterios de Aceptación

1. WHEN the user taps on a Marcador, THE Mapa_Catastral SHALL display an Información_Predio panel with the predio's details
2. WHEN the Información_Predio panel is displayed, THE panel SHALL show: nombre, matrícula, código predial, municipio, vereda, dirección, área, avalúo catastral, uso de suelo
3. WHEN the Información_Predio panel is displayed, THE panel SHALL include a button to navigate to the predio's detail page
4. WHEN the user taps outside the Información_Predio panel, THE panel SHALL close
5. WHEN the user swipes down on the Información_Predio panel, THE panel SHALL close

---

### Requisito 4: Geolocalización del Usuario

**Historia de Usuario:** Como usuario, quiero ver mi ubicación actual en el mapa, para orientarme geográficamente.

#### Criterios de Aceptación

1. WHEN the Mapa_Feature is opened, THE Mapa_Catastral SHALL request location permissions from the device
2. WHEN location permissions are granted, THE Mapa_Catastral SHALL display a marker indicating the Ubicación_Actual
3. WHEN the user taps the "Mi Ubicación" button, THE Mapa_Catastral SHALL center the map on the Ubicación_Actual with zoom level 15
4. WHEN location permissions are denied, THE Mapa_Catastral SHALL display a message requesting permission
5. WHEN the device location changes, THE Ubicación_Actual marker SHALL update in real-time (within 5 seconds)

---

### Requisito 5: Filtrado de Predios por Zona

**Historia de Usuario:** Como usuario, quiero filtrar predios por municipio o vereda, para visualizar solo los predios de interés.

#### Criterios de Aceptación

1. WHEN the user opens the filter menu, THE Mapa_Catastral SHALL display a list of available municipios
2. WHEN the user selects a municipio, THE Capa_Predios SHALL display only predios from that municipio
3. WHEN a municipio is selected, THE Mapa_Catastral SHALL automatically zoom and center to show all filtered predios
4. WHEN the user selects a municipio, THE Mapa_Catastral SHALL display a secondary filter for veredas within that municipio
5. WHEN the user clears all filters, THE Capa_Predios SHALL display all active predios again

---

### Requisito 6: Búsqueda de Predios

**Historia de Usuario:** Como usuario, quiero buscar un predio específico por nombre, matrícula o código predial, para localizarlo rápidamente en el mapa.

#### Criterios de Aceptación

1. WHEN the user enters a search query in the search field, THE Mapa_Catastral SHALL filter predios by nombre, matrícula, or codigoPredial
2. WHEN search results are found, THE Mapa_Catastral SHALL highlight matching predios with a distinct color
3. WHEN the user taps on a search result, THE Mapa_Catastral SHALL center the map on that predio and display its Información_Predio
4. WHEN no search results are found, THE Mapa_Catastral SHALL display a message "No se encontraron predios"
5. WHEN the user clears the search field, THE Mapa_Catastral SHALL return to showing all filtered predios

---

### Requisito 7: Selección de Predio para Cálculo

**Historia de Usuario:** Como usuario, quiero seleccionar un predio desde el mapa para realizar cálculos de impuestos, para integrar la visualización con el módulo de cálculo.

#### Criterios de Aceptación

1. WHEN the user taps on a Marcador, THE Información_Predio panel SHALL display a "Calcular Impuesto" button
2. WHEN the user taps the "Calcular Impuesto" button, THE application SHALL navigate to the Cálculo_Feature with the selected predio pre-loaded
3. WHEN a predio is selected for calculation, THE Mapa_Feature SHALL pass the predio's ID and complete data to the Cálculo_Feature
4. WHEN the user returns from the Cálculo_Feature, THE Mapa_Catastral SHALL maintain its previous state (zoom, pan, filters)

---

### Requisito 8: Visualización de Múltiples Capas

**Historia de Usuario:** Como usuario, quiero cambiar entre diferentes capas base de mapas, para elegir la visualización que mejor se adapte a mis necesidades.

#### Criterios de Aceptación

1. WHEN the user opens the layer menu, THE Mapa_Catastral SHALL display options for: OpenStreetMap, Satélite, Terreno
2. WHEN the user selects a different Capa_Base, THE Mapa_Catastral SHALL switch to that layer without losing the current zoom, pan, or filter state
3. WHEN a Capa_Base is selected, THE Mapa_Catastral SHALL persist this preference locally
4. WHEN the Mapa_Feature is reopened, THE Mapa_Catastral SHALL load with the previously selected Capa_Base

---

### Requisito 9: Exportación de Vista del Mapa

**Historia de Usuario:** Como usuario, quiero capturar y compartir la vista actual del mapa, para documentar o compartir información catastral.

#### Criterios de Aceptación

1. WHEN the user taps the "Capturar Pantalla" button, THE Mapa_Catastral SHALL take a screenshot of the current map view
2. WHEN a screenshot is captured, THE application SHALL save it to the device's gallery
3. WHEN a screenshot is captured, THE application SHALL display a confirmation message with options to compartir or descartar
4. WHEN the user taps "Compartir", THE application SHALL open the device's share menu

---

### Requisito 10: Leyenda del Mapa

**Historia de Usuario:** Como usuario, quiero ver una leyenda que explique los símbolos y colores del mapa, para interpretar correctamente la información visual.

#### Criterios de Aceptación

1. WHEN the Mapa_Catastral is displayed, THE legend SHALL be visible in a corner of the screen
2. WHEN the legend is displayed, THE legend SHALL show: color/símbolo para predios activos, predios seleccionados, ubicación actual
3. WHEN the user taps the legend, THE legend SHALL expand to show detailed descriptions
4. WHEN the user taps the legend again, THE legend SHALL collapse

---

## Requisitos No Funcionales

### Requisito 11: Rendimiento del Mapa

**Historia de Usuario:** Como usuario, quiero que el mapa sea fluido y responsivo incluso con muchos predios, para una experiencia de usuario óptima.

#### Criterios de Aceptación

1. WHEN the Mapa_Catastral displays 100 or more predios, THE map rendering SHALL maintain 60 FPS
2. WHEN the user performs zoom or pan operations, THE map response time SHALL be less than 200ms
3. WHEN the Capa_Predios loads predios, THE initial load time SHALL be less than 2 seconds for up to 500 predios
4. WHEN the user performs a search query, THE search results SHALL be displayed within 500ms
5. WHEN the map is panned or zoomed, THE Mapa_Catastral SHALL use clustering for predios at zoom levels 3-10

---

### Requisito 12: Accesibilidad

**Historia de Usuario:** Como usuario con discapacidad visual, quiero poder usar la feature de Mapa con un lector de pantalla, para acceder a la información catastral.

#### Criterios de Aceptación

1. WHEN a screen reader is active, THE Mapa_Catastral SHALL provide semantic labels for all interactive elements
2. WHEN a screen reader is active, THE Marcadores SHALL be announced with their predio name and location
3. WHEN the user navigates with keyboard, THE Mapa_Catastral SHALL support Tab navigation through all controls
4. WHEN the user presses Enter on a Marcador, THE Información_Predio panel SHALL open
5. WHEN the Información_Predio panel is displayed, THE panel content SHALL be readable by screen readers

---

### Requisito 13: Persistencia de Preferencias

**Historia de Usuario:** Como usuario, quiero que el mapa recuerde mis preferencias de visualización, para una experiencia consistente.

#### Criterios de Aceptación

1. WHEN the user changes the zoom level, THE Mapa_Catastral SHALL save this preference locally
2. WHEN the user changes the map center, THE Mapa_Catastral SHALL save this preference locally
3. WHEN the user applies filters, THE Mapa_Catastral SHALL save the filter state locally
4. WHEN the Mapa_Feature is reopened, THE Mapa_Catastral SHALL restore the previous zoom, center, and filter state
5. WHEN the user logs out, THE Mapa_Catastral SHALL clear all saved preferences

---

### Requisito 14: Sincronización de Datos

**Historia de Usuario:** Como usuario, quiero que el mapa se actualice automáticamente cuando se agregan o modifican predios, para ver información siempre actualizada.

#### Criterios de Aceptación

1. WHEN a new Predio is created in Firestore, THE Mapa_Catastral SHALL detect the change within 3 seconds
2. WHEN a Predio is updated in Firestore, THE Mapa_Catastral SHALL update the corresponding Marcador within 3 seconds
3. WHEN a Predio is deleted, THE Mapa_Catastral SHALL remove the corresponding Marcador within 3 seconds
4. WHEN the user is offline, THE Mapa_Catastral SHALL display cached predios
5. WHEN the user comes back online, THE Mapa_Catastral SHALL sync with Firestore and update any changes

---

### Requisito 15: Compatibilidad Multiplataforma

**Historia de Usuario:** Como usuario, quiero usar la feature de Mapa en Android e iOS con la misma funcionalidad, para una experiencia consistente.

#### Criterios de Aceptación

1. THE Mapa_Feature SHALL function identically on Android and iOS
2. WHEN the app runs on Android, THE Mapa_Catastral SHALL request location permissions using Android's permission system
3. WHEN the app runs on iOS, THE Mapa_Catastral SHALL request location permissions using iOS's permission system
4. WHEN the app runs on either platform, THE map rendering performance SHALL be equivalent (within 10%)

---

## Propiedades de Corrección (Correctness Properties)

Las siguientes propiedades de corrección se utilizarán para validar la implementación mediante Property-Based Testing:

### Propiedad 1: Invariante de Integridad de Predios

**Descripción:** El número de marcadores en el mapa nunca debe exceder el número de predios activos del usuario.

```
FOR ALL predios in Firestore WHERE userId == currentUser AND activo == true:
  COUNT(marcadores_en_mapa) <= COUNT(predios)
```

**Tipo de Prueba:** Property-Based Test
**Justificación:** Verifica que no haya duplicación de marcadores y que todos los predios se representen correctamente.

---

### Propiedad 2: Propiedad de Viaje Redondo - Zoom

**Descripción:** Hacer zoom in seguido de zoom out debe retornar al nivel de zoom original.

```
GIVEN initial_zoom_level = Z
WHEN user performs zoom_in() followed by zoom_out()
THEN final_zoom_level == Z
```

**Tipo de Prueba:** Property-Based Test
**Justificación:** Verifica que las operaciones de zoom sean reversibles y no causen desviaciones acumulativas.

---

### Propiedad 3: Propiedad de Viaje Redondo - Pan

**Descripción:** Hacer pan en una dirección seguido de pan en la dirección opuesta debe retornar al centro original.

```
GIVEN initial_center = (lat, lng)
WHEN user performs pan(dx, dy) followed by pan(-dx, -dy)
THEN final_center ≈ initial_center (within 0.0001 degrees)
```

**Tipo de Prueba:** Property-Based Test
**Justificación:** Verifica que las operaciones de pan sean reversibles y mantengan precisión geográfica.

---

### Propiedad 4: Invariante de Filtrado

**Descripción:** Cuando se aplica un filtro, todos los marcadores mostrados deben cumplir con los criterios del filtro.

```
FOR ALL marcador in mapa_visible:
  IF filter_municipio is set:
    marcador.predio.municipioId == filter_municipio
  IF filter_vereda is set:
    marcador.predio.vereda == filter_vereda
```

**Tipo de Prueba:** Property-Based Test
**Justificación:** Verifica que el filtrado funcione correctamente y no muestre predios que no cumplan los criterios.

---

### Propiedad 5: Invariante de Búsqueda

**Descripción:** Todos los resultados de búsqueda deben coincidir con la consulta de búsqueda.

```
FOR ALL resultado in search_results:
  resultado.nombre CONTAINS search_query OR
  resultado.matricula CONTAINS search_query OR
  resultado.codigoPredial CONTAINS search_query
```

**Tipo de Prueba:** Property-Based Test
**Justificación:** Verifica que la búsqueda solo retorne predios relevantes.

---

### Propiedad 6: Propiedad Metamórfica - Zoom y Visibilidad

**Descripción:** Aumentar el zoom debe mostrar más detalles sin cambiar la cantidad de predios visibles (excepto por clustering).

```
GIVEN zoom_level_1 < zoom_level_2
WHEN zoom changes from zoom_level_1 to zoom_level_2
THEN COUNT(visible_predios_at_zoom_2) >= COUNT(visible_predios_at_zoom_1)
```

**Tipo de Prueba:** Property-Based Test
**Justificación:** Verifica que el zoom no cause pérdida de información y que el clustering funcione correctamente.

---

### Propiedad 7: Invariante de Persistencia

**Descripción:** Las preferencias guardadas deben ser recuperadas exactamente como se guardaron.

```
GIVEN preferences = {zoom: Z, center: (lat, lng), filters: F}
WHEN preferences are saved and app is restarted
THEN restored_preferences == preferences
```

**Tipo de Prueba:** Property-Based Test
**Justificación:** Verifica que la persistencia local funcione correctamente sin corrupción de datos.

---

### Propiedad 8: Invariante de Sincronización

**Descripción:** El estado del mapa debe ser consistente con el estado en Firestore dentro de un margen de tiempo.

```
GIVEN predio_state_in_firestore = S
WHEN 3 seconds have passed
THEN predio_state_in_mapa == S
```

**Tipo de Prueba:** Integration Test (no PBT)
**Justificación:** Verifica que la sincronización con Firestore funcione correctamente. No es apropiado para PBT porque el comportamiento no varía significativamente con entrada aleatoria.

---

### Propiedad 9: Invariante de Geolocalización

**Descripción:** La ubicación actual mostrada en el mapa debe estar dentro de un margen de precisión del GPS.

```
GIVEN device_gps_location = (lat, lng)
WHEN ubicacion_actual_marker is displayed
THEN distance(marker_location, device_gps_location) <= 50 meters
```

**Tipo de Prueba:** Integration Test (no PBT)
**Justificación:** Verifica que la geolocalización sea precisa. No es apropiado para PBT porque depende de servicios externos (GPS).

---

### Propiedad 10: Propiedad de Idempotencia - Selección de Predio

**Descripción:** Seleccionar el mismo predio múltiples veces debe producir el mismo resultado.

```
GIVEN predio_id = P
WHEN user selects predio P multiple times
THEN selected_predio == P (every time)
AND información_predio_panel shows same data (every time)
```

**Tipo de Prueba:** Property-Based Test
**Justificación:** Verifica que la selección de predios sea idempotente y no cause efectos secundarios acumulativos.

---

## Notas Adicionales

### Dependencias Disponibles
- `flutter_map`: Motor de mapas
- `latlong2`: Manejo de coordenadas geográficas
- `geolocator`: Acceso a geolocalización del dispositivo
- `flutter_map_location_marker`: Marcador de ubicación actual
- `firebase_firestore`: Acceso a datos de predios
- `firebase_auth`: Autenticación de usuario

### Integración con Otras Features
- **Auth Feature**: Proporciona autenticación y userId actual
- **Predio Feature**: Proporciona datos de predios desde Firestore
- **Cálculo Feature**: Recibe predio seleccionado para cálculos de impuestos

### Consideraciones de Arquitectura
- Seguir Clean Architecture + BLoC pattern
- Usar BLoC para gestionar estado del mapa
- Implementar repositorio para acceso a datos de predios
- Usar casos de uso para lógica de negocio
- Separar presentación, dominio y datos

### Próximos Pasos
1. Revisión y aprobación de requisitos
2. Creación del documento de diseño
3. Generación de tareas de implementación
4. Implementación de features
5. Pruebas unitarias y de integración
6. Pruebas de aceptación

