Mapa Catastral - MVP 2A (Guía de verificación rápida)

- Objetivo: entregar un MVP estable para el módulo de mapas con capa base, dibujar polígonos y export/import de GeoJSON sin dependencias de WMTS/WMS.
- Archivos principales:
  - lib/features/mapa/presentation/pages/mapa_catastral_page.dart
- Cómo validar rápidamente:
  1) Ejecutar: flutter pub get; flutter run
  2) Abrir la pantalla de Mapa Catastral
  3) Tocar para añadir vértices hasta completar un polígono (cerrar al tocar cerca del primer vértice)
  4) Verificar cálculo de área en hectáreas (aprox.) al cerrar
  5) Exportar GeoJSON y pegar en un editor; importar GeoJSON para recargar el polígono
  6) Activar/desactivar capas base Satélite y Topográfico desde el menú Capas

- Notas:
  - WMTS/WMS IGAC y Sentinel quedan como scaffolding para iteraciones futuras; se habilitarán cuando la versión de flutter_map y las URLs soporten la API correctamente.
  - Este MVP mantiene la lógica de negocio separada de la UI y está preparado para recibir la integración del backend de clasificación de suelo cuando esté disponible.

Siguiente paso recomendado: avanzar a 2B para activar capas WMTS/WMS reales y la integración de clasificación de suelo.
