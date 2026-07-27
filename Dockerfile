FROM public.ecr.aws/docker/library/golang:1.26.5-alpine3.23 AS build

WORKDIR /src
COPY go.mod ./
COPY cmd ./cmd
RUN CGO_ENABLED=0 GOOS=linux go build -trimpath -ldflags="-s -w" -o /out/reliability-api ./cmd/api

FROM scratch
COPY --from=build /out/reliability-api /reliability-api
USER 65532:65532
EXPOSE 8080
ENTRYPOINT ["/reliability-api"]
