ARG BASE_IMAGE=rocky8-base:latest
FROM ${BASE_IMAGE}

COPY scripts/dev_dependencies.sh /tmp/dev_dependencies.sh
COPY scripts/developer_setup.sh /tmp/developer_setup.sh
COPY scripts/lua_lmod_easybuild.sh /tmp/lua_lmod_easybuild.sh
RUN bash /tmp/dev_dependencies.sh \
	&& bash /tmp/developer_setup.sh \
	&& bash /tmp/lua_lmod_easybuild.sh \
	&& rm -f /tmp/dev_dependencies.sh /tmp/developer_setup.sh /tmp/lua_lmod_easybuild.sh

WORKDIR /home/developer
