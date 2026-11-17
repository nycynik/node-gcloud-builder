# Node + Gcloud + Firebase Builder Image

This repository builds a docker image used for building source from a node application that uses google cloud and firebase tools. This is just the image that is used to make the builds, not the source code of any specific app.

Builds via a jenkinsfile.


## Flutter

The image includes the Flutter SDK (Linux host test artifacts only — no Android/iOS toolchains) so `flutter test` can run in CI. The version is pinned via the `FLUTTER_VERSION` build arg in the Dockerfile; keep it in sync with the app's Flutter version. Override at build time with:

```sh
docker build --build-arg FLUTTER_VERSION=3.47.7 .
```
