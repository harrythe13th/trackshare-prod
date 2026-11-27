FROM golang:1.27.4-bookworm

## To compile:
## cd Trackshare/build/
## docker build . --tag trackshare-builder
## docker run --rm -it -v ../:/src/trackshare -w /src/trackshare trackshare-builder

RUN \
  apt-get update && \
  apt-get install -y ca-certificates openssl zip && \
  update-ca-certificates && \
  rm -rf /var/lib/apt

COPY go.mod /tmp/tmp/go.mod

RUN cd /tmp/tmp/ && go mod download && rm -r /tmp/tmp

COPY entrypoint.sh /entrypoint.sh

ENTRYPOINT ["/entrypoint.sh"]
