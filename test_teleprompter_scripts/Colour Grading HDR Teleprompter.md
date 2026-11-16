<!-- teleprompter-language: en-GB -->

# HDR Colour Grading in Davinci Resolve

## 0 - Hook
From mobile phones to large screen TV's, many modern devices are capable of displaying High Dynamic Range footage. Yet most content creators are ignoring the significant advantages of HDR video production. It's more accessible than many people imagine. 

With suitable source footage, an HDR-capable display, and a properly configured DaVinci Resolve project, it is possible to create attractive HDR video and publish it on YouTube. In fact it's no more difficult than creating SDR content. 

So that's what we're going to cover in this video.

I'm Rhys, and you're watching the IzoardPhoto Video channel.

:::stage
Ident Video
:::

## 0 - Introduction
In this video, we're going to concentrate on the process of grading and publishing HDR video. We'll look at how to set up the Resolve project, how to import footage from various cameras, how to grade using the normal Resolve tools, and how to export the final result in a form that we can publish on YouTube. 

Everything that we need for HDR grading is available in the free version of DaVinci Resolve. However, there is some tooling within the studio version that can be incredibly helpful. So we'll cover that too.

But we're going to start with how to verify that we're actually watching HDR video from YouTube.

## 1 - Recognising 
When we upload an HDR video, YouTube also creates an SDR version, which it serves to devices that can't display HDR. When we play the video, the version we receive depends on the device we're viewing on. This video was uploaded to YouTube in HDR. How can you tell if you're viewing the HDR version? Because if you're not, you might not be able to experience the benefits that grading in HDR brings.

Well, we can tell from the information and controls that YouTube displays around the video. If we're using a browser to view the video, the settings icon will carry a badge showing HDR for a high dynamic range video. 

If we're using the app, tapping on the settings icon brings up a menu. The Quality item will show the resolution, and will also show HDR for high dynamic range videos.

You might want to check now to see which version you're watching. By the way, when I made this video, in autumn 2026, YouTube had a specific issue in delivering HDR video to Google's own Chrome browser. The result was that the SDR versions of videos we're always being delivered, even if there was an HDR version available. Other browsers, such as Safari, were not affected. The YouTube app also worked correctly. 

## 2 - Project
High Dynamic Range videos can display a huge range of brightness values. To benefit from this, we need to record footage that captures the full range of brightness of the original scene. And that means using cameras that support some kind of Log format. Fortunately, there are now many options we can choose. These include modern mobile phones, action cameras, drones and professional grade video and hybrid cameras. 

:::stage
3 Camera Photo
:::

In this project, we'll use footage from a Find X9 Pro mobile phone, a DJI Osmo Pocket 3 gimbal camera and a Canon R5 MkII hybrid camera. Each of these can capture footage in log format. The formats differ, but that doesn't prevent us including their footage into a single project and grading the result for HDR.

For the Find X9 Pro, we'll use Oppo's O-Log format. I've covered this format, and how to grade SDR video using it, in other videos on the channel. They are linked in the description. 

For the DJI Osmo Pocket 3, we'll use Hybrid Log Gamma (HLG) format. This format is often found on action cameras and drones. HLG is an internationally recognised standard.  Now, the Pocket 3 can also shoot in a DJI proprietary format called D-Log M, but in this video we're using its footage to represent any camera that can record HLG.

Finally, for the Canon R5 MkII we'll use C-Log 2. That is Canon's most advanced professional log format.

The project set up in Resolve will allow us to import footage from these three separate cameras, convert it to a common working colour space, and then grade and render the final result. Let's open up Resolve, and take a look.

## 3 - Setup

Grading video for HDR delivery really does need a suitable display. As we'll see, HDR videos can include much brighter highlights than videos in standard dynamic range. SDR video typically tops out at a brightness of 100 nits. Nit, is just a shorthand term for a very specific measure of brightness. There are different standards for HDR video, but the one that we'll be using for YouTube tops out at 1000 nits. Grading it really does need a monitor that can deliver that level of brightness. Without it, we won't be able to see what the final version will actually look like.

When creating content for film, TV, or commercials, professional colourists will typically use expensive, external monitors that are regularly calibrated. But we don't need anything like that for our purposes. 

In fact, I just use my ageing M1 MacBook Pro, which has a Retina display. 

:::stage
Grading on MacBook video
:::

This is more than capable of supporting HDR grading for the sorts of video that I create. And I often use it on its own, when I'm grading away from my studio. 

Let's take a look at the project settings for grading HDR footage in Resolve. The ones we're really interested in, for HDR, are in the Color Management section. 

As usual, We're using the DaVinci YRGB Color science and a Timeline colour space of DaVinci Wide Gamut and DaVinci Intermediate. This gives us a huge colour space in which we can grade our footage without introducing artefacts. 

We'll be converting footage from each camera into this colour space. Once that is done, we can treat all of the footage the same way during grading.

The project's Output colour space is Rec.2020 with ST2084 1000 nit. The check box, indicating that we are mastering for 1000 nit maximum output, is also checked.

So why this particular choice? Well, the Rec.2020 colour space, which is much bigger than the Rec.709 colour space we use for SDR grading, is the one normally used for HDR video. It's as much an automatic choice for HDR grading as Rec.709 is for SDR. Likewise, the 1000 nit maximum brightness is also virtually ubiquitous for grading HDR.

When it comes to the transfer function, also often called 'gamma', there are two common HDR standards. YouTube supports both, because they have different purposes. The one we're using, ST2084, also known as 'PQ', is the one intended for pre-mastered content. That's exactly what we're creating. The other, HLG, is intended for broadcast material. It was created by the BBC and Japan's NHK so that a single video feed could support both HDR and older SDR televisions simultaneously. It is the very same format as the footage from the Osmo Pocket 3 camera that we're using in this video.

So, how do we make sure our display is correctly set up for grading HDR? Well, my MacBook's main display supports a variety of preset profiles. 

:::stage
MacBook colour profile video
:::

The one I use for HDR grading is called P3-ST 2084. Now, this is slightly different from what we've specified in the output transform for the Resolve project. It supports the same transfer function, ST 2084, but the colour space is P3, rather than Rec.2020. This is simply because few if any monitors can support the full Rec.2020 colour space. It's simply not possible with current display technology. The reality is that any device on which our video will be viewed in HDR will use the P3 colour space. It's much bigger than Rec.709, but is not as big as Rec.2020. The software driving the display performs the mapping from Rec.2020 to P3.

Any display being used for HDR grading probably needs to support P3 and ST2084, and, ideally, will have a maximum brightness of at least 1000 nits.

## 4 - Workflow

Right. We've established the project settings and the profile needed for the monitoring display. It's time to look at the grading workflow itself. In the project, I've loaded footage from each of the cameras. Let's start with the Find X9 Pro.

As usual, I've created a Group for the footage from each camera, and assigned that camera's clips to it. If you want more details about that process, I covered it in my video about grading footage from the Oppo Find X9. There's a link in the description.

Let's look at the Find X9 footage. This was shot in Oppo's O-Log format. In the Group Pre Clip area of the grade, I've created a node that converts the phone's footage to DaVinci Wide Gamut/DaVinci Intermediate, our working colour space.

As usual for Oppo footage, I'm using my free conversion LUT. You can find more details about that in my video on grading Oppo Log footage in the free version of Resolve. There's a link in the description for that one too.

Now, let's look at the footage from the Osmo Pocket 3. Remember that this was shot in HLG format. In the Group Pre Clip area for this footage, I've created a node that uses a Resolve Colour Space Transform. Its input colour space is Rec.2020 and its input gamma is Rec.2100 HLG(Scene). This is the normal combination for HLG footage from cameras. Its output is our working colour space of DaVinci Wide Gamut/DaVinci Intermediate.

Finally, let's look at the footage from the Canon R5 Mk II. This was shot in Canon's C-Log 2 format. Again, I'm using a Resolve Colour Space Transform in the Group Pre Clip area. This time, the input colour space is Canon Cinema Gamut and the gamma is Canon Log 2. The output is,of course, our working colour space of DaVinci Wide Gamut/DaVinci Intermediate.

So that's all the input conversions dealt with. Let's look at the output conversion.

In the Timeline area for the video, I have set up another Resolve Colour Space Transform. This one converts from our working colour space, of DaVinci Wide Gamut/DaVinci Intermediate, to our final output colour space of Rec.2020 and ST2084 1000 nit. This matches the output colour space that we defined in the project settings.

So let's recap what we've done so far. We have footage from 3 different cameras. We've converted all of it to a common working colour space. We've also converted from that working colour space to our output colour space, the one we'll use when sending the footage to YouTube. We're finally ready to grade!

## 5 Grading

For this tutorial, I'm going to do all the grading using the HDR wheels in Resolve. I'll put all of the modifications into a single node, for simplicity. By the way, we don't have to restrict ourselves to these tools just because we're grading HDR footage. We can use any of the tools available.Now 

### 5 Grading Shot 1

I'm going to start with a clip from the Canon R5 Mk II. This clip is a street scene from the village of Goult in Provence in Southern France. I chose this one, because it has a large brightness range, but there are no light sources, such as the sun, in the frame. 

Let's look at the waveform for this image. I'm using a particular setting within the Waveform scope to help with HDR grading. This is one of the tools I mentioned that is only available in the Studio version of Resolve. In the scope settings, I've chosen the Waveform Scale Style to be HDR(ST2084/HLG). The waveform scale now shows nit values. The scale actually goes up to 10,000 nits, but our grades will top out at the 1000 nit line. 

In HDR grading, there are two high brightness levels to consider. The first is around 200 nits. There is actually an additional line on the waveform scale for this. This value is called 'diffuse white'. It's for bright whites, such as directly illuminated white paper. The other is the 1000 nit limit itself. This is associated with very bright areas, such as reflections from metal surfaces and light sources, like the sun. The sky often falls between these limits.

In this image, the white painted shutters on the building on the right side of the street, fall into the diffuse white category. They are directly illuminated by the sun. We can see from the waveform that they are well above the 200 nit line, so we probably want to darken them.

There are lots of ways to do that, of course. In this particular case, The overall exposure looks pretty good to me. We have mid grey tones in the surface of the street, and good shadow areas. So rather than darken the whole image, I'm going to alter individual brightness regions. But first, lets see whether increasing global saturation helps. That's nice. About 1.2 here gives the buildings that orange tint so characteristic of the village. 

Now, let's deal with that very bright area. If I select the specular wheel and click here, I can see which parts of the image it will effect. That's exactly the area that I want to darken. It's the sky and the very bright building on the right. By bringing the specular exposure down, I can introduce saturation into the sky. Something like -1.2 really helps. Let's see if increasing the saturation of the brightest areas also helps. Yes, I think that looks good, particularly the colour of the sky.

Here's what we have so far. Before. And After. Right. Now let's see if we can introduce a bit more character into the street itself. I'm going to select the lower wheels and work the shadows. That's a bit too much. Something like that is nice.

Let's look at the whole grade now. Before. After. That works for me. There are some areas of the waveform that are above the 200 nit line. Mostly this is the sky, and that very bright shutter on the building on the right. For this clip, those values are fine. As with any colour grade, the important thing is the final look of the material, not rigid adherance to specific values. The values are there to help guide the grade. It's the creative intent that takes precedence.

#### 5 Grading Shot 2

The second clip is from the Osmo Pocket 3. It was shot in HLG using automatic exposure. It shows the river that runs through Moustiers Sainte Marie, again in Provence in Southern France. HLG is a format that both cameras and displays can use directly. But, as here, HLG footage often looks too bright, straight out of camera. We can see from the waveform that there are few really dark regions of this footage. 

Now I've already graded this clip, so let's enable the node and see the changes. Most of the waveform now sits between 0 and 200 nits. The very brightest areas are the sky, and the marquee in the square. I've reduced the global exposure,  the Specular exposure and the shadow exposure. I've also increased the global saturation. This has the effect of increasing contrast and bringing the exposure down. The sky and the marquee are still probably a little bright, but overall, the image is much more pleasing.

### 5 Grading Shot 3

The third clip is from the Find X9 Pro. It was shot in Oppo O-Log. This clip was taken on a ferry trip in Christchurch Harbour in Southern England. The footage is pretty good straight out of the phone. 

The clip looks slightly under exposed, so lets increase the global exposure. Something like that is better. And I think we can increase the saturation too. There. I'd like to get a little more saturation into the sky. The sky actually falls into the region controlled by the Light wheel, as you can see. I can increase the saturation a little, to about there, without overly affecting the other light areas. Now, overall the image feels a little cold, so let's warm it up a touch. About there.

So here's where we started. And here is clip after grading.

### 5 Grading Shot 4

For this fourth clip, we're returning to the streets of Goult. But this time, the creative intent is to make something really moody with inky shadows. By the way, this is footage from the Canon R5 Mk II.

The camera has captured a full range of brightness, but to make this moody, it's got to be a lot darker, especially in the shadows in the foreground. Let's start by bringing the overall exposure down. Now lets increase the saturation. 

I think there is more that can be done with the sky. The Specular wheel will affect the sky and the shutters on the building on the left. Let's increase the saturation. There. 

The Highlight wheel primarily affects the brightly lit house on the left. We can increase its saturation too. There. That brings out the warm colour of the stone.

Let's look at the darker areas of the image. I want to bring the shadows down first. There. And now the darks. This is more subtle, but just increases the contrast in the darker areas of the image. Finally let's just warm the image up slightly. There.

Here is where we started. And here is the graded clip. The final waveform is mostly between 0 and 200 nits, with the just the cloud and a couple of areas of directly lit shutter above that value. 

That's a lot moodier.

### 5 Grading Shot 5

For the final clip, we're staying in Goult, but this time at the Jerusalem Windmill at the top of the village. This clip has the sun within the field of view. As well as being incredibly bright, it's also creating some lens flare. The shot is also over exposed, which is entirely my fault, since I always use manual settings on the R5 Mk II. However, only the region around the sun itself, is blown out. And the starburst, caused by the blades of the iris in the lens, has been retained. So there is hope for this shot.

Let's start by bringing the exposure down. That looks better. Let's increase the saturation too. This time, it's the Highlight wheel that covers a lot of the sky. Let's reduce the exposure a bit and increase the saturation. 

Because of the over exposure, the Light wheel actually covers some of the darker regions in the image. Let's increase the exposure of those. And now, let's try to bring a little more contrast into the darker areas by bringing down the Shadows, and finally the Darks. Visually, that last change is quite subtle. From the waveform we can see that we have deep shadows and that it's really only the sun and some clouds that are brighter than 200 nits.

So, here's where we started, and here's the final grade. It was possible to rescue the clip, despite the incorrect exposure.

### Summary

These grades have been relatively simple. Most of the work has been concerned with modifying the brightness of the footage to match the expectations of HDR material graded to 1000 nits. I've concentrated on this aspect of grading, because it's the one that differs most from grading SDR footage. 

Now that we have our footage graded, it's time to render it out for use on YouTube. Let's see how that works.

## 6 Rendering 

The settings for rendering HDR footage are remarkably similar to those for rendering SDR footage. I have set up a preset for rendering HDR output. 

I use MP4 as the container, and H.265 as the Codec. I'm outputting 4K video, hence the 3840 by 2160 Ultra HD resolution setting. And I'm using the same frame rate as the timeline. In this case it's the cinematic roughly 24 frames per second. The limitation to 80 Megbytes per second is the one I use for all YouTube footage.

The Encoding Profile is Main10. This is important, as it means the video is in 10 bit, not 8 bit. Again, this is the same profile that I use for my SDR footage. I set automatic key frames, and allow frame reordering, which can improve compression performance. 

The only difference between this profile and the one I use for SDR footage, is the explicit colour space tags in the Advanaced Settings. These are not needed for HDR grading where the specifications are not open to interpretation, as they can be with Rec.709.

Let's have a look at the results of rendering.

## 7 Uploading 

All that's left now is to upload our video to YouTube.

Uploading an HDR video to YouTube is exactly the same as uploading an SDR video. The only difference is that YouTube will interpret the video metadata and create the SDR and HDR versions automatically. It will then serve the most appropriate version based on the target device. 

From the YouTube Studio Content page for your channel, select Create, and then Upload Videos. Then drag the file contaning the rendered video onto the page. While the video is uploading, you can fill in all of the usual information that YouTube requires. It's exactly the same as for any other video. 

Once the video has completed uploading, you can preview it directly in the content page. There will also be a link which you can use to play it in YouTube. However, initially, only the SDR version will be available. You can check this using the techniques we discussed earlier. For example, here is the video playing in Safari. You can see that the quality is 1440p HD, not HDR. Tyically, you'll need to wait for a couple of hours before the HDR version becomes available.

## 8 Conclusion

So there we have it. We've taken footage from three different cameras, and imported it into DaVinvi Resolve. We've graded it to produce HDR output that can be viewed on suitable displays. Along the way, we've seen the differences in how brightness levels need to be treated in HDR grading. We've also rendered the results, creating finished video that can be viewed locally. We've also uploaded the finished video to YouTube for publishing. 

Apart from the way we need to treat brightness levels, there really is very little difference between grading for SDR and for HDR. The biggest difference is the need for a suitable display when grading. Also, while it's technically possible to grade using the free version of Resolve, additional tools in the Studio version make it a lot easier. And if you need to produce more advanced formats, for example Dolby Vision or HDR 10+, then Studio becomes essential. 

Let me know in the comments if you are planning on trying HDR grading. Maybe you're doing it already. And let me know if you'd like more videos on the subject. I have a few in mind.

If you've enjoyed this video, give it a thumbs up, and consider subscribing so you get to see when new content is published. See you next time.