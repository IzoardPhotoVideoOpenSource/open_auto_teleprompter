# Android 1.0 launch assets

Publication metadata for The Considered Video, originally agreed 15 December 2026 and updated 24–25 December 2026 for replacement uploads and the promotional Short. The title, description and pinned comment have been approved by the maintainer, subject to final link verification. Issue #8 owns the film and excerpt; #10 owns wider announcements. Follow [Branding](../../BRANDING.md). This is preparation, not approval to publish. The description assumes that the official repository, signed APK and user guide have been published and their links verified. The pinned comment refers readers to the links in the description and can be added while the video is unlisted. Confirm final film content against the export, and adapt any claims or chapter names to what actually appears.

## Main film — YouTube title

A Free Teleprompter That Follows Your Voice | Open Auto Teleprompter

## Description (approved wording; canonical links pending public verification)

Open Auto Teleprompter is a free, open-source teleprompter for Android, and soon for iOS,  that follows your voice, allowing you to present naturally, change your pace and pause whenever you want.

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
https://github.com/IzoardPhotoVideoOpenSource/open_auto_teleprompter/releases/tag/v1.0.0

Source code and project information:
https://github.com/IzoardPhotoVideoOpenSource/open_auto_teleprompter

User guide:
https://izoardphotovideoopensource.github.io/open_auto_teleprompter/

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

## Pinned comment (approved; repost on replacement upload)

Open Auto Teleprompter is free and open-source software, developed to make scripted video presentations feel more natural.

You'll find links to download the application, access the user guide and explore the source code in the video description.

I'd be particularly interested to hear about your experiences with different phones, cameras, microphones and teleprompter setups.

If you're an iPhone or iPad user and would be interested in a future iOS version, please let me know here too.

Thanks for watching! See you next time.

Rhys

## Proposed upload settings

- Category: Howto & Style (agreed for both films on 23 December 2026).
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

## Original YouTube delivery

On 16 December 2026 the maintainer confirmed that the full film upload and YouTube processing were complete, HDR was delivered to capable devices, and SDR playback was verified. The title, description, tags, hashtags, chapter markers, thumbnail and subtitles were confirmed correctly configured. Chapters appear immediately before the hashtags in the description. The film is assigned to both The Considered Video and Open Auto Teleprompter playlists. The maintainer also confirmed on 16 December 2026 that the approved comment has been posted and pinned while the video is unlisted. Public release approval and final link verification remain separate from this delivery acceptance.

## Main film — replacement upload

The original upload was accepted on 16 December 2026. The replacement main film URL is confirmed by the maintainer on 25 December 2026 and is linked from the merged public-facing README (#5). On 25 December 2026 the maintainer confirmed that all replacement-film checks are complete and satisfactory; replacement delivery is accepted independently of the earlier upload. Preserve the accepted HDR delivery workflow and approved metadata above. In the description, insert the chapter list immediately before the hashtags.

The links above use the canonical repository name agreed under #1 and #6. The release and Pages guide have not been published. Verify the release page, downloadable APK and checksum, source and hosted guide on public/mobile access after explicit publication approval and before publishing the videos. Do not include draft-release URLs.

Review visible repository branding and filming configuration claims against the final edited film and qualified workflows. OpenPocketCine is the demonstrated remote preview application for the compact-camera setup; transparent overlay requires a compatible Android 11+ device, and direct DJI Mic 2 Bluetooth input was verified on Android 13 and 17 but did not provide usable input on the tested Android 10 device. Any on-screen refinements remain the maintainer's decision. Verify subtitles against the final dialogue and recheck chapter timings if the edit has changed.

Replacement main film URL: https://youtu.be/64MSkIJv1Sw (confirmed by maintainer; matches `README.md` on `main`). This unlisted URL is the intended public link; no visibility change is authorised.

The maintainer's 25 December acceptance covers HDR and SDR playback, sound, English subtitles, title, description, tags, hashtags, chapter timings, thumbnail, both playlists, Howto & Style category, the approved pinned comment and final filming/compatibility claims. Public release/guide/download link verification remains a separate publication gate. Keep the film unlisted until explicit approval.

## Promotional Short

### Editorial and delivery decisions

Use the Short to introduce the application and direct viewers to the main film, initially through YouTube Shorts and Facebook. The completed Short runs 43 seconds, longer than the original 20–30 second editorial target. The maintainer confirmed on 25 December 2026 that the revised Short views well; retain this cut rather than shorten it merely to meet the original target. Produce a single vertical SDR master, not a landscape or HDR derivative. The master is retained locally for reuse.

The edit uses existing dialogue and footage: studio speech following with synchronized scrolling-script composites and studio B-roll; compact-camera/woodland footage and the OpenPocketCine transparent-overlay demonstration; a closing invitation to try the app and watch the full demonstration. Retain the genuine speech-following pause and resumption. The revised edit uses a Shorts safe-area template after the initial mobile playback test revealed interface overlap. The maintainer added music, fitted it to the edit and confirmed automatic ducking works with both the RØDE Wireless PRO and DJI Mic dialogue tracks. The final upload's audio balance, ducking and ending were accepted on 25 December 2026.

| Setting | Agreed delivery target |
| --- | --- |
| Aspect ratio and resolution | 9:16, 1080 × 1920 |
| Frame rate | 29.97 fps (non-drop-frame editing timecode) |
| Picture | SDR Rec.709, gamma 2.4; grade using the established NBCUniversal PQ-to-SDR LUT |
| Delivery | MP4, H.264, AAC at 48 kHz |
| Captions | English; final subtitles and visual presentation accepted 25 December 2026 |
| Final duration | 43 seconds (maintainer confirmed 25 December 2026) |
| Actual export properties | Agreed delivery target above; exact file properties were not independently inspected or separately recorded. Maintainer accepted final playback. |
| Music | Good Times — Patrick Patrikios; standard YouTube Audio Library licence, attribution not required (maintainer confirmed 25 December 2026) |

The maintainer supplied the track-specific YouTube Audio Library licence text on 25 December 2026: use in any of the creator's videos, including monetised videos, is permitted without attribution; YouTube may add artist and library credit; standalone distribution or performance of the music file is prohibited. The supplied terms impose no explicit platform restriction on videos incorporating the track. On that basis, reuse the finished Short on YouTube and Facebook, not the standalone music file. [YouTube's general Audio Library guidance](https://support.google.com/youtube/answer/3376882) does not guarantee off-platform claims handling; retain the supplied licence evidence, check Facebook's processing and use a YouTube link instead if a rights issue arises.

### YouTube metadata

Title:

A Free Teleprompter That Follows Your Voice

Description (prepared for the Short; final YouTube metadata accepted by maintainer):

Open Auto Teleprompter is a free, open-source teleprompter for Android, and soon for iOS, that follows your voice, allowing you to change pace, pause and present naturally.

Watch the full demonstration to see how it works in the studio, with compact cameras on location and when filming directly on an Android phone.

#Teleprompter #OpenAutoTeleprompter #VideoProduction

Use the main film's relevant tags above as a starting point; final Short metadata was accepted by the maintainer on 25 December 2026. No music attribution is required under the confirmed track licence. No chapter list or separate thumbnail asset is planned for the Short.

- Category: Howto & Style.
- Playlist: Open Auto Teleprompter.
- Original language: English (United Kingdom).
- Audience: not specifically made for children, subject to maintainer confirmation.
- Standard YouTube licence proposed; allow embedding.
- Visibility: unlisted during testing; do not publish or schedule without explicit approval.

### Related video and delivery acceptance

The maintainer confirmed on 25 December 2026 that the Short's Related video links to the accepted replacement main film, https://youtu.be/64MSkIJv1Sw. The link was also visible in the native YouTube app from another account during unlisted testing. The click-through is provided by YouTube, not the rendered picture. Use the same local SDR master for Facebook with its accompanying announcement link, subject to the confirmed embedded-music licence and normal platform checks.

Short replacement URL: https://youtube.com/shorts/Wgq-gGRzzyE (maintainer confirmed 25 December 2026).

The initial unlisted upload demonstrated the related-video link but revealed Shorts player controls obscuring the teleprompter script and title graphics. On 25 December 2026 the maintainer confirmed the revised Short views well and accepted its final audio balance, ducking, ending, English subtitles, YouTube title, description and other metadata, and Related video destination. Native mobile playback as an ordinary viewer is the primary safe-area reference; the mobile web interface may differ.

Production and delivery acceptance of the main film and 43-second Short is complete. This is maintainer acceptance of the final uploads, not an independent media-file inspection or publication approval. Keep both videos unlisted until explicit approval.

## Facebook Reel — initial announcement (#10)

Use the accepted 43-second vertical SDR master on the public Izoard Photo Video profile, after the main YouTube film and Short are public and verified. Upload the original local video master, not a download from YouTube. Do not post on the maintainer's personal profile or distribute to specialist groups during this initial phase. Check the selected public audience, preview, captions, audio and any embedded-music rights/processing notices before sharing; if a rights restriction arises, use a link to the YouTube film instead. Confirm that the accompanying full-film link is accessible to ordinary viewers on Facebook/mobile; if the Reel interface does not provide a usable link, use a companion public post on the same profile with the link, subject to maintainer approval.

### Reel details
#### Description

Open Auto Teleprompter is a free, open-source teleprompter that follows your voice.

I developed it for my own video production work, and I'm now making it freely available to other creators.

It follows your words as you speak, so you can change pace, pause and present naturally instead of trying to keep up with a moving script. It is free, open source and available for Android, with an iOS version planned.

Watch the full demonstration:
https://youtu.be/64MSkIJv1Sw

Download Open Auto Teleprompter:
https://github.com/IzoardPhotoVideoOpenSource/open_auto_teleprompter/releases/tag/v1.0.0

I'd love to hear how you get on with it.

#Teleprompter #OpenAutoTeleprompter #VideoProduction

#### Tags

Open Auto Teleprompter, Free teleprompter, Android teleprompter,
Voice following teleprompter, Automatic teleprompter, Teleprompter app,
Open source software, Video production, Solo filmmaking,
Content creation, DJI Osmo Pocket

The description assumes the release and film are publicly available; do not post it before the publication gates in #1 and #10 have passed. The approved main-film description above provides the reusable longer announcement. Adapt rather than duplicate this copy for later specialist communities, subject to their current rules.

## Outstanding

- Both replacement uploads, their metadata, subtitles, Short Related video destination and music licensing are accepted. Final publication remains outstanding.
- Verify canonical public release, APK/checksum, project and hosted guide links following approved deployment. The maintainer has accepted the replacement film and its claims.
- Both final video URLs are recorded for #10; the README already links to the full film. Coordinate publication under #1: after explicit approval, publish the repository and matching release, deploy the user guide, verify public access and downloads, then publish the film and Short and proceed with #10 announcements. Do not publish, schedule or change repository visibility without explicit maintainer approval.

YouTube guidance: [video settings](https://support.google.com/youtube/answer/57404), [tags](https://support.google.com/youtube/answer/146402), [thumbnails](https://support.google.com/youtube/answer/72431), [chapters](https://support.google.com/youtube/answer/9884579).
