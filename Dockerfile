FROM alpine:3.11@sha256:bcae378eacedab83da66079d9366c8f5df542d7ed9ab23bf487e3e1a8481375d

RUN apk --no-cache --update add git python3 \
    && rm -rf /var/cache/apk/*

# reviewdog install script pinned to the v0.20.3 commit (immutable); the script
# itself verifies the downloaded release archive against its published checksums.
RUN wget -O /tmp/install-reviewdog.sh -q https://raw.githubusercontent.com/reviewdog/reviewdog/fd59714416d6d9a1c0692d872e38e7f8448df4fc/install.sh \
    && sh /tmp/install-reviewdog.sh \
    && rm /tmp/install-reviewdog.sh

COPY entrypoint.sh /entrypoint.sh
COPY converter.py /usr/local/bin/converter.py

ENTRYPOINT ["/entrypoint.sh"]
