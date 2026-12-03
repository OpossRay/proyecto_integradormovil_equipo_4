# Planifica — Práctica 07

## Arquitectura Flutter, componentes, paquetes y optimización

### Objetivo

Implementar una aplicación de gestión de tareas mediante una arquitectura por capas, administración del estado con Provider, componentes reutilizables y almacenamiento local.

### Funcionalidades

- Registro, edición y eliminación de tareas.
- Marcado de actividades completadas.
- Filtrado de tareas por estado.
- Indicador de progreso.
- Persistencia local mediante SharedPreferences y JSON.
- Registro de fechas mediante intl.
- Identificadores únicos mediante UUID.
- Diseño responsivo.
- Ejemplo guiado de administración del estado con Provider.

### Arquitectura

El proyecto se organiza en las carpetas models, providers, services, screens, widgets y theme, separando la interfaz gráfica, la administración del estado, los modelos de datos y los servicios de almacenamiento.

### Tecnologías y dependencias

- Flutter y Dart.
- Provider.
- SharedPreferences.
- UUID.
- Google Fonts.
- intl.

### Instalación y ejecución

```cmd
flutter pub get
flutter run
```

### Pruebas

```cmd
flutter analyze
flutter test
```

### Participantes y atribución

Adaptación individual: Charly.

Las aportaciones de la adaptación incluyen persistencia local, edición de tareas, registro de fechas, validaciones, corrección de desbordamientos, rediseño de componentes y ampliación de las pruebas unitarias.

### Proyecto integrador

Proyecto de Tópicos de Programación Móvil, equipo 4. Los conocimientos de arquitectura y administración del estado pueden aplicarse a los módulos del proyecto integrador.