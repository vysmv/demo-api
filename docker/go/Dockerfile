FROM golang:1.26.3-trixie

WORKDIR /app

RUN apt-get update && \
    apt-get install -y \
        git \
        postgresql-client \
        gosu \
        curl && \
    rm -rf /var/lib/apt/lists/*

RUN go install github.com/air-verse/air@v1.65.1

RUN curl -L https://github.com/golang-migrate/migrate/releases/download/v4.16.2/migrate.linux-amd64.tar.gz \
    | tar xvz && \
    mv migrate /usr/local/bin/migrate

ENV PATH="/root/go/bin:${PATH}"

ENV GOFLAGS="-buildvcs=false"

COPY go.mod go.sum ./

RUN go mod download

COPY . .

CMD ["bash", "./docker/entrypoint.sh"]