# Base image can be overridden at build time.
ARG BASE_IMAGE=rockylinux:8
FROM ${BASE_IMAGE}

COPY scripts/system_update.sh /tmp/system_update.sh
COPY scripts/user_setup.sh /tmp/user_setup.sh
RUN bash /tmp/system_update.sh \
	&& bash /tmp/user_setup.sh \
	&& rm -f /tmp/system_update.sh /tmp/user_setup.sh

EXPOSE 22
WORKDIR /home/user
