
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
dbt deps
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

Se implementaron 19 pruebas automáticas:

- 14 tests nativos: unique, not_null, accepted_values y relationships.
- 3 tests de dbt-expectations: volumen, formato y rango.
- 2 singular tests: estadísticas positivas de Pokémon y consistencia de las métricas de ventas.

## Resultados de ejecución

dbt build ejecutó correctamente los 6 modelos
y las 19 pruebas de calidad.

Resultado: PASS=25 WARN=0 ERROR=0 SKIP=0 TOTAL=25

## Evidencias

La captura del DAG actualizado se encuentra en la misma carpeta del proyecto como CAPTURA_DAG_CLASE6.png.


