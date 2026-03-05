ARG KAM_VER=6.1
ARG DEB_VER=13

FROM debian:${DEB_VER}-slim
ARG DEB_VER
ARG KAM_VER

ARG REPO_BASE_URL=http://deb.kamailio.org
ARG KEYRING=/usr/share/keyrings/kamailio.gpg
ARG SIGNED="[signed-by=${KEYRING}]"
ARG DEBIAN_FRONTEND=noninteractive

## Use bash because of ths line in the RUN section:
##      rm -rf /var/lib/{apt,dpkg,cache,log}
SHELL ["/usr/bin/bash", "-c"]

RUN    apt update \
    && apt install -y --no-install-recommends wget gpg \
    && wget -O- ${REPO_BASE_URL}/kamailiodebkey.gpg | gpg --dearmor > $KEYRING \
    && . /etc/os-release \
    && APT_KAM_VER=`echo $KAM_VER | sed 's/\.//g'` \
    && REPO_FULL_URL="${REPO_BASE_URL}/kamailio${APT_KAM_VER}" \
    && APT_STRING="$SIGNED $REPO_FULL_URL $VERSION_CODENAME main" \
    && echo "deb     $APT_STRING" >  /etc/apt/sources.list.d/kamailio.list \
    && echo "deb-src $APT_STRING" >> /etc/apt/sources.list.d/kamailio.list \
    && apt update \
    && apt install -y --no-install-recommends \
            kamailio kamailio-extra-modules kamcli sngrep sip-tester netbase \
    && apt remove -y wget gpg \
    && apt clean \
    && apt-get autoremove --yes \
    && rm -rf /var/lib/{apt,dpkg,cache,log}/*

## Better terminal for sngrep
ENV TERM=screen

ENTRYPOINT ["kamailio", "-dDDE", "-u", "kamailio", "-g", "kamailio"]
