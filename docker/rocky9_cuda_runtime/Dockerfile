# CUDA runtime image. Base image can be overridden at build time.
ARG BASE_IMAGE=rocky9-base:latest
FROM ${BASE_IMAGE}

COPY scripts/update_cuda_runtime.sh /tmp/update_cuda_runtime.sh
RUN bash /tmp/update_cuda_runtime.sh \
	&& rm -f /tmp/update_cuda_runtime.sh

EXPOSE 22
WORKDIR /home/user
