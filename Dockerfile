# fork from https://zenn.dev/hikarin/articles/dc3f820c020190
# Pinned to the last known-working digest; newer steamcmd:debian-12 images fail
# with "Missing configuration" (exit code 8) in BuildKit docker build contexts.
FROM steamcmd/steamcmd:debian-12@sha256:fbdfb12e3acdd38f41864a5cb7cfd15352a00b8657abceddf5d6b61bb9d9c248 AS build

RUN steamcmd +@sSteamCmdForcePlatformType linux +@sSteamCmdForcePlatformBitness 64 +login anonymous +app_update 2394010 validate +quit

FROM gcr.io/distroless/cc-debian12:nonroot AS base

COPY --from=build --chown=nonroot /root/.local/share/Steam/steamapps/common/PalServer/ PalServer/
COPY --from=build /root/.steam/sdk64/steamclient.so .steam/sdk64/
COPY --from=build /root/.steam/sdk32/steamclient.so .steam/sdk32/

EXPOSE 8211/udp
VOLUME /home/nonroot/PalServer/Pal/Saved

ENTRYPOINT ["./PalServer/Pal/Binaries/Linux/PalServer-Linux-Shipping", "Pal"]
CMD ["-useperfthreads", "-NoAsyncLoadingThread", "-UseMultithreadForDS"]
