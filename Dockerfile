ARG GOLANG_VERSION=1.26.1

###################################################
# Build stage
# This stage compiles the Go application using the official Golang image
# Use this will ensure that the build environment is consistent and includes
# all necessary dependencies.
# At the end of this stage, we will have a statically linked binary that can 
# be copied to the final image.
# Using a multi-stage build allows us to keep the final image small and secure
# by only including the compiled binary and its necessary runtime dependencies
###################################################

FROM golang:${GOLANG_VERSION:-1.26.1} AS builder

WORKDIR /app
COPY . .
RUN go build -o server main.go

###############################################
# Final stage
# This stage uses a minimal base image to run the compiled Go binary
###############################################

FROM scratch

###################################################
# Metadata labels
# These labels provide information about the image, such as the maintainer, version, and description
# This is useful for documentation and for users who want to know more about the image
###################################################
LABEL maintainer="David Ferreira Lima"
LABEL email="davidferreiralima015@gmail.com"
LABEL github="https://github.com/davidferreiraa"
LABEL version="1.0"
LABEL description="A simple Go application built with a multi-stage Dockerfile"

###################################################
# Important labels for configuration
# These variables can be used to configure the application at runtime
###################################################
LABEL env="production"
LABEL traefik.enable="true"

USER 1001
COPY --from=builder /app/server /server
EXPOSE 8080
# fixed
ENTRYPOINT [ "./server" ]
# variable
# You can change it when you run the container, for example:
# docker run -p 8080:8080 nozer/docker-go <command-here>
# CMD [ "./serve" ]