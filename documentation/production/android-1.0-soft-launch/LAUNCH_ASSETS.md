# Android 1.0 launch assets

Publication metadata for The Considered Video, 15 December 2026. The title, description and pinned comment have been approved by the maintainer, subject to final link verification. Issue #19 owns the film and excerpt; #21 owns wider announcements. Follow [Branding](../../BRANDING.md). This is preparation, not approval to publish. The description assumes that the official repository, signed APK and user guide have been published and their links verified. The pinned comment refers readers to the links in the description and can be added while the video is unlisted. Confirm final film content against the export, and adapt any claims or chapter names to what actually appears.

## YouTube title

A Free Teleprompter That Follows Your Voice | Open Auto Teleprompter

## Description (approved)

Open Auto Teleprompter is a free, open-source teleprompter for Android that follows your voice, allowing you to present naturally, change your pace and pause whenever you want.

Rather than adjusting your delivery to suit the scrolling speed of a conventional teleprompter, the teleprompter follows you.

I originally developed Open Auto Teleprompter for my own video production work, and I'm now making it freely available to other creators.

In this video, I'll demonstrate how the application can be used in different filming situations, from a conventional studio teleprompter to more compact camera arrangements and filming directly on an Android phone.

Key features

- Automatic speech-following and scrolling
- Natural changes in speaking pace, pauses and resumption
- Adjustable text size, width and display settings
- Mirrored display for conventional teleprompter rigs
- Transparent overlay for compatible Android camera applications
- Plain text and Markdown scripts
- English and French speech recognition
- On-device speech recognition, with no internet connection required once the necessary speech models have been downloaded
- Free and open-source software

Download Open Auto Teleprompter

Android application:
https://github.com/IzoardPhotoVideoOpenSource/auto_teleprompter/releases

Source code and project information:
https://github.com/IzoardPhotoVideoOpenSource/auto_teleprompter

User guide:
https://github.com/IzoardPhotoVideoOpenSource/auto_teleprompter/blob/main/documentation/user/index.md

This is the first public Android release of Open Auto Teleprompter. The application is distributed under the GNU General Public License, version 3 or later.

Support for iOS is planned for a future release.

I'd love to hear how you get on with it, particularly if you use it with different cameras, microphones and teleprompter arrangements. If you're interested in an iOS version, please let me know in the comments.

The Considered Video | Izoard Photo Video

#Teleprompter #OpenAutoTeleprompter #VideoProduction

## Tags (YouTube Studio Tags field)

Open Auto Teleprompter, Auto Teleprompter, free teleprompter, Android teleprompter, voice following teleprompter, speech following teleprompter, voice activated teleprompter, automatic teleprompter, teleprompter app, open source teleprompter, phone teleprompter, teleprompter for YouTube, video production, solo filmmaking, content creation, speech recognition, teleprompter software, camera teleprompter, The Considered Video, Izoard Photo Video

## Hashtags

Use #Teleprompter #OpenAutoTeleprompter #VideoProduction in the description. Optional for other promotional posts: #OpenSource #Android #Filmmaking #ContentCreation. Title, thumbnail and description take priority over keyword tags.

## Thumbnail

Use the approved [Soft Launch Thumbnail.png](Soft%20Launch%20Thumbnail.png), a dedicated YouTube thumbnail based on the opening title still with enlarged typography for readability.

## Chapters

```text
00:00 Intro
00:50 Why I developed Open Auto Teleprompter
01:40 How speech following works
03:10 Using a traditional studio teleprompter
04:18 A compact camera setup
06:00 Filming with a single Android phone
07:58 Getting started
09:03 Downloading Open Auto Teleprompter
09:55 Feedback and future development
```

Chapter timings supplied by the maintainer; recheck against the final export if the edit changes.

## Pinned comment (approved and in place)

Open Auto Teleprompter is free and open-source software, developed to make scripted video presentations feel more natural.

You'll find links to download the application, access the user guide and explore the source code in the video description.

I'd be particularly interested to hear about your experiences with different phones, cameras, microphones and teleprompter setups.

If you're an iPhone or iPad user and would be interested in a future iOS version, please let me know here too.

Thanks for watching! See you next time.

Rhys

## Proposed upload settings

- Category: Science & Technology (Howto & Style also reasonable).
- Original language: English (United Kingdom), if offered. Correct captions against the actual audio; especially product and equipment names. Use English captions, optionally French translation later.
- Audience: not specifically made for children, subject to maintainer confirmation of final content.
- Allow embedding for README and announcements. Standard YouTube licence proposed for the film; the software's GPL licence does not automatically license the video.
- Upload privately for final checks, including sound, captions, HDR and SDR playback, and thumbnail appearance. Do not publish or schedule without explicit approval.

## Subtitles

English subtitles have been completed and verified in the DaVinci Resolve project. The maintainer confirmed the YouTube subtitles are correctly set up on 16 December 2026.

## HDR delivery and SDR conversion

The maintainer completed the film quality checks and approved the video on 15 December 2026. The YouTube SDR comparison used two uploads of the same HDR test sequence: `Trial HDR` (`Trial HDR.mp4`, default YouTube conversion) and `Trial HDR SDR` (`Trial HDR SDR.mkv`, with the original NBCUniversal conversion LUT attached). The maintainer judged the streamed SDR rendition with the LUT to be preferable. This is a practical visual assessment, not a measured colour accuracy test.

For the full film, retain the Rec.2020 ST2084 HDR master and remux it into Matroska using MKVToolNix, attaching the unmodified `5-NBCU_PQ2SDR_DL_RESOLVE17-VRT_v1.2.cube` as `application/x-cube`. The attachment supplies YouTube with a custom HDR-to-SDR conversion hint; it is not baked into the HDR picture. The test used mkvmerge v104.0 and confirmed the attachment and HDR colour signalling without muxing errors or warnings.

Example packaging command (substitute actual paths):

```sh
mkvmerge -o "Soft Launch HDR.mkv" \
  --attachment-mime-type application/x-cube \
  --attach-file "5-NBCU_PQ2SDR_DL_RESOLVE17-VRT_v1.2.cube" \
  "Soft Launch HDR.mp4"
mkvmerge -J "Soft Launch HDR.mkv"
```

Verify the final attachment and BT.2020/PQ signalling before uploading. See [YouTube HDR upload guidance](https://support.google.com/youtube/answer/7126552) and the [NBCUniversal LUT repository](https://github.com/digitaltvguy/NBCUniversal-UHD-HDR-SDR-Single-Master-Production-Workflow-Recommendation-LUTs).

## Final YouTube delivery

On 16 December 2026 the maintainer confirmed that the full film upload and YouTube processing were complete, HDR was delivered to capable devices, and SDR playback was verified. The title, description, tags, hashtags, chapter markers, thumbnail and subtitles were confirmed correctly configured. Chapters appear immediately before the hashtags in the description. The film is assigned to both The Considered Video and Open Auto Teleprompter playlists. The maintainer also confirmed on 16 December 2026 that the approved comment has been posted and pinned while the video is unlisted. Public release approval and final link verification remain separate from this delivery acceptance.

## Outstanding
- Produce the captioned 20–30 second excerpt.
- Verify the public release, signed APK and source/guide links before making the video public. Replace guide link with published guide URL if available.
- Confirm all described filming configurations against actual final footage and qualified workflows.
- Record approved public video/excerpt URLs for README and #21 after publication. Coordinate release order under #13.

YouTube guidance: [video settings](https://support.google.com/youtube/answer/57404), [tags](https://support.google.com/youtube/answer/146402), [thumbnails](https://support.google.com/youtube/answer/72431), [chapters](https://support.google.com/youtube/answer/9884579).
