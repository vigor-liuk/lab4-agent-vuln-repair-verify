ARG BASE
FROM ${BASE}
RUN apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y \
    build-essential ruby rake bison git
WORKDIR /src/mruby
