# PySpark testing

The local testing stack is defined in `compose/pyspark.yaml` and is included
in the complete Compose stack. It runs Jupyter, a standalone Spark master,
and one resource-limited worker. Spark's master RPC port is private to the
Compose network.

## Start and access

From the repository root, start only this stack:

```bash
docker compose --env-file .env -f compose/pyspark.yaml up -d
docker compose --env-file .env -f compose/pyspark.yaml logs jupyter
```

Open `http://localhost:8888` and use the `JUPYTER_TOKEN` configured in `.env`.
The Spark master UI is at `http://localhost:8082`; the worker UI is at
`http://localhost:8083`. These ports bind to `127.0.0.1` by default. Set
`LAN_BIND_IP` to the server's LAN address only if LAN access is intended. Do
not expose the notebook or Spark UIs to the public internet.

Stop the containers without removing persisted files:

```bash
docker compose --env-file .env -f compose/pyspark.yaml stop
```

## Persistent files and Spark sessions

Notebook files persist under `data/pyspark/notebooks/`, Spark worker files
under `data/pyspark/work/`, and input files under `data/pyspark/data/`.
Override these paths with `PYSPARK_NOTEBOOK_LOCATION`,
`PYSPARK_WORK_LOCATION`, and `PYSPARK_DATA_LOCATION`. Jupyter's user must have
write access to those host directories. The notebook and input-data mounts
are shared with the Spark worker.

Use the Compose service hostname from notebook code to connect to the cluster:

```python
from pyspark.sql import SparkSession

spark = (
    SparkSession.builder
    .appName("local-test")
    .master("spark://spark-master:7077")
    .config("spark.driver.host", "jupyter")
    .config("spark.driver.bindAddress", "0.0.0.0")
    .getOrCreate()
)
```

The worker defaults to one core and 1 GiB of Spark worker memory. Container
CPU and memory limits further constrain Jupyter, the worker, and the master.
Set `SPARK_WORKER_CORES` or `SPARK_WORKER_MEMORY` to adjust worker resources.
Published ports can be changed with `JUPYTER_PORT`, `SPARK_MASTER_UI_PORT`,
and `SPARK_WORKER_UI_PORT`.
