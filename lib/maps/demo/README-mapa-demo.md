Mapa Demo 2B - Preparación WMTS/WMS (isolate patch)

- Este directorio contiene una demo aislada para probar scaffolding 2B sin afectar el mapa MVP principal.
- Archivos:
  - mapa_demo_placeholder.dart: página de placeholder para indicar la ruta de 2B
  - mapa_demo_page.dart: página de prueba con dos switches que simulan la activación de WMTS/WMS, mostrando SnackBars de confirmación
  - mapa_demo_page.dart UI: controla igacWmsEnabled y sentinelWmsEnabled con dos toggles
  - mapa_demo_page.dart agrega ruta '/maps/demo' en app_router para facilitar pruebas rápidas
- Cómo probar:
  - Ejecutar la app y navegar a /maps/demo.
  - Activar/Desactivar IGAC WMTS/WMS y Sentinel WMTS/WMS para ver los SnackBars de confirmación
- Este patch no modifica la MVP 2A; es una ruta de prueba aislada para facilitar la transición a 2B.
