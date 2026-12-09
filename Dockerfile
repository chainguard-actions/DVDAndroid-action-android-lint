FROM alpine:3.11@sha256:bcae378eacedab83da66079d9366c8f5df542d7ed9ab23bf487e3e1a8481375d

RUN apk --no-cache --update add git python3 \
    && rm -rf /var/cache/apk/*

# Install script fetched from a pinned reviewdog commit (tag v0.20.3); the script
# itself verifies the downloaded release archive against the release checksums file.
ARG REVIEWDOG_VERSION=v0.20.3
ARG REVIEWDOG_INSTALL_COMMIT=fd59714416d6d9a1c0692d872e38e7f8448df4fc
RUN wget -q -O /tmp/install-reviewdog.sh "https://raw.githubusercontent.com/reviewdog/reviewdog/${REVIEWDOG_INSTALL_COMMIT}/install.sh" \
    && sh /tmp/install-reviewdog.sh -b /bin "${REVIEWDOG_VERSION}" \
    && rm /tmp/install-reviewdog.sh \
    && reviewdog -version

COPY entrypoint.sh /entrypoint.sh
COPY converter.py /usr/local/bin/converter.py

ENTRYPOINT ["/entrypoint.sh"]
