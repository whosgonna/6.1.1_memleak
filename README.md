## FIXED

Fix was merged into master branch (PR [79f5265]https://github.com/kamailio/kamailio/commit/79f5265057c99a6058bb92a3c0992fa1b9b0c121)).
New container image `whosgonna/kam61leak:deb13_kamdev-nightly.2026-03-13` pushed
to docker repo as proof.


## Memory leak in Kamailio 6.1.1 TM module

Reproduced with a minimal kamailio config, all included into docker compose. Note
that my production environment is arm64 hosts (specifically running amazon linux
2023).  Reproduced on Mac (arm64) in this trivial example.

## Environment description
This example uses a host named `kam61` running Kamailio 6.1.1 on Debian 13 (from
deb.kamailio.org packages). Every 30 seconds, the dispatcher module sends
OPTIONS "pings" to twenty different "UAS" containers.  The "UAS" containers are
running Kamailio 6.0 on Debian 12, and just reply with '200 OK'.

Monitoring the shared memory usage on the `kam61` container shows a continuous
memory increase.


## Running the example and observing the problem.
Start the example:
```
docker compose up -d
```

Observe the memory usage of the `kam61` container by running the following
command:

```
docker compose exec kam61 kamcmd mod.mem_stats tm all
```

The shared memory usage will start around 5 MB, but after 15 minutes will have
risen to around 10 MB, and will continue to rise.
