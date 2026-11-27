FROM golang:1.27.4-alpine AS build_base

## Usage:
## docker build . -t trackshare
## docker run -it -v trackshare-data:/app/data -v trackshare-config:/app/config -p 127.0.0.1:53842:53842 trackshare

RUN mkdir /compile && apk update && apk add --no-cache git
COPY . /compile
RUN cd /compile && go generate ./... && CGO_ENABLED=0 go build -ldflags="-s -w -X 'github.com/forceu/trackshare/internal/environment.IsDocker=true' -X 'github.com/forceu/trackshare/internal/environment.Builder=Project Docker File' -X 'github.com/forceu/trackshare/internal/environment.BuildTime=$(date)'" -o /compile/trackshare github.com/forceu/trackshare/cmd/trackshare


FROM alpine:3.23

RUN addgroup -S trackshare && adduser -S trackshare -G trackshare
RUN apk update && apk add --no-cache su-exec tini ca-certificates curl tzdata && \
	 mkdir /app && touch /app/.isdocker
COPY dockerentry.sh /app/run.sh

COPY --from=build_base /compile/trackshare /app/trackshare
WORKDIR /app

ENTRYPOINT ["/sbin/tini", "--"]
CMD ["/app/run.sh"]
HEALTHCHECK --interval=10s --timeout=5s --retries=3 CMD curl --fail http://127.0.0.1:53842 || exit 1
