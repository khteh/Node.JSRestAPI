# Run `npm run build_all` before building the image.
# Production dependencies, installed with the repository's npm workspaces layout. npm keeps some packages
# inside a workspace (src/<workspace>/node_modules, e.g. typeorm) rather than in the root node_modules, so
# this installs them where the code expects them.
# With the install stage, the image's packages come from npm ci --omit=dev running inside Docker, using only package.json and package-lock.json. Nothing in the Dockerfile copies node_modules from your machine any more. So excluding it from the build context:
# Speeds up every build: CI's node_modules holds 1,062 packages, development tools included. docker build would upload all of it to the Docker daemon before starting, only for none of it to be used.
# Keeps the image clean: the image's packages come only from the lockfile, never from whatever happens to be installed on the build machine. No development tools, and no packages built for the build machine's platform.
FROM node:26 AS dependencies
LABEL org.opencontainers.image.authors="Kok How, Teh <funcoolgeeek@gmail.com>"
WORKDIR /app
ADD package.json package-lock.json ./
ADD src/webapi.core/package.json src/webapi.core/
ADD src/infrastructure/package.json src/infrastructure/
ADD src/webapi/package.json src/webapi/
RUN npm ci --omit=dev --ignore-scripts

FROM node:26
LABEL org.opencontainers.image.authors="Kok How, Teh <funcoolgeeek@gmail.com>"
WORKDIR /app
# node_modules, src/<workspace>/node_modules and the package.json files they resolve through.
COPY --from=dependencies /app ./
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
