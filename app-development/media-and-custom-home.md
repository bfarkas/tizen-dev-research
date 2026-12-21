# Media playback and custom-home options

What an app can realistically change on a 2018 Samsung Tizen 4.0 TV, using a
UE55NU8009 as the reference. The short version: app features are flexible, but
codec routing and the system launcher belong to the platform.

## The shared media pipeline

Web apps can play video through HTML5 `<video>` or through Samsung's
[AVPlay API](https://developer.samsung.com/smarttv/develop/api-references/samsung-product-api-references/avplay-api.html)
(`webapis.avplay`). Both use the platform media player and its hardware
decoders.

That means hardware-accelerated decoding of the formats the TV supports is
available to any app without extra work. It also means an app cannot add a
codec or audio path that the firmware does not implement.

Observed with web apps on the tested TV:

- MP4 files and HLS streams played in a plain `<video>`.
- **Low-latency HLS stalled** for about 86 seconds before the first frame. With
  low-latency mode turned off on the streaming server, the same live stream
  started after about 12 seconds.
- The video layer is toned differently from the page, so a video with a flat
  background can show as a lighter box on a matching panel.
- An animated WebP set to play once played twice. Cut it off with a timer and
  show a still image.

## DTS passthrough

DTS passthrough sends the undecoded DTS bitstream to an AV receiver over HDMI or
ARC. It depends on the platform audio sink and the TV's HDMI audio path, not on
the app's playback code.

- If the TV's own player does not pass DTS through, a third-party web app is
  unlikely to add it. AVPlay gives a web app more playback control than HTML5
  `<video>`, but whether it enables passthrough on this model was not verified
  and remains uncertain.
- The practical fix is usually on the media server: have it transcode DTS to
  Dolby Digital (AC3), which this TV passes over ARC without difficulty.
- Before writing an app, test a DTS file through the TV's built-in player. That
  establishes what the audio path supports independently of any app.

## Custom home screens

Samsung Smart Hub is a firmware component. Tizen TV does not offer third-party
apps a Home or launcher role, and a sandboxed app cannot intercept the physical
Home button or replace the system launcher.

Practical options, in increasing order of effort:

1. **Full-screen app with power-on launch.** Many Samsung TVs can start a
   selected or most-recent app when powered on. A signed full-screen app plus
   that setting gives a custom interface at startup. The Home button still
   returns to Smart Hub.
2. **Pin or favorite the app.** This changes where it appears in Smart Hub, not
   how Smart Hub works.
3. **A system launcher change.** Replacing the launcher is a firmware change,
   not an app package. It is outside the scope of app development and this
   repository. [home-band-alternatives.md](home-band-alternatives.md) reviews
   what tiz0wn's rooted Home-key remap shows and why it does not transfer to
   this TV.

[`cleanframe-tizen4/`](cleanframe-tizen4/) is a working example of the first
option: a signed full-screen web app with a simple app grid, an editor and an
explicit way back to Samsung Home.

## Summary

| Goal | Available to a signed app? |
|---|---|
| Hardware-decoded playback | Yes, through the platform player |
| DTS passthrough | Not demonstrated; constrained by the platform audio path |
| Custom full-screen interface at startup | Yes, with power-on launch |
| Replace Smart Hub or the Home button | No; this is firmware behavior |
