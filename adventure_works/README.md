# Como executar o projeto dbt

[Visão geral e modelo de vendas](../README.md)

## Pré-requisitos

- Python com ambiente virtual, Git, dbt Core 1.12.8 e dbt-databricks 1.13.2. O ambiente original usa WSL. Prefira Python 3.12 ou 3.13 para evitar o aviso de compatibilidade do Pydantic v1 observado no Python 3.14.
- SQL Warehouse acessível, leitura das 14 fontes em `fea_academy.adventure_works` e permissão para criar schemas, views e tabelas no catálogo de destino.
- As fontes precisam estar carregadas. Consulte as [instruções de ingestão da Indicium](https://bitbucket.org/indiciumtech/databricks-datasources/src/main/).

## Instalação no Linux ou WSL

```bash
git clone https://github.com/GiovaniF25/Adventure-works-dbt.git
cd Adventure-works-dbt
python3 -m venv .venv
source .venv/bin/activate
python -m pip install dbt-core==1.12.8 dbt-databricks==1.13.2
cd adventure_works
```

## Perfil local

Adicione o bloco abaixo ao arquivo local `~/.dbt/profiles.yml`. Ajuste o schema de desenvolvimento para seu usuário. Defina as três variáveis de ambiente pela configuração segura do seu terminal. Mantenha o token e o perfil fora do Git.

```yaml
adventure_works:
  target: dev
  outputs:
    dev:
      type: databricks
      host: "{{ env_var('DATABRICKS_HOST') }}"
      http_path: "{{ env_var('DATABRICKS_HTTP_PATH') }}"
      token: "{{ env_var('DBT_ENV_SECRET_DATABRICKS_TOKEN') }}"
      catalog: aw_dev
      schema: giovani
      threads: 4
    prod:
      type: databricks
      host: "{{ env_var('DATABRICKS_HOST') }}"
      http_path: "{{ env_var('DATABRICKS_HTTP_PATH') }}"
      token: "{{ env_var('DBT_ENV_SECRET_DATABRICKS_TOKEN') }}"
      catalog: aw_prod
      schema: default
      threads: 4
```

A macro `macros/generate_schema_name.sql` conserva o prefixo individual em desenvolvimento. Somente a combinação do target `prod` e do catálogo `aw_prod` usa os nomes personalizados sem prefixo.

| Camada | Desenvolvimento com o perfil de exemplo | Produção |
|---|---|---|
| Staging | `aw_dev.giovani_staging` | `aw_prod.staging` |
| Intermediate | `aw_dev.giovani_intermediate` | `aw_prod.intermediate` |
| Marts | `aw_dev.giovani_marts` | `aw_prod.marts` |

## Executar e validar

Execute dentro da pasta que contém `dbt_project.yml`. Para validar todo o projeto em desenvolvimento, use:

```bash
dbt debug --target dev
dbt build --target dev
```

Para demonstrar separadamente a materialização, os testes de origem, os testes completos e o controle contábil:

```bash
dbt run
dbt test --select 'source:*'
dbt test
dbt test --select auditoria_vendas_brutas_2011
```

Para navegar pelo catálogo de modelos e pela linhagem local:

```bash
dbt docs generate
dbt docs serve
```

## Publicação

Antes de publicar, confirme que a macro está presente na versão utilizada. Sem ela, o dbt pode criar schemas com o prefixo `default_`. Com acesso autorizado ao catálogo de produção e a versão revisada, execute o comando abaixo. Ele recria as tabelas de consumo e atualiza as views de produção. Um push para o GitHub não dispara esse processo.

```bash
dbt build --target prod
```
