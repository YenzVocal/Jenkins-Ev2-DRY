#!/bin/bash

# Parada y remoción preventiva de contenedores previos para evitar conflictos de puertos
docker stop samplerunning 2>/dev/null
docker rm samplerunning 2>/dev/null
rm -rf tempdir

# Creación de la estructura del directorio temporal
mkdir tempdir
mkdir tempdir/templates
mkdir tempdir/static

cp sample_app.py tempdir/.
cp -r templates/* tempdir/templates/.
cp -r static/* tempdir/static/.

# Escritura automática del Dockerfile de producción
echo "FROM python" > tempdir/Dockerfile
# SOLUCIÓN CRÍTICA: Desactivamos la barra de progreso gráfica para evitar la creación de hilos en la VM
echo "RUN pip install --progress-bar off --no-cache-dir --trusted-host pypi.org --trusted-host pypi.python.org --trusted-host files.pythonhosted.org flask" >> tempdir/Dockerfile
echo "COPY ./static /home/myapp/static/" >> tempdir/Dockerfile
echo "COPY ./templates /home/myapp/templates/" >> tempdir/Dockerfile
echo "COPY sample_app.py /home/myapp/" >> tempdir/Dockerfile
echo "EXPOSE 9999" >> tempdir/Dockerfile
echo "CMD python3 /home/myapp/sample_app.py" >> tempdir/Dockerfile

cd tempdir
# Compilación usando la red nativa del host
docker build --network=host -t sampleapp .

# Publicación y mapeo del puerto 9999 solicitado por el requerimiento
docker run -t -d -p 9999:9999 --name samplerunning sampleapp
docker ps -a
