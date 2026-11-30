# CUDA development image. Base image can be overridden at build time.
ARG BASE_IMAGE=rocky8-dev:latest
FROM ${BASE_IMAGE}

COPY scripts/update_cuda_toolkit.sh /tmp/update_cuda_toolkit.sh
RUN bash /tmp/update_cuda_toolkit.sh \
	&& rm -f /tmp/update_cuda_toolkit.sh

EXPOSE 22
WORKDIR /home/developer
