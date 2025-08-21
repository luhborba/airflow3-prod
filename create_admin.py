import os
from airflow.www.security import AirflowSecurityManager
from airflow.www.app import create_app

username = os.environ.get("AIRFLOW_WWW_USER", "admin")
password = os.environ.get("AIRFLOW_WWW_PASSWORD", "admin")
email = os.environ.get("AIRFLOW_WWW_USER_EMAIL", "admin@example.com")

app = create_app()
with app.app_context():
    sm = AirflowSecurityManager()
    user = sm.find_user(username=username)
    if not user:
        sm.add_user(
            username=username,
            email=email,
            role="Admin",
            password=password,
            first_name="Admin",
            last_name="User"
        )
        print(f"User {username} created.")
    else:
        print(f"User {username} already exists.")