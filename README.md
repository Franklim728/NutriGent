# NutriGent
Proyecto basado en aplicaciones de cocina (recetas) con un giro fitness al calcular las calorías de los ingredientes utilizados.

> **Estado:** en desarrollo (fase de planificación y primer sprint). Proyecto del módulo Proyecto Intermodular, 2º DAM-B, curso 2026/2027.

## ¿Qué problema resuelve?

- Decidir qué cocinar con los ingredientes disponibles lleva tiempo, y parte de la comida acaba en la basura.
- Quien quiere controlar su alimentación tiene que buscar cada receta y calcular sus valores nutricionales a mano.

NutriGent une las dos cosas en una aplicación sencilla, sin registro: eliges tus ingredientes, recibes recetas que los utilizan y consultas los valores nutricionales de cada ración.

## Funcionalidades previstas (versión 1)

- Buscar ingredientes por su nombre en español.
- Añadir y quitar varios ingredientes en una lista.
- Buscar recetas que contengan **todos** los ingredientes elegidos.
- Ver ingredientes, cantidades y preparación de una receta.
- Ver kcal, proteínas, grasas e hidratos por ración.
- Indicar qué ingredientes no se han podido calcular.
- Cambiar el número de raciones (por defecto, 4).
- Mostrar recetas guardadas si falla una API externa.
- Avisar si no hay conexión o no hay recetas.

**Fuera de esta versión:** cuentas de usuario, favoritos, perfil nutricional, traducción automática de recetas y publicación en Google Play.

## Arquitectura

Cliente-servidor. La aplicación Android solo se comunica con el servidor propio, que consulta la base de datos y las APIs externas.

```mermaid
flowchart LR
    A[App Android<br/>Kotlin + Jetpack Compose] -->|API REST| B[Servidor<br/>Ktor]
    B --> C[(PostgreSQL<br/>caché)]
    B -->|recetas| D[TheMealDB]
    B -->|nutrición| E[USDA FoodData Central]
```

El servidor se organiza en tres capas: **rutas** (reciben las peticiones), **servicios** (aplican la lógica) y **repositorios** (obtienen los datos).

## Tecnologías

| Parte | Tecnología |
|---|---|
| Cliente | Kotlin y Jetpack Compose (Android 8.0 o superior) |
| Servidor | Kotlin y Ktor |
| Base de datos | PostgreSQL 15 o superior |
| Despliegue | Docker en local |
| Recetas | TheMealDB (versión de pago) |
| Valores nutricionales | USDA FoodData Central |

## API REST

| Petición | Resultado |
|---|---|
| `GET /ingredientes?buscar=pol` | Ingredientes cuyo nombre contiene ese texto |
| `GET /recetas?ingredientes=1,5,8` | Recetas que contienen todos los ingredientes indicados |
| `GET /recetas/{id}` | Detalle de la receta y valores por ración |

## Base de datos

El modelo tiene cuatro tablas:

- `receta`: datos de cada receta (nombre, categoría, instrucciones, raciones).
- `ingrediente`: nombre en inglés y en español, y valores nutricionales por cada 100 g.
- `receta_ingrediente`: relación entre recetas e ingredientes, con cantidad original y gramos.
- `equivalencia`: convierte medidas como *cup* a gramos según el ingrediente.

El script completo está en [`bd/nutrigent_bd.sql`](bd/nutrigent_bd.sql).

## Estructura del repositorio

```
NutriGent/
├── app/       # Aplicación Android (Kotlin + Jetpack Compose)
├── backend/   # Servidor Ktor (API REST)
├── bd/        # Script SQL de la base de datos
└── docs/      # Documentación del proyecto
```

Se trabaja con una rama por funcionalidad.

## Configuración y claves de API

- Las claves de las APIs externas están **solo en el servidor** y no se suben nunca a Git.
- Se necesita una licencia de TheMealDB (pago único) y una clave gratuita de USDA FoodData Central.

## Instalación

> Pendiente. Los pasos de instalación y configuración se añadirán al terminar el sprint 3.

## Planificación

| Sprint | Fechas | Objetivo |
|---|---|---|
| 1. Backend | Diciembre y enero | API REST que busca recetas y calcula su nutrición |
| 2. App Android | Enero y febrero | Pantallas de ingredientes, recetas y detalle |
| 3. Integración | Febrero y marzo | Aplicación conectada al servidor, con avisos de error |

Metodología: Scrum adaptado a una persona, con tareas organizadas en GitHub Projects (columnas Backlog, En curso y Hecho).

## Limitaciones conocidas

- Los valores nutricionales son **orientativos** y dependen de la información de USDA.
- Si un ingrediente o una medida no se puede convertir a gramos, la app lo indica en lugar de estimarlo.
- Los nombres de los ingredientes se traducen con un diccionario propio de unos 100 ingredientes.
- Las recetas dependen de TheMealDB y de su disponibilidad.

## Fuentes y créditos

- [TheMealDB](https://www.themealdb.com/documentation): recetas.
- [USDA FoodData Central](https://fdc.nal.usda.gov/api-guide/): datos nutricionales (dominio público).

## Autor

Francisco Manuel Herrera Chamorro · 2º DAM-B · Proyecto Intermodular 2026/2027
