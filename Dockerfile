
FROM python:3.12-slim

WORKDIR /app

# Installer Flask
RUN pip install --no-cache-dir flask

# Copier le code de l'application
COPY tp_tests/ .

# Configurer Flask
ENV FLASK_APP=app.web:create_app
ENV FLASK_RUN_HOST=0.0.0.0
ENV FLASK_RUN_PORT=5000

# Exposer le port
EXPOSE 5000

# Lancer l'application
CMD ["flask", "run"]
