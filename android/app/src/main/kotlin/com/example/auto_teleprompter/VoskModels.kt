package com.example.auto_teleprompter

/**
 * One entry per Vosk model we can offer. Several of the app's BCP-47
 * language codes share a single model where Vosk doesn't distinguish
 * dialects (e.g. es-ES and es-MX both use the one Spanish model).
 *
 * Model IDs, sizes, and URLs are from the official catalog:
 * https://alphacephei.com/vosk/models -- "small" models were chosen
 * everywhere one exists; a handful of languages (Greek, Swedish, Arabic)
 * have no small variant, so the smallest available generic model is used
 * instead and is noticeably larger.
 */
data class VoskLanguageModel(
    val displayName: String,
    val modelId: String,
    val url: String,
    val approxSizeMb: Int,
    val langCodes: List<String>
)

object VoskModels {

    val ALL: List<VoskLanguageModel> = listOf(
        VoskLanguageModel(
            "English", "vosk-model-small-en-us-0.15",
            "https://alphacephei.com/vosk/models/vosk-model-small-en-us-0.15.zip",
            40, listOf("en-US", "en-GB")
        ),
        VoskLanguageModel(
            "Spanish", "vosk-model-small-es-0.42",
            "https://alphacephei.com/vosk/models/vosk-model-small-es-0.42.zip",
            39, listOf("es-ES", "es-MX")
        ),
        VoskLanguageModel(
            "French", "vosk-model-small-fr-0.22",
            "https://alphacephei.com/vosk/models/vosk-model-small-fr-0.22.zip",
            41, listOf("fr-FR")
        ),
        VoskLanguageModel(
            "German", "vosk-model-small-de-0.15",
            "https://alphacephei.com/vosk/models/vosk-model-small-de-0.15.zip",
            45, listOf("de-DE")
        ),
        VoskLanguageModel(
            "Italian", "vosk-model-small-it-0.22",
            "https://alphacephei.com/vosk/models/vosk-model-small-it-0.22.zip",
            48, listOf("it-IT")
        ),
        VoskLanguageModel(
            "Portuguese", "vosk-model-small-pt-0.3",
            "https://alphacephei.com/vosk/models/vosk-model-small-pt-0.3.zip",
            31, listOf("pt-BR", "pt-PT")
        ),
        VoskLanguageModel(
            "Russian", "vosk-model-small-ru-0.22",
            "https://alphacephei.com/vosk/models/vosk-model-small-ru-0.22.zip",
            45, listOf("ru-RU")
        ),
        VoskLanguageModel(
            "Chinese", "vosk-model-small-cn-0.22",
            "https://alphacephei.com/vosk/models/vosk-model-small-cn-0.22.zip",
            42, listOf("zh-CN")
        ),
        VoskLanguageModel(
            "Japanese", "vosk-model-small-ja-0.22",
            "https://alphacephei.com/vosk/models/vosk-model-small-ja-0.22.zip",
            48, listOf("ja-JP")
        ),
        VoskLanguageModel(
            "Korean", "vosk-model-small-ko-0.22",
            "https://alphacephei.com/vosk/models/vosk-model-small-ko-0.22.zip",
            82, listOf("ko-KR")
        ),
        VoskLanguageModel(
            // No small Arabic model exists upstream; this is the smallest
            // generic (non-dialect-specific) one available.
            "Arabic", "vosk-model-ar-mgb2-0.4",
            "https://alphacephei.com/vosk/models/vosk-model-ar-mgb2-0.4.zip",
            318, listOf("ar-SA")
        ),
        VoskLanguageModel(
            "Hindi", "vosk-model-small-hi-0.22",
            "https://alphacephei.com/vosk/models/vosk-model-small-hi-0.22.zip",
            42, listOf("hi-IN")
        ),
        VoskLanguageModel(
            "Turkish", "vosk-model-small-tr-0.3",
            "https://alphacephei.com/vosk/models/vosk-model-small-tr-0.3.zip",
            35, listOf("tr-TR")
        ),
        VoskLanguageModel(
            "Dutch", "vosk-model-small-nl-0.22",
            "https://alphacephei.com/vosk/models/vosk-model-small-nl-0.22.zip",
            39, listOf("nl-NL")
        ),
        VoskLanguageModel(
            // No small Greek model exists upstream -- this is the only one.
            "Greek", "vosk-model-el-gr-0.7",
            "https://alphacephei.com/vosk/models/vosk-model-el-gr-0.7.zip",
            1100, listOf("el-GR")
        ),
        VoskLanguageModel(
            "Polish", "vosk-model-small-pl-0.22",
            "https://alphacephei.com/vosk/models/vosk-model-small-pl-0.22.zip",
            50, listOf("pl-PL")
        ),
        VoskLanguageModel(
            // No small Swedish model exists upstream; this Rhasspy-derived
            // one is the smallest available.
            "Swedish", "vosk-model-small-sv-rhasspy-0.15",
            "https://alphacephei.com/vosk/models/vosk-model-small-sv-rhasspy-0.15.zip",
            289, listOf("sv-SE")
        )
    )

    private val byLangCode: Map<String, VoskLanguageModel> =
        ALL.flatMap { model -> model.langCodes.map { code -> code to model } }.toMap()

    fun forLanguage(langCode: String): VoskLanguageModel? = byLangCode[langCode]
}
