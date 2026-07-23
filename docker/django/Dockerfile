FROM python:3.10-slim
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY . .
EXPOSE 8000
# Apply database migrations before launching Gunicorn
CMD ["sh", "-c", "python manage.py migrate && gunicorn goit.wsgi:application --bind 0.0.0.0:8000 --workers 3"]