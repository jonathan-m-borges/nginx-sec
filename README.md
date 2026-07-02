# nginx-sec

Imagem Docker customizada do nginx com foco em segurança, compilando o módulo dinâmico `ngx_http_headers_more_filter_module` para remover cabeçalhos HTTP que expõem informações do servidor.

## Motivação

A imagem oficial `nginx:alpine` é compilada diretamente do fonte pelo time do nginx e **não é compatível** com os pacotes `nginx-mod-*` do Alpine (diferença de ABI). Este projeto resolve isso compilando o módulo `headers-more` usando exatamente os mesmos `configure flags` do binário oficial, garantindo compatibilidade total.

## O que este projeto faz

- Compila o módulo [`headers-more-nginx-module`](https://github.com/openresty/headers-more-nginx-module) como `.so` dinâmico em um estágio de build separado
- Gera uma imagem final limpa (`nginx:1.30.3-alpine`) sem ferramentas de compilação
- Remove os cabeçalhos `Server` e `X-Powered-By` das respostas HTTP
- Desativa o `server_tokens` para ocultar a versão do nginx

## Estrutura

```
.
├── Dockerfile              # Build multi-stage
├── config/
│   ├── nginx.conf          # Configuração principal (carrega o módulo .so)
│   └── default.conf        # Virtual host com remoção de cabeçalhos
├── docker-build.sh         # Build da imagem
├── docker-run.sh           # Executa o container localmente
├── docker-push.sh          # Publica no Docker Hub
└── docker-cp-config.sh     # Extrai configs de um container em execução
```

## Uso rápido

**Build:**
```sh
./docker-build.sh
```

**Executar localmente** (acesse em http://localhost:8080):
```sh
./docker-run.sh
```

**Publicar no Docker Hub:**
```sh
./docker-push.sh
```

## Cabeçalhos removidos

| Cabeçalho       | Sem este projeto          | Com este projeto |
|-----------------|---------------------------|------------------|
| `Server`        | `nginx/1.30.3`            | *(ausente)*      |
| `X-Powered-By`  | valor do framework/app    | *(ausente)*      |

Verificar com:
```sh
curl -I http://localhost:8080
```

## Script utilitário

Para extrair as configurações de um container em execução para a pasta `config/`:
```sh
./docker-cp-config.sh
```

## Requisitos

- Docker 20.10+

## Imagem base

`nginx:1.30.3-alpine`
