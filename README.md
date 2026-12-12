# bind-secondary

A container image that runs BIND 9 as an authoritative **secondary** DNS server for
`lab.ajarrah.300.ops` and `29.168.192.in-addr.arpa`, pulling the zones from the primary
(`dns.lab`, 192.168.29.10) over TSIG-signed zone transfers. Built for OPS300 (Lab 1/Lab 2, rebuilt
by a Jenkins pipeline for Assignment 1).

## No secrets in the repository or the image

The TSIG transfer key (`xfer.key`) is not committed and not copied into the image. Mount it
read-only when the container starts:

```
podman run -d --name bind-sec \
  -v ~/bind-secondary/xfer.key:/etc/bind/xfer.key:ro \
  -v /var/cache/bind-sec:/var/cache/bind \
  -p 30053:53/tcp -p 30053:53/udp \
  registry.assign.ajarrah.300.ops:5000/bPipeline trigger testind-secondary:<tag>
```

## Pipeline

`Jenkinsfile` (declarative) polls this repository every 2 minutes. On a new commit it runs on the
`podman` agent, builds the image with `podman build`, logs in to the private registry with the Jenkins
credential `registry-creds`, and pushes two tags: the Jenkins build number and the short commit SHA.
# Pipeline trigger test