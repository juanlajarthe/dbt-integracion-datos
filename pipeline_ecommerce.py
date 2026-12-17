
import os
import time
from pathlib import Path

import httpx
from dotenv import load_dotenv

load_dotenv(Path(__file__).with_name(".env"))

from prefect import flow, task
from prefect_dbt import PrefectDbtRunner, PrefectDbtSettings


API = os.environ["AIRBYTE_API_URL"]
CONNECTION_ID = os.environ["AIRBYTE_CONNECTION_ID"]


def authenticate_airbyte(client):
    response = client.post(
        f"{API}/applications/token",
        json={
            "client_id": os.environ["AIRBYTE_CLIENT_ID"],
            "client_secret": os.environ["AIRBYTE_CLIENT_SECRET"],
            "grant-type": "client_credentials",
        },
    )
    response.raise_for_status()

    client.headers["Authorization"] = (
        f"Bearer {response.json()['access_token']}"
    )


@task(retries=2, retry_delay_seconds=15, log_prints=True)
def verify_airbyte_connection():
    with httpx.Client(timeout=30) as client:
        authenticate_airbyte(client)

        response = client.get(
            f"{API}/connections/{CONNECTION_ID}"
        )
        response.raise_for_status()

        connection = response.json()
        print("Conexion encontrada:", connection.get("name"))
        print("Estado:", connection.get("status"))


@task(log_prints=True)
def sync_airbyte():
    with httpx.Client(timeout=30) as client:
        authenticate_airbyte(client)

        response = client.post(
            f"{API}/jobs",
            json={
                "jobType": "sync",
                "connectionId": CONNECTION_ID,
            },
        )
        response.raise_for_status()

        job_id = response.json()["jobId"]
        print(f"Airbyte job iniciado: {job_id}")

        started = time.monotonic()
        authenticated_at = started

        while time.monotonic() - started < 3600:

            if time.monotonic() - authenticated_at > 600:
                authenticate_airbyte(client)
                authenticated_at = time.monotonic()

            response = client.get(f"{API}/jobs/{job_id}")
            response.raise_for_status()

            status = response.json()["status"]
            print(f"Job {job_id}: {status}")

            if status == "succeeded":
                return job_id

            if status in {
                "failed", "cancelled", "canceled", "incomplete"
            }:
                raise RuntimeError(
                    f"Sincronizacion fallida: {status}"
                )

            time.sleep(10)

        raise TimeoutError("Airbyte excedio el tiempo de espera")


@task(retries=1, retry_delay_seconds=30, log_prints=True)
def build_dbt(select=None):
    settings = PrefectDbtSettings(
        project_dir=os.environ["DBT_PROJECT_DIR"],
        profiles_dir=os.environ["DBT_PROFILES_DIR"],
    )

    runner = PrefectDbtRunner(settings=settings)

    command = ["build"]

    if select:
        command += ["--select", select]

    runner.invoke(command)

    print("Modelos y tests ejecutados correctamente.")


@flow(name="Ecommerce ELT Pipeline", log_prints=True)
def ecommerce_pipeline(
    run_extract: bool = True,
    dbt_select: str | None = None,
):
    verify_airbyte_connection()

    if run_extract:
        sync_airbyte()
    else:
        print(
            "Extraccion omitida: "
            "se utilizan los datos historicos de MotherDuck."
        )

    build_dbt(select=dbt_select)

    return {
        "status": "success",
        "extraction": "executed" if run_extract else "skipped",
    }


if __name__ == "__main__":
    ecommerce_pipeline(
        run_extract=os.getenv("RUN_EXTRACT", "false").lower() == "true"
    )
