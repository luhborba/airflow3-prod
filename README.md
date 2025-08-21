# Airflow Stack - Docker Compose

Este projeto provisiona um ambiente completo do Apache Airflow 3.0.5 com Python 3.10, Postgres e plugins customizados, usando Docker Compose.

---

## Pré-requisitos

- [Docker](https://docs.docker.com/get-docker/)
- [Docker Compose](https://docs.docker.com/compose/install/)

---

## Estrutura dos arquivos

```
.
├── dags/                # Suas DAGs do Airflow
├── logs/                # Logs do Airflow
├── plugins/             # Plugins customizados
├── create_admin.py      # Script para criar usuário admin automaticamente
├── requirements.txt     # Dependências Python e providers do Airflow
├── Dockerfile           # Customização da imagem do Airflow
├── docker-compose.yml   # Orquestração dos serviços
├── .env                 # Variáveis de ambiente (senhas, usuários, etc)
```

---

## Variáveis de ambiente

As principais variáveis estão no arquivo `.env`:

- `AIRFLOW_WWW_USER` e `AIRFLOW_WWW_PASSWORD`: usuário e senha do admin web
- `POSTGRES_USER`, `POSTGRES_PASSWORD`, `POSTGRES_DB`: credenciais do banco
- `AIRFLOW_UID`, `AIRFLOW_GID`: permissões de usuário
- `TZ`, `AIRFLOW_DEFAULT_TIMEZONE`: timezone do sistema e do Airflow

---

## Subindo o ambiente

1. **Construa a imagem customizada:**
   ```sh
   docker-compose build
   ```

2. **Suba todos os serviços:**
   ```sh
   docker-compose up -d
   ```
   
   ```sh
   docker-compose up --build -d
   ```

3. **Acesse a interface web:**
   - [http://localhost:8080](http://localhost:8080)
   - Use o usuário e senha definidos no `.env` (`AIRFLOW_WWW_USER` / `AIRFLOW_WWW_PASSWORD`)

---

## Como funciona a criação do usuário admin?

- O serviço `airflow-init` executa o script `create_admin.py` após migrar o banco, criando o usuário admin automaticamente com os dados do `.env`.
- Não é necessário criar o usuário manualmente.

---

## Parando e removendo tudo

Para parar e remover containers, redes e volumes:
```sh
docker-compose down -v
```

---

## Dicas

- Para instalar novos pacotes Python, adicione ao `requirements.txt` e rode `docker-compose build` novamente.
- Os logs do Airflow ficam em `./logs`.
- As DAGs devem ser colocadas em `./dags`.

---

## Problemas comuns

- **401 Unauthorized:** O usuário admin pode não ter sido criado corretamente. Confira os logs do `airflow-init`.
- **Porta 8080 não abre:** Verifique se o serviço `airflow` está rodando e se não há conflito de portas.

---

## Créditos

Baseado na [documentação oficial do Apache Airflow](https://airflow.apache.org/docs/)