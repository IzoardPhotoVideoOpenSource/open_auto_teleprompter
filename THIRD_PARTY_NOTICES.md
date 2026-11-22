# Third-party licences and acknowledgements

Auto Teleprompter is Copyright (C) 2026 Rhys Lewis and is licensed under
[GPL-3.0-or-later](LICENSE). Third-party components retain their own copyright
and licence terms; this document does not relicense them.

**Status (2026-11-22):** Initial supplementary notices for Issue #14. The
remaining runtime dependency review and in-app presentation are in progress;
this is **not** the final Release 1.0 notice inventory.

## Flutter, Dart and sherpa-onnx

The application uses [Flutter](https://flutter.dev/), Dart, and
[sherpa-onnx](https://github.com/k2-fsa/sherpa-onnx), version 2.0.2.
Flutter generates a separate compiled licence-notices registry
(`assets/flutter_assets/NOTICES.Z`) containing the Flutter/Dart licence
texts and many direct/transitive package licences. It includes sherpa-onnx
and its Android ABI packages under the Apache License, Version 2.0.

The upstream sherpa-onnx source code is licensed under
[Apache-2.0](https://github.com/k2-fsa/sherpa-onnx/blob/v2.0.2/LICENSE).
Other third-party libraries used within sherpa-onnx retain their separate
licences and attributions.

## ONNX Runtime (MIT)

[ONNX Runtime](https://github.com/microsoft/onnxruntime) provides the native
inference runtime used by sherpa-onnx. Its upstream licence is MIT.
The upstream project also publishes a separate
[ThirdPartyNotices.txt](https://github.com/microsoft/onnxruntime/blob/main/ThirdPartyNotices.txt).
Applicable native subcomponent notices still need review for this release.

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
detection model downloaded by Auto Teleprompter. The upstream project's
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
model weights and tokenizer resources when a model is installed. Source-model
and generated-vocabulary licence applicability should be reconfirmed during
the final licensing review.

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

## Remaining review

The independent licence notices for other relevant native components
(including utf8proc/Unicode data where applicable), Android Gradle/Maven
dependencies and any additional resources must be reconciled before
Release 1.0. See [documentation/LICENSING_AUDIT.md](documentation/LICENSING_AUDIT.md)
for the working audit and outstanding items.
