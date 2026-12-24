# Third-party licences and acknowledgements

Open Auto Teleprompter is Copyright (C) 2026 Rhys Lewis and is licensed under
[GPL-3.0-or-later](LICENSE). Third-party components retain their own copyright
and licence terms; this document does not relicense them.

**Status (2026-11-23, legacy issue 37 upgrade):** Supplementary notices for the Release 1.0
Android licensing review. The package inventory below reflects the upgraded lockfile. The app exposes this document and ONNX Runtime's
separate comprehensive third-party notice file offline in Settings → About.

## Flutter, Dart and sherpa-onnx

The application uses [Flutter](https://flutter.dev/), Dart, and
[sherpa-onnx](https://github.com/k2-fsa/sherpa-onnx), version 2.0.3 (including Android ABI packages at 2.0.3).
The upgraded audio capture package is `record` 7.2.0; the macOS plugin
registration now uses `record_darwin` 2.0.0.
Flutter generates a separate compiled licence-notices registry
(`assets/flutter_assets/NOTICES.Z`) containing the Flutter/Dart licence
texts and many direct/transitive package licences. It includes sherpa-onnx
and its Android ABI packages under the Apache License, Version 2.0;
verify the generated registry again for each release build.

The upstream sherpa-onnx source code is licensed under
[Apache-2.0](https://github.com/k2-fsa/sherpa-onnx/blob/v2.0.3/LICENSE).
Other third-party libraries used within sherpa-onnx retain their separate
licences and attributions.

## ONNX Runtime (MIT)

[ONNX Runtime](https://github.com/microsoft/onnxruntime) provides the native
inference runtime used by sherpa-onnx. Its upstream licence is MIT.
The upstream project also publishes
[ThirdPartyNotices.txt](https://github.com/microsoft/onnxruntime/blob/main/ThirdPartyNotices.txt).
For conservative offline attribution, the app also bundles the complete
[ONNX Runtime third-party notice collection](third_party/onnxruntime/ThirdPartyNotices.txt)
as a separate Flutter asset, accessible from this acknowledgements screen.
The text is reproduced unmodified from a public copy distributed by
[LokalBot](https://github.com/stevyhacker/LokalBot/blob/master/LICENSES/onnxruntime-ThirdPartyNotices.txt),
which identifies ONNX Runtime 1.28.2 as its native dependency. Our copy and
that published source are byte-identical (Git blob
`fbd9f9a95f6013d8ecaef81e02b0033e5882a675`).
The full inventory covers multiple platforms and optional inference
providers; listing an item is not a claim that the Android CPU runtime uses it.
The copy could not be independently checked against Microsoft's exact v1.28.2
tag in this audit, so this is a conservative full-notice inclusion rather than
a verified per-component Android-only reduction. For sherpa-onnx 2.0.3 we rely on the published upstream licensing and
attribution information in the same way as for other dependencies. We do
not require independent native-binary version reconstruction without a
concrete reason to doubt the distributor's declarations.

MIT License

Copyright (c) Microsoft Corporation

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.

## Silero VAD (MIT)

[Silero VAD](https://github.com/snakers4/silero-vad) provides the voice activity
detection model downloaded by Open Auto Teleprompter. The upstream project's
licence and its model-weight licensing clarification identify MIT.

MIT License

Copyright (c) 2020-present Silero Team

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.

## Speech recognition models and vocabularies (Apache-2.0)

English streaming recogniser:

- Distribution: [sherpa-onnx-streaming-zipformer-en-20M-2023-02-17](https://huggingface.co/csukuangfj/sherpa-onnx-streaming-zipformer-en-20M-2023-02-17)
- Cited training source: [desh2608/icefall-asr-librispeech-pruned-transducer-stateless7-streaming-small](https://huggingface.co/desh2608/icefall-asr-librispeech-pruned-transducer-stateless7-streaming-small)
- Licensing: Apache License 2.0 as declared by the model/source model cards

French streaming recogniser:

- Distribution: [sherpa-onnx-streaming-zipformer-fr-2023-04-14](https://huggingface.co/shaojieli/sherpa-onnx-streaming-zipformer-fr-2023-04-14)
- Cited training source: [shaojieli/icefall-asr-commonvoice-fr-pruned-transducer-stateless7-streaming-2023-04-02](https://huggingface.co/shaojieli/icefall-asr-commonvoice-fr-pruned-transducer-stateless7-streaming-2023-04-02)
- Licensing: Apache License 2.0 as declared by the model/source model cards

The application contains English and French `bpe.vocab` assets and downloads
model weights and tokenizer resources when a model is installed. The French
vocabulary is generated by `scripts/prepare_french_speech_vocabulary.py`
from the cited French training model's Apache-2.0 `bpe.model`, using
SentencePiece piece names and scores and validating against the French ONNX
`tokens.txt`. The English distribution identifies the Apache-2.0 original icefall training
source in its published export script. During the project's contextual-hotwords
development, the English `bpe.vocab` was generated from that training model's
SentencePiece `bpe.model` using sherpa-onnx's `export_bpe_vocab.py`. Its
original development preparation is documented in the legacy issue 14 audit;
a reproducible pinned English preparation script is optional future work.

Apache License 2.0 full text is included in Flutter's generated licence
registry, including for sherpa-onnx. The project must provide a readable way
for app users to view the relevant text and notices before distribution.

## hclust-cpp (BSD-style licence)

The [hclust-cpp](https://github.com/csukuangfj/hclust-cpp) dependency appears
in sherpa-onnx's upstream native build configuration. Its independent
copyright and licence notice is preserved below. Final inclusion in the
shipped Android native build is still to be established as relevant.

Copyright:
  * fastcluster_dm.cpp & fastcluster_R_dm.cpp:
     © 2011 Daniel Müllner <http://danifold.net>
  * fastcluster.(h|cpp) & demo.cpp & plotresult.r:
     © 2018 Christoph Dalitz <http://www.hsnr.de/ipattern/>
All rights reserved.

Redistribution and use in source and binary forms, with or without modification, are permitted provided that the following conditions are met:

  * Redistributions of source code must retain the above copyright notice, this list of conditions and the following disclaimer.
  * Redistributions in binary form must reproduce the above copyright notice, this list of conditions and the following disclaimer in the documentation and/or other materials provided with the distribution.

THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS "AS IS" AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE ARE DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT HOLDER OR CONTRIBUTORS BE LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY, OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE OF THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.


## utf8proc and Unicode data (MIT / Unicode data permission)

[sherpa-onnx's native build configuration](https://github.com/k2-fsa/sherpa-onnx/blob/master/cmake/utf8proc.cmake)
uses [utf8proc](https://github.com/JuliaStrings/utf8proc) for UTF-8 and
Unicode processing. Its separate original, contributor, and Unicode-data
copyright and permission notices are reproduced below from the upstream
[v2.12.0 licence](https://github.com/JuliaStrings/utf8proc/blob/v2.12.0/LICENSE.md).
These notices are included conservatively so the licence terms remain
available offline if the component is linked into the Android native runtime.

## utf8proc license ##

**utf8proc** is a software package originally developed
by Jan Behrens and the rest of the Public Software Group, who
deserve nearly all of the credit for this library, that is now maintained by the Julia-language developers.  Like the original utf8proc,
whose copyright and license statements are reproduced below, all new
work on the utf8proc library is licensed under the [MIT "expat"
license](http://opensource.org/licenses/MIT):

*Copyright &copy; 2014-2021 by Steven G. Johnson, Jiahao Chen, Tony Kelman, Jonas Fonseca, and other contributors listed in the git history.*

Permission is hereby granted, free of charge, to any person obtaining a
copy of this software and associated documentation files (the "Software"),
to deal in the Software without restriction, including without limitation
the rights to use, copy, modify, merge, publish, distribute, sublicense,
and/or sell copies of the Software, and to permit persons to whom the
Software is furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in
all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING
FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER
DEALINGS IN THE SOFTWARE.

## Original utf8proc license ##

*Copyright (c) 2009, 2013 Public Software Group e. V., Berlin, Germany*

Permission is hereby granted, free of charge, to any person obtaining a
copy of this software and associated documentation files (the "Software"),
to deal in the Software without restriction, including without limitation
the rights to use, copy, modify, merge, publish, distribute, sublicense,
and/or sell copies of the Software, and to permit persons to whom the
Software is furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in
all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING
FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER
DEALINGS IN THE SOFTWARE.

## Unicode data license ##

This software contains data (`utf8proc_data.c`) derived from processing
the Unicode data files. The following license applies to that data:

**COPYRIGHT AND PERMISSION NOTICE**

*Copyright (c) 1991-2007 Unicode, Inc. All rights reserved. Distributed
under the Terms of Use in http://www.unicode.org/copyright.html.*

Permission is hereby granted, free of charge, to any person obtaining a
copy of the Unicode data files and any associated documentation (the "Data
Files") or Unicode software and any associated documentation (the
"Software") to deal in the Data Files or Software without restriction,
including without limitation the rights to use, copy, modify, merge,
publish, distribute, and/or sell copies of the Data Files or Software, and
to permit persons to whom the Data Files or Software are furnished to do
so, provided that (a) the above copyright notice(s) and this permission
notice appear with all copies of the Data Files or Software, (b) both the
above copyright notice(s) and this permission notice appear in associated
documentation, and (c) there is clear notice in each modified Data File or
in the Software as well as in the documentation associated with the Data
File(s) or Software that the data or software has been modified.

THE DATA FILES AND SOFTWARE ARE PROVIDED "AS IS", WITHOUT WARRANTY OF ANY
KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF
MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT OF
THIRD PARTY RIGHTS. IN NO EVENT SHALL THE COPYRIGHT HOLDER OR HOLDERS
INCLUDED IN THIS NOTICE BE LIABLE FOR ANY CLAIM, OR ANY SPECIAL INDIRECT OR
CONSEQUENTIAL DAMAGES, OR ANY DAMAGES WHATSOEVER RESULTING FROM LOSS OF
USE, DATA OR PROFITS, WHETHER IN AN ACTION OF CONTRACT, NEGLIGENCE OR OTHER
TORTIOUS ACTION, ARISING OUT OF OR IN CONNECTION WITH THE USE OR
PERFORMANCE OF THE DATA FILES OR SOFTWARE.

Except as contained in this notice, the name of a copyright holder shall
not be used in advertising or otherwise to promote the sale, use or other
dealings in these Data Files or Software without prior written
authorization of the copyright holder.

Unicode and the Unicode logo are trademarks of Unicode, Inc., and may be
registered in some jurisdictions. All other trademarks and registered
trademarks mentioned herein are the property of their respective owners.



## nlohmann/json (MIT)

The [sherpa-onnx 2.0.2 native build](https://github.com/k2-fsa/sherpa-onnx/blob/v2.0.2/cmake/json.cmake)
references [nlohmann/json 3.12.0](https://github.com/nlohmann/json/tree/v3.12.0).
Its notice is preserved below.

MIT License 

Copyright (c) 2013-2025 Niels Lohmann

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.


## KISS FFT (BSD-3-Clause)

sherpa-onnx references [KISS FFT](https://github.com/mborgerding/kissfft)
in its native build. The upstream project declares BSD-3-Clause.

Copyright (c) 2003-2010 Mark Borgerding. All rights reserved.

Redistribution and use in source and binary forms, with or without modification,
are permitted provided that the following conditions are met:

1. Redistributions of source code must retain the above copyright notice,
this list of conditions and the following disclaimer.

2. Redistributions in binary form must reproduce the above copyright notice,
this list of conditions and the following disclaimer in the documentation
and/or other materials provided with the distribution.

3. Neither the name of the copyright holder nor the names of its contributors
may be used to endorse or promote products derived from this software without
specific prior written permission.

THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS "AS IS"
AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE
IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE
ARE DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT HOLDER OR CONTRIBUTORS BE
LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR CONSEQUENTIAL
DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR
SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER
CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY,
OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE
USE OF THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.


## Other native Apache-2.0 components

The earlier sherpa-onnx 2.0.2 native-build audit also identified
[kaldi-native-fbank](https://github.com/csukuangfj/kaldi-native-fbank),
[kaldi-native-io](https://github.com/csukuangfj/kaldi_native_io), and
[simple-sentencepiece](https://github.com/pkufool/simple-sentencepiece),
whose upstream licences identify Apache-2.0. Apache-2.0 is available in
Flutter's licences viewer; source projects retain their own credits. We rely on the upstream distribution's declared licensing and notices for
2.0.3; any documented new or changed notice obligations will be reviewed.

## Project launcher and notification artwork

The Android launcher, adaptive and themed icons and foreground-service
notification artwork are project-specific resources introduced under Issue #21.
The compact overlay restore control reuses the launcher artwork (legacy issue 47).
The approved editable SVG masters and generated resources derive from a
ChatGPT-generated visual reference dated 29 November 2026. The source artwork,
generation procedure and provenance are recorded in
[documentation/ICONOGRAPHY.md](documentation/ICONOGRAPHY.md).
These launcher resources replace the earlier Flutter starter launcher icons.
Flutter SDK licence terms and attributions remain available through the
built-in licence registry.

## Audit scope

No incompatibility has been identified among the reviewed specialist
components. Standard Flutter, Kotlin and Android framework notices remain
available through their established mechanisms. For the historical audit and outstanding upstream-version identity limitation,
see [documentation/LICENSING_AUDIT.md](documentation/LICENSING_AUDIT.md).
For every public source or binary release, follow
[the release licensing checklist](documentation/RELEASE_LICENSING_CHECKLIST.md).
