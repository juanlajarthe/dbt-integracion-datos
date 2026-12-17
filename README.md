
# Proyecto dbt – Integración de Datos

Proyecto desarrollado por Juan Lajarthe.

## Arquitectura

PokeAPI y MySQL → Airbyte → MotherDuck → dbt

## Modelos

| Capa | Modelos | Materialización |
|---|---|---|
| Staging | stg_pokemon, stg_orders | View |
| Intermediate | int_pokemon_details, int_orders_profit | View |
| Marts | obt_pokemon_complete, fct_daily_sales | Table |

## Instalación

Se utiliza Python 3.11 y el adaptador dbt-duckdb.

```bash
pip install -r requirements.txt
```

## Configuración

Configurar el perfil de dbt en ~/.dbt/profiles.yml
con el siguiente contenido:

```yaml
mi_proyecto_dbt:
  target: dev
  outputs:
    dev:
      type: duckdb
      path: md:my_db
      schema: main
      threads: 4
```

Se requiere acceso a MotherDuck y las tablas de origen
previamente cargadas mediante Airbyte.

## Ejecución

```bash
dbt debug
dbt build
```

## Documentación y linaje

```bash
dbt docs generate
dbt docs serve
```

## Calidad de datos

El proyecto cuenta con ocho pruebas de unicidad y
no nulidad sobre las claves de staging y marts.

Resultado obtenido: 6 modelos y 8 pruebas ejecutados
correctamente, sin errores ni advertencias.
