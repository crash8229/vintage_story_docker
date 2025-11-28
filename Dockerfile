FROM ubuntu:jammy

RUN apt update
RUN apt install -y bash dotnet-runtime-8.0 screen
RUN apt install -y wget

ARG vs_uid=1000
ARG vs_gid=1000
RUN groupadd -g ${vs_gid} vintagestory
RUN useradd -m -g vintagestory -u ${vs_uid} vintagestory

ARG vs_version=1.25.5
USER vintagestory
RUN mkdir /home/vintagestory/server
WORKDIR /home/vintagestory/server
RUN wget -O /tmp/server.tar.gz https://cdn.vintagestory.at/gamefiles/stable/vs_server_linux-x64_${vs_version}.tar.gz
RUN tar -xf /tmp/server.tar.gz
RUN rm /tmp/server.tar.gz
RUN sed -i "s/DATAPATH=.*/DATAPATH='\/data'/" ./server.sh

USER root
VOLUME [ "/data" ]
RUN mkdir /data
RUN chown vintagestory:vintagestory /data
RUN apt purge -y wget
USER vintagestory

EXPOSE 42420/tcp
EXPOSE 42420/udp

COPY --chmod=755 start.sh /home/vintagestory/server/

ENTRYPOINT [ "./start.sh" ]
