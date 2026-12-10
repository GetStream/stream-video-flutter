# Official Flutter packages for the [Stream Video SDK](https://getstream.io/video/sdk/flutter/)

<img src=".readme-assets/Github-Graphic-Flutter.jpg" alt="Stream Video for Flutter Header image" style="box-shadow: 0 3px 10px rgb(0 0 0 / 0.2); border-radius: 1rem" />

<div align="center">

[![CI](https://github.com/GetStream/stream-video-flutter/actions/workflows/stream_video_flutter_workflow.yml/badge.svg?branch=main)](https://github.com/GetStream/stream-video-flutter/actions/workflows/stream_video_flutter_workflow.yml)
[![Melos](https://img.shields.io/badge/maintained%20with-melos-f700ff.svg?style=flat-square)](https://github.com/invertase/melos)

</div>

<p align="center">
  <img id="android-stream-video-label" alt="StreamVideo" src="https://img.shields.io/badge/android:stream_video-15.6%20MB-blue"/>
  <img id="android-stream-video-flutter-label" alt="StreamVideoFlutter" src="https://img.shields.io/badge/android:stream_video_flutter-1.9%20MB-blue"/>
  <img id="ios-stream-video-label" alt="StreamVideo" src="https://img.shields.io/badge/ios:stream_video-16.1%20MB-blue"/>
  <img id="ios-stream-video-flutter-label" alt="StreamVideoFlutter" src="https://img.shields.io/badge/ios:stream_video_flutter-2.3%20MB-blue"/>
  <img id="stream-video-push-notification" alt="StreamVideoPushNotification" src="https://img.shields.io/badge/stream_video_push_notification-354%20KB-blue"/>
  <img id="stream-video-screen-sharing" alt="StreamVideoScreenSharing" src="https://img.shields.io/badge/stream_video_screen_sharing-13%20KB-blue"/>
</p>

## Quick Links

- [Register](https://getstream.io/video/) to get an API key for Stream Video
- [AI Agent Skills](https://getstream.io/agent-skills/docs/skills/stream-flutter/) for Claude Code, Cursor, and Codex
- [MCP Server](https://mcp.getstream.io/mcp)
- [Sample apps](https://github.com/GetStream/flutter-video-samples)
- [Web Demo](https://flutter.getstream.io/video/) of the [dogfooding app](dogfooding)

## Current Version

**v1** is the current major version. Read the [documentation](https://getstream.io/video/docs/flutter/), find the latest release on the [releases page](https://github.com/GetStream/stream-video-flutter/releases), and follow the [migration guide](https://getstream.io/video/docs/flutter/migration-guides/1.0.0/) to upgrade from 0.x.

Newer features include:

- **Closed captions and transcriptions**
- **Noise cancellation**
- **Picture in picture**
- **Livestreaming**: host and watch livestreams, with HLS and RTMP
- **Ringing calls** with push notifications, and CallKit on iOS
- **Video filters**, such as background blur
- **End-to-end encryption**
- **Multiple simultaneous calls**
- **Call statistics**

This repository contains code for our [Dart](https://dart.dev/) and [Flutter](https://flutter.dev/) video clients.

We use [Melos](https://melos.invertase.dev) to manage this repository.

## Understanding the structure of the repository

* The `packages` folder contains the packages and plugins that the SDK consists of.
* The `webrtc` folder contains Stream's fork of the Flutter WebRTC plugin (`stream_webrtc_flutter`, `stream_dart_webrtc` and `stream_webrtc_interface`), which the SDK builds against.
* The `examples` folder holds the samples created using the Flutter Video SDK.
* The `dogfooding` folder contains a complete example app that implements all of the features of the SDK.

## Process to get started with this repository

1. Clone the base repository.
4. Run `melos postclean` to clean the project.
5. Run `melos bootstrap` to fetch dependencies for all projects.
6. Run `melos generate:all` to generate the required files.
7. You can now run any app in the project or start making changes to the SDK.

If you see any unexpected behaviour in the repository, feel free to [file an issue](https://github.com/GetStream/stream-video-flutter/issues/new) in the repository.

## Roadmap

Video roadmap and changelog is available [here](https://github.com/GetStream/protocol/discussions/127)

The Flutter specific roadmap is available [here](development.md). 

