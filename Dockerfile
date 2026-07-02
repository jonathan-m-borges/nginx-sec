# ============================================================================
# Stage 1 — Compila ngx_http_headers_more_filter_module como .so dinâmico.
#
# Por que multi-stage: o nginx:alpine oficial é compilado from source pelo
# time do nginx e NÃO usa o pacote apk do Alpine. Os pacotes
# nginx-mod-* do Alpine são incompatíveis com esse binário (ABI diferente).
#
# Solução: compilar o módulo usando a mesma imagem base e os mesmos
# configure flags do binário oficial, garantindo compatibilidade ABI.
# ============================================================================
FROM nginx:1.30.3-alpine AS builder

RUN apk add --no-cache \
        build-base \
        git \
        openssl-dev \
        pcre2-dev \
        zlib-dev \
        linux-headers

# Baixa o fonte do nginx na versão exata do binário instalado
RUN NGINX_VER=$(nginx -v 2>&1 | sed 's|.*nginx/||') \
    && wget -qO- "https://nginx.org/download/nginx-${NGINX_VER}.tar.gz" \
       | tar -xz -C / \
    && mv /nginx-${NGINX_VER} /nginx-src

# Clona o módulo headers-more (openresty/headers-more-nginx-module)
RUN git clone --depth=1 https://github.com/openresty/headers-more-nginx-module /headers-more

# Compila usando exatamente os mesmos configure flags do binário oficial
RUN cd /nginx-src \
    && eval ./configure \
        "$(nginx -V 2>&1 | grep 'configure arguments:' | sed 's/configure arguments: //')" \
        --add-dynamic-module=/headers-more \
    && make modules \
    && cp objs/ngx_http_headers_more_filter_module.so /ngx_http_headers_more_filter_module.so

# ============================================================================
# Stage 2 — Imagem final: apenas o .so compilado, sem ferramentas de build.
# ============================================================================
FROM nginx:1.30.3-alpine

COPY --from=builder /ngx_http_headers_more_filter_module.so \
                    /usr/lib/nginx/modules/ngx_http_headers_more_filter_module.so

COPY config/nginx.conf   /etc/nginx/nginx.conf
COPY config/default.conf /etc/nginx/conf.d/default.conf

EXPOSE 80
