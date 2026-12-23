# Settings

Open ![Settings](images/icons/settings.svg){ .app-icon width="24" } **Settings** from the menu ![Menu](images/icons/menu.svg){ .app-icon width="24" } in normal presentation, including before you load a script. When working with the [transparent overlay](glossary.md#transparent-overlay), return to normal presentation to change application settings.

## Application language

Choose the language used for menus, buttons and messages.

| Option | Interface language |
| --- | --- |
| System default | The phone's system language when supported by the app. |
| English | English. |
| Français | French. |

<div class="guide-screenshots" markdown="1">

<figure markdown="1">

[![Settings with application language choices displayed](images/settings.png)](images/settings.png)

<figcaption>Choose the language for menus and messages independently of the script language.</figcaption>
</figure>

</div>

## Default teleprompter script language

Choose the language you normally read. The initial default is English (UK), `en-GB`. You can also select French (France), `fr-FR`.

Markdown scripts can include language declarations. If a script specifies a particular language, that takes precedence over the default language.

## Application language and script language are independent

Choose the interface language that is most comfortable for you, and the script language that matches your speech. For example, you can use French menus while reading an English script, or English menus while reading a French script.

<div class="guide-screenshots" markdown="1">

<figure markdown="1">

[![French example script displayed with English interface text](images/teleprompter-french.png)](images/teleprompter-french.png)

<figcaption>French script content with the interface set to English.</figcaption>
</figure>

</div>

## Teleprompter display preferences

The menu's ![Display settings](images/icons/tune.svg){ .app-icon width="24" } **Display settings** lets you adjust font size, text width, mirror mode, the current-word underline and, where supported, overlay background opacity.

These preferences are saved automatically and used for subsequent scripts. See [Controls](controls.md#display-settings) for guidance on choosing a comfortable reading layout.

## Speech-model downloads

Open Auto Teleprompter selects the [speech-recognition model](glossary.md#speech-recognition-model) that corresponds to your script language, together with a voice-activity model that helps it respond to pauses.

When a model is needed, Open Auto Teleprompter will display a ![Download Speech Models](images/icons/download.svg){ .app-icon width="24" } **Download Speech Models** button. Tap the button to download the model. Once the required downloads have finished, you can read scripts in that language offline.

## Permissions (Android)

Open **Settings**, then ![Permissions](images/icons/security.svg){ .app-icon width="24" } **Permissions** to see the access required by the app and the current grant status.

Tap **Allow** to grant missing permissions, or **Open device settings** to review them in Android. Return to Open Auto Teleprompter when finished.

Android may restart the app after a permission is revoked. If the permission setup screen appears again, grant the required access and tap **Continue**. See [initial permission setup](getting-started/android.md#before-your-first-session-permissions-android) for more details.

## About and licences

Open **Settings**, then ![About](images/icons/info-outline.svg){ .app-icon width="24" } **About Open Auto Teleprompter** for copyright and GPL-3.0-or-later licensing information.

- ![Open-source licences](images/icons/article-outlined.svg){ .app-icon width="24" } **Open-source licences** lists the licences of software packages used by the app.
- ![About](images/icons/info-outline.svg){ .app-icon width="24" } **Third-party acknowledgements** provides supplementary notices for native libraries and speech models, including the ONNX Runtime notices.

<div class="guide-screenshots" markdown="1">

<figure markdown="1">

[![About Open Auto Teleprompter screen](images/about.png)](images/about.png)

<figcaption>About provides access to the app's licence and third-party acknowledgements.</figcaption>
</figure>

</div>

The information is available offline. The interface is available in English and French; legal notices retain their original wording.
