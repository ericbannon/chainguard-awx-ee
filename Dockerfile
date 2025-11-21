ARG EE_BASE_IMAGE=cgr.dev/chainguard-private/python:latest-dev
FROM ${EE_BASE_IMAGE}

USER root
# Install system and Python packages we need to *build* the EE (change python version for apks as needed)
RUN apk update && \
    apk add --no-cache \
        git \
        openssh-client \
        py3.13-ansible-runner \
        py3.13-ansible-core \
        py3.13-pyyaml \
    && rm -rf /var/cache/apk/*

# Copy builder definitions
COPY _build/requirements.txt /tmp/requirements.txt
COPY _build/requirements.yml /tmp/requirements.yml

# Install python deps
RUN pip install --no-cache-dir -r /tmp/requirements.txt

# Install Ansible collections 
RUN ansible-galaxy collection install -r /tmp/requirements.yml -p /usr/share/ansible/collections

ENV ANSIBLE_COLLECTIONS_PATHS=/usr/share/ansible/collections
ENV ANSIBLE_ROLES_PATH=/usr/share/ansible/roles
ENV ANSIBLE_LIBRARY=/usr/share/ansible/plugins/modules

USER 65532

ENTRYPOINT ["ansible-runner"]
CMD ["--help"]