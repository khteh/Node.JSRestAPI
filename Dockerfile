FROM node:26
LABEL org.opencontainers.image.authors="Kok How, Teh <funcoolgeeek@gmail.com>"
WORKDIR /app
# The workspace bundles: webapi.core, infrastructure and webapi resolve to src/<workspace>/build/index.js.
ADD src/webapi.core/build src/webapi.core/build
ADD src/infrastructure/build src/infrastructure/build
ADD src/webapi/build src/webapi/build
# The server, its views and static files.
ADD build build
ADD config config
RUN openssl req -new -newkey rsa:4096 -x509 -nodes -days 365 -keyout server.key -out server.crt -subj "/C=SG/ST=Singapore/L=Singapore /O=Kok How Pte. Ltd./OU=Node.JSRestAPI/CN=localhost/emailAddress=funcoolgeek@gmail.com" -passin pass:Node.JSRestAPI -addext "subjectAltName = DNS:localhost"
# gRPC (grpc.port in config/)
EXPOSE 443 444
ENTRYPOINT ["node", "--trace-deprecation", "build/src/webapi/server.js"]
