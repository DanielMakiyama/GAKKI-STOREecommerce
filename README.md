# GAKKI STORE — Ambiente e deploy

E-commerce de instrumentos musicais — Laboratório de Engenharia de Software
(ADS, FATEC Mogi das Cruzes). Este README explica como montar o ambiente do
zero, rodar o sistema e publicá-lo.

O projeto tem dois repositórios:

| Repositório | Conteúdo |
|---|---|
| [GAKKI-STOREecommerce](https://github.com/DanielMakiyama/GAKKI-STOREecommerce) (este) | backend Java, scripts do banco, testes automatizados |
| [frontGAKKI-ecommerce](https://github.com/DanielMakiyama/frontGAKKI-ecommerce) | frontend React |

---

## 1. Versões e pré-requisitos

| Ferramenta | Versão usada | Mínimo | Para quê |
|---|---|---|---|
| Git | 2.x | — | clonar os repositórios |
| JDK (Java) | 21 | 21 | backend |
| Maven | 3.9.11 (via `mvnw`, já incluso) | — | build do backend — **não precisa instalar** |
| Node.js | 22 LTS | 20.19 | frontend (Vite 8) |
| npm | 10 (vem com o Node) | — | dependências do frontend |
| PostgreSQL | 18 | 16 | banco de dados |
| Ollama | atual (testado em 0.40) | — | IA do chat de recomendação |
| Google Chrome | atual | — | só para a suíte Selenium |

Espaço em disco: cerca de 3 GB, quase tudo do modelo de IA (~2 GB).

Conferir o que já está instalado (PowerShell ou CMD):

```
git --version
java -version
node -v
npm -v
psql --version
ollama --version
```

No Windows, se `psql` não for reconhecido, ele fica em
`C:\Program Files\PostgreSQL\18\bin\psql.exe` — use o caminho completo ou
adicione essa pasta ao `PATH`.

---

## 2. Organização dos arquivos

```
GAKKI-STOREecommerce/                (backend)
├── banco/
│   ├── 01_criacao.sql               script de criação (tabelas, constraints, índices)
│   └── 02_carga.sql                 script de carga (dados da apresentação)
├── src/main/java/com/gakki/store/
│   ├── controller/                  endpoints REST — recebem e delegam
│   ├── service/                     regras de negócio e transações
│   │   └── ia/                      provedor Ollama, filtro de escopo e validador do chat
│   ├── repository/                  acesso a dados (Spring Data JPA)
│   ├── domain/                      entidades JPA (cliente, vendas, recomendacao)
│   ├── dto/                         records de request e response
│   ├── mapper/                      conversão entidade ↔ DTO
│   ├── security/                    JWT, filtro de autenticação
│   ├── auditoria/                   log de transação (RNF0012)
│   └── exception/                   erros padronizados (ProblemDetail)
├── src/main/resources/
│   ├── application.yml              configuração (lê as variáveis do .env)
│   └── db/migration/                migrations Flyway V1–V20 + seeds V999–V1003
├── src/test/java/com/gakki/store/
│   ├── e2e/                         suíte Selenium (casos/, paginas/, apoio)
│   └── service/                     testes de unidade (serviços e chat)
├── scripts/limpar_dados_de_teste.sql
├── postman/                         coleção da API
├── .env.example                     modelo das variáveis — copie para .env
├── Dockerfile                       imagem do backend para publicação
└── pom.xml

frontGAKKI-ecommerce/                (frontend)
├── src/
│   ├── pages/                       telas (rotas)
│   ├── components/                  componentes reutilizáveis (gráfico, chat…)
│   ├── context/                     sessão, carrinho, favoritos
│   ├── api/client.js                único ponto de acesso à API
│   └── utils/
├── .env.example
├── Dockerfile, nginx.conf           publicação do build com Docker
├── vercel.json                      rotas do React na Vercel
└── package.json
```

---

## 3. Passo a passo (na ordem)

Rode **um comando por vez** e espere cada um terminar antes do próximo.

### 3.1 Clonar

```
git clone https://github.com/DanielMakiyama/GAKKI-STOREecommerce.git backend
git clone https://github.com/DanielMakiyama/frontGAKKI-ecommerce.git frontend
```

### 3.2 Banco de dados

Com o PostgreSQL instalado e rodando, crie o usuário e o banco (a senha do
`postgres` é a definida na instalação):

```
psql -U postgres -c "CREATE USER gakki WITH PASSWORD 'gakki';"
psql -U postgres -c "CREATE DATABASE gakki OWNER gakki;"
```

Depois escolha **uma** das duas formas de montar o banco — o resultado é o mesmo:

**A) Automática (recomendada).** Não faça nada agora: ao subir o backend
(passo 3.4), o Flyway aplica as migrations e os seeds no banco vazio.

**B) Pelos scripts.** De dentro da pasta `backend`:

```
psql -h localhost -U gakki -d gakki -f banco/01_criacao.sql
psql -h localhost -U gakki -d gakki -f banco/02_carga.sql
```

Os scripts já gravam o histórico do Flyway, então o backend reconhece o banco
como pronto e não tenta recriar nada.

O que a carga contém: 1 administrador, 8 clientes com endereços e cartões,
36 instrumentos em 8 categorias, cupons, 85 pedidos de jan/2025 a nov/2026
(o gráfico de análise tem dados no período 10/11/2025 a 15/03/2026) e o
histórico do chatbot.

### 3.3 IA (Ollama)

Instale o Ollama ([ollama.com/download](https://ollama.com/download)) e baixe
o modelo do chat (~2 GB):

```
ollama pull shizumaky08/gakki-v2
```

`gakki-v2` é o Llama 3.2 3B ajustado (QLoRA) com as vendas e avaliações da
loja. Para usar o modelo base sem ajuste, baixe `llama3.2:3b` e troque
`IA_MODELO_BASE` no `.env`. Não é preciso conta no Ollama para baixar.

O Ollama roda em segundo plano depois de instalado (ícone perto do relógio).
Se não estiver rodando: `ollama serve`.

### 3.4 Backend

```
cd backend
copy .env.example .env
```

(`cp .env.example .env` no Linux/macOS/Git Bash.)

Abra o `.env` e troque o `JWT_SECRET` por uma chave sua — os comandos para
gerar estão no próprio arquivo. Os demais valores já servem para rodar
localmente. **Nunca envie o `.env` para o Git** (ele está no `.gitignore`).

```
.\mvnw.cmd spring-boot:run
```

(`./mvnw spring-boot:run` no Linux/macOS.)

O primeiro build baixa as dependências e demora alguns minutos. Está pronto
quando aparece `Started GakkiStoreApplication`. A API fica em
`http://localhost:8080/api/v1`.

### 3.5 Frontend

Em **outro** terminal:

```
cd frontend
npm install
npm run dev
```

Abra `http://localhost:5173`. O `.env` do front é opcional: sem ele, a API é
`http://localhost:8080/api/v1`.

### 3.6 Entrar no sistema

A tela de login tem atalhos por perfil. Usuários da carga:

| Perfil | E-mail | Senha |
|---|---|---|
| Administrador | `admin@gakkistore.com` | `Admin@2026` |
| Gerente de vendas (autoriza preço abaixo da margem, RN0014) | `gerente@gakkistore.com` | `Gerente@2026` |
| Cliente de demonstração | `cliente@gakkistore.com` | `Cliente@2026` |
| Demais clientes | `maria.souza@example.com`, `joao.pereira@example.com`, `beatriz.lima@example.com`, `lucas.ferreira@example.com`, `carla.mendes@example.com`, `rafael.costa@example.com`, `ana.ribeiro@example.com` | `Senha@2026` |

A primeira resposta do chat demora mais (o modelo é carregado na memória);
as seguintes levam alguns segundos, dependendo do processador.

---

## 4. Variáveis de ambiente

Todas ficam no `backend/.env` (modelo em `.env.example`). Variáveis definidas
no sistema têm prioridade sobre o arquivo.

| Variável | Padrão | Para que serve |
|---|---|---|
| `DB_URL` | `jdbc:postgresql://localhost:5432/gakki` | endereço do banco |
| `DB_USERNAME` / `DB_PASSWORD` | `gakki` / `gakki` | usuário do banco |
| `JWT_SECRET` | *(obrigatória, sem padrão)* | chave de assinatura do token, mínimo 32 bytes |
| `CORS_ALLOWED_ORIGINS` | `http://localhost:5173` | origem permitida do front |
| `CARRINHO_PRAZO_BLOQUEIO` | `PT15M` | prazo de bloqueio do carrinho (RN0044) |
| `PAGAMENTO_DIGITOS_RECUSADOS` | `0000` | final de cartão recusado pela operadora simulada (RN0037) |
| `CATALOGO_VALOR_LIMITE_INATIVACAO` | `100.00` | preço abaixo do qual o instrumento parado é inativado (RF0013) |
| `CATALOGO_CARENCIA_DIAS` | `30` | dias desde o cadastro antes da inativação automática (RF0013) |
| `CATALOGO_CRON_INATIVACAO` | `0 0 3 * * *` | horário da rotina de inativação automática (RF0013) |
| `IA_URL` | `http://localhost:11434` | endereço do Ollama |
| `IA_MODELO_BASE` | `llama3.2:3b` | modelo do chat (o `.env.example` já usa `shizumaky08/gakki-v2`) |
| `IA_AQUECER` | `true` | carrega o modelo de IA na subida; use `false` onde não houver Ollama |
| `IA_NUM_GPU` | `0` | camadas na placa de vídeo; 0 = só processador |
| `IA_TIMEOUT` | `PT180S` | espera máxima pela resposta da IA |
| `LOG_SQL` | `INFO` | `DEBUG` mostra o SQL do Hibernate |
| `VITE_API_URL` *(frontend)* | `http://localhost:8080/api/v1` | endereço da API, lido no build do front |

Nenhuma chave real está no código nem no `application.yml`: tudo que é
segredo vem de variável de ambiente.

---

## 5. Testes automatizados

```
cd backend
.\mvnw.cmd test            # testes de unidade (serviços e chat) — não precisam de nada no ar
.\mvnw.cmd test -Pe2e      # suíte Selenium — exige banco, backend, frontend e Chrome
```

A suíte Selenium dirige o navegador pelas telas. As suítes do chatbot
(`casos/chatbot`) exigem também o Ollama no ar. Pelo IntelliJ: botão direito
na classe ou na pasta de testes → *Run*.

Para limpar os pedidos e carrinhos que as execuções deixam, sem perder a carga:

```
psql -h localhost -U gakki -d gakki -f scripts/limpar_dados_de_teste.sql
```

---

## 6. Publicação (deploy)

### 6.1 Build de produção

**Backend** — gera um único `.jar` executável:

```
cd backend
.\mvnw.cmd clean package -DskipTests
java -jar target/gakki-store-0.0.1-SNAPSHOT.jar
```

No servidor, defina as variáveis da seção 4 no ambiente (ou num `.env` na
pasta de onde o `.jar` é executado), com `JWT_SECRET` própria e
`CORS_ALLOWED_ORIGINS` com o endereço público do front. O banco é migrado
pelo Flyway na subida.

**Frontend** — gera arquivos estáticos em `dist/`:

```
cd frontend
set VITE_API_URL=https://seu-servidor/api/v1
npm run build
```

(`VITE_API_URL=... npm run build` no Linux/macOS; no PowerShell,
`$env:VITE_API_URL="..."`.) O conteúdo de `dist/` pode ser servido por
qualquer servidor estático. Com Docker, o repositório já traz `Dockerfile`
e `nginx.conf`:

```
docker build --build-arg VITE_API_URL=https://seu-servidor/api/v1 -t gakki-front .
docker run -p 80:80 gakki-front
```

Para o chat funcionar, o Ollama precisa estar acessível pelo backend no
endereço de `IA_URL`.

### 6.2 Publicar na internet (planos gratuitos)

Banco no [Neon](https://neon.com), backend no [Render](https://render.com) e
frontend na [Vercel](https://vercel.com). Os planos gratuitos bastam; não é
preciso cadastrar cartão. Tenha os dois repositórios na sua conta do GitHub
(faça um *fork* se não forem seus) e siga a ordem abaixo.

**1) Banco de dados — Neon**

1. Crie um projeto (PostgreSQL 18, região AWS US East 2 — Ohio).
2. Clique em **Connect**, desligue **Connection pooling** (o Flyway precisa de
   conexão direta) e copie o endereço, no formato
   `postgresql://USUARIO:SENHA@HOST/neondb?sslmode=require`.
3. Não rode nenhum script: na primeira subida do backend, o Flyway cria as
   tabelas e carrega os dados no banco vazio.

**2) Backend — Render**

1. **New → Web Service** e escolha o repositório `GAKKI-STOREecommerce`.
2. Language **Docker** (usa o `Dockerfile` da raiz), Region **Ohio**,
   instância **Free**.
3. Em **Environment Variables**, use **Add from .env** com o bloco abaixo,
   trocando `HOST`, `USUARIO` e `SENHA` pelos dados do Neon:

```
DB_URL=jdbc:postgresql://HOST/neondb?sslmode=require
DB_USERNAME=USUARIO
DB_PASSWORD=SENHA
IA_AQUECER=false
PORT=8080
```

4. Adicione também `JWT_SECRET` e clique em **Generate** (a chave precisa ter
   no mínimo 32 bytes).
5. Clique em **Deploy Web Service** e aguarde o status **Live**.
6. Teste `https://SEU-BACK.onrender.com/api/v1/categorias`: deve vir uma lista
   em JSON.

**3) Frontend — Vercel**

1. **Add New → Project**, importe `frontGAKKI-ecommerce` (preset **Vite**,
   plano **Hobby**).
2. Em **Environment Variables**, crie
   `VITE_API_URL=https://SEU-BACK.onrender.com/api/v1`.
3. Clique em **Deploy** e copie o endereço principal (em **Domains**). O
   `vercel.json` faz as rotas do React funcionarem ao recarregar a página.

**4) Liberar o frontend no backend (CORS)**

No Render, em **Environment**, crie
`CORS_ALLOWED_ORIGINS=https://SEU-FRONT.vercel.app` (sem barra no final) e
salve. Depois que o serviço reiniciar, abra o site e faça login.

**Limitações da publicação gratuita**

- O backend desliga após 15 minutos sem acesso; o primeiro acesso seguinte
  demora (abra o site alguns minutos antes de usar).
- O chat de recomendação fica indisponível: o Ollama e o modelo (~2 GB) não
  cabem no plano gratuito. Para usar o chat, rode o projeto localmente
  (seção 3) ou aponte `IA_URL` para um servidor próprio com Ollama.
- Use apenas dados fictícios: a tela de login tem atalhos de acesso por
  perfil, inclusive o de administrador.

---

## 7. Problemas comuns

| Sintoma | Causa e solução |
|---|---|
| `Port 8080 was already in use` | outro backend aberto. Feche-o, ou no PowerShell: `Get-NetTCPConnection -LocalPort 8080` e `Stop-Process -Id <id>` |
| backend não sobe e cita `JWT_SECRET` | o `.env` não existe na pasta `backend` ou a chave está vazia |
| `password authentication failed for user "gakki"` | usuário/senha do banco diferentes do `.env` — ajuste `DB_USERNAME`/`DB_PASSWORD` |
| chat responde "assistente indisponível" | Ollama fechado ou modelo não baixado: `ollama list` deve mostrar o modelo de `IA_MODELO_BASE` |
| texto da IA sem sentido | placa de vídeo incompatível: mantenha `IA_NUM_GPU=0` |
| site publicado abre, mas não carrega os produtos | confira `VITE_API_URL` na Vercel (com `/api/v1`) e `CORS_ALLOWED_ORIGINS` no Render (sem barra no final); ao mudar a `VITE_API_URL`, publique o front de novo |
| `ERR_CONNECTION_REFUSED` nos testes Selenium | frontend não está rodando (`npm run dev`) |
| `ollama pull` responde "invalid model name" | use o nome exato `shizumaky08/gakki-v2`, sem espaços |
