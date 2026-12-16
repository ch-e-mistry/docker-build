# Többlépcsős (multi-stage) build: a Go fordító csak a builder lépcsőben van,
# a végső image egy kis Alpine, benne csak a lefordított bom program.
# bom: SBOM (Software Bill of Materials) készítő eszköz, https://github.com/kubernetes-sigs/bom
# Tesztelt verziók: golang 1.27.4-alpine3.24, alpine 3.24.4, bom v0.8.0

ARG GO_IMAGE="golang:1.27.4-alpine3.24"
ARG BASE_IMAGE="alpine:3.24.4"

FROM ${GO_IMAGE} AS builder
ARG BOM_VERSION="v0.8.0"
# Statikus bináris, nem függ a C könyvtártól
ENV CGO_ENABLED=0
RUN go install sigs.k8s.io/bom/cmd/bom@${BOM_VERSION}

FROM ${BASE_IMAGE}
COPY --from=builder /go/bin/bom /usr/local/bin/bom
# Ne root felhasználóként fusson
RUN adduser -D -u 10001 bom
USER bom
ENTRYPOINT ["bom"]
CMD ["version"]
