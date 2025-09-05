FROM --platform=linux/amd64 python:3.11-slim

ARG SOLC_VERSIONS="0.8.28 0.8.21 0.8.19"
ENV DEBIAN_FRONTEND=noninteractive
ENV PATH="/root/.local/bin:${PATH}"

RUN apt-get update && apt-get install -y --no-install-recommends \
    default-jre-headless \
  && rm -rf /var/lib/apt/lists/*

RUN pip install --no-cache-dir certora-cli solc-select

RUN set -eux; \
    mkdir -p /root/.local/bin; \
    for v in ${SOLC_VERSIONS}; do \
      solc-select install "${v}"; \
      ln -sf "/root/.solc-select/artifacts/solc-${v}/solc-${v}" "/root/.local/bin/solc-${v}"; \
    done

# check installations
RUN python -V && pip show certora-cli | grep -E 'Name|Version' && java -version && \
    for v in ${SOLC_VERSIONS}; do "/root/.local/bin/solc-${v}" --version; done

WORKDIR /work
CMD ["bash"]
