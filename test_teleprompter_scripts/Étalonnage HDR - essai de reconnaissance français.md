<!-- teleprompter-language: fr-FR -->

# L'étalonnage HDR : essai de reconnaissance en français

## 1 - Introduction

Aujourd'hui, nous allons parler de l'étalonnage des vidéos HDR avec DaVinci Resolve. De plus en plus de téléphones, de téléviseurs et de caméras permettent de filmer ou d'afficher des images à grande plage dynamique. Pourtant, beaucoup de créateurs continuent à produire uniquement des vidéos SDR.

L'objectif de cette démonstration est simple : comprendre ce qui distingue le HDR du SDR, choisir les bons réglages dans Resolve, puis préparer une vidéo destinée à YouTube. Nous allons aussi examiner plusieurs prises de vues réalisées avec des caméras différentes.

Il ne faut pas confondre la résolution d'une image avec sa plage dynamique. Une vidéo en quatre K n'est pas nécessairement une vidéo HDR. À l'inverse, l'amélioration apportée par le HDR peut être visible même lorsqu'on regarde des images qui ne sont pas en quatre K.

:::stage
Afficher une comparaison entre une image SDR et une image HDR.
:::

Avant de continuer, faisons une courte pause. Regardez les ombres, les nuages et les zones directement éclairées par le soleil. Le but n'est pas de rendre toute l'image plus lumineuse. Il s'agit plutôt de préserver des détails dans les hautes lumières, tout en conservant des noirs convaincants.

## 2 - Les caméras et les formats Log

Pour cet exemple, nous utiliserons trois appareils : un téléphone Oppo Find X9 Pro, une petite caméra DJI Osmo Pocket 3 et un Canon R5 Mark II. Ils ne produisent pas tous le même type de fichier, mais leurs images peuvent être réunies dans un seul projet.

Le téléphone Oppo enregistre en O-Log. La caméra DJI peut enregistrer en HLG, c'est-à-dire en Hybrid Log Gamma. Elle propose également le D-Log M, mais ce n'est pas le format choisi pour cet exemple. Quant au Canon R5 Mark II, il utilise ici le C-Log 2, associé à l'espace couleur Canon Cinema Gamut.

Ces noms ne sont pas interchangeables. O-Log, D-Log M et C-Log 2 désignent des courbes ou des formats spécifiques aux fabricants. HLG, en revanche, correspond à une norme utilisée aussi bien pour la captation que pour la diffusion.

:::stage
Montrer successivement les trois caméras, puis attendre avant de reprendre.
:::

Imaginons maintenant que nous soyons sur le terrain, en Provence. Nous filmons une rue ensoleillée, une rivière et un moulin sur une colline. Le contraste varie d'une scène à l'autre. C'est précisément pour ce genre de situation que nous voulons conserver une grande latitude lors de l'étalonnage.

## 3 - Espaces couleur, Rec.2020 et Rec.709

Ouvrons DaVinci Resolve et regardons la gestion des couleurs. Le projet utilise DaVinci YRGB et un espace de travail appelé DaVinci Wide Gamut, avec la courbe DaVinci Intermediate.

Nous allons convertir les images de chaque caméra vers cet espace de travail commun. Une fois cette conversion effectuée, nous pourrons utiliser les mêmes outils d'étalonnage pour les trois sources.

Pour la sortie HDR, nous choisissons Rec.2020 et ST 2084, avec un niveau de référence de mille nits. Pour une sortie SDR, nous utiliserions plutôt Rec.709. Il est important de distinguer Rec.2020, qui décrit un espace couleur, de ST 2084, qui définit une fonction de transfert.

On appelle souvent ST 2084 « PQ », pour Perceptual Quantizer. Dans les réglages, vous pouvez donc rencontrer les termes ST 2084, PQ et Rec.2020 sur la même page. Ce sont des notions liées, mais elles ne décrivent pas exactement la même chose.

À côté de PQ, nous trouvons HLG. La BBC et la NHK ont participé à la mise au point de ce format pour faciliter la diffusion télévisuelle. Dans notre projet, HLG est également le format d'origine des images prises avec l'Osmo Pocket 3.

:::stage
Afficher la page Color Management, sans prononcer les instructions.
:::

Je vais répéter les principaux sigles pour vérifier que la reconnaissance suit correctement : HDR, SDR, HLG, PQ, YRGB, Rec.709, Rec.2020 et ST 2084.

## 4 - Les LUT et les transformations

Passons maintenant à une question très pratique. Comment convertir les images avant l'étalonnage ?

Pour les vidéos de l'Oppo, nous pouvons appliquer une LUT de conversion. Le terme LUT signifie Look-Up Table. Dans ce cas, la LUT permet de transformer les images O-Log vers DaVinci Wide Gamut et DaVinci Intermediate.

Pour les séquences HLG, nous pouvons utiliser un nœud Colour Space Transform, souvent abrégé CST. Nous indiquons Rec.2020 comme espace couleur d'entrée, puis Rec.2100 HLG comme gamma d'entrée. La sortie correspond à notre espace de travail commun.

Enfin, pour le Canon R5 Mark II, le CST utilise Canon Cinema Gamut et Canon Log 2 à l'entrée. La sortie reste DaVinci Wide Gamut et DaVinci Intermediate.

Une LUT et un CST peuvent donc servir à résoudre des problèmes semblables, mais ils ne fonctionnent pas de la même manière. Pour cette démonstration, l'important est surtout de comprendre pourquoi chaque caméra nécessite une conversion adaptée.

:::stage
Changer de clip et laisser quelques secondes de silence.
:::

Reprenons à partir de cette phrase. Même après une longue pause ou un changement de position dans le texte, le téléprompteur doit retrouver notre place sans défiler brusquement.

## 5 - Luminosité, nits et scopes HDR

Pour étalonner correctement une vidéo HDR, il faut surveiller la luminosité. Dans un projet SDR classique, le blanc de référence se situe souvent autour de cent nits. Ici, nous travaillons avec une cible de mille nits.

Dans Resolve Studio, le moniteur de forme d'onde, ou waveform, peut afficher une échelle HDR avec les indications ST 2084 et HLG. Cette échelle peut monter jusqu'à dix mille nits, même si notre projet est destiné à une sortie de mille nits.

Deux valeurs méritent notre attention. Environ deux cents nits peuvent représenter un blanc diffus, par exemple une façade blanche éclairée par le soleil. Les valeurs proches de mille nits sont plutôt réservées aux reflets très brillants ou aux sources lumineuses.

Prenons l'image d'une rue du village de Goult. Les volets blancs et le ciel attirent immédiatement le regard. Je vais réduire légèrement l'exposition des zones les plus brillantes, puis augmenter la saturation du ciel. Ensuite, je vais ajuster les ombres pour donner davantage de profondeur à l'image.

L'étalonnage reste une décision créative. Les valeurs affichées sur le waveform sont utiles, mais elles ne remplacent pas notre jugement.

## 6 - Une série de termes techniques

Voici un passage conçu spécialement pour mettre à l'épreuve la reconnaissance vocale. Il contient plusieurs sigles rapprochés, mais aussi des mots français ordinaires.

La vidéo a été filmée en HLG, convertie avec un CST, étalonnée dans DaVinci Wide Gamut, puis exportée en HDR. Nous avons vérifié la fonction PQ, l'espace Rec.2020 et le maximum de mille nits. Pour la version SDR, nous avons choisi Rec.709.

Recommençons avec les formats des caméras. Le fichier O-Log de l'Oppo ne se traite pas exactement comme le fichier C-Log 2 du Canon ou le fichier D-Log M de la DJI. Selon les besoins, une LUT ou un Colour Space Transform permet de préparer ces images.

Nous pouvons également rencontrer les termes EOTF, OETF et HDR10. L'EOTF décrit la relation entre le signal et la lumière émise par l'écran. L'OETF intervient dans le sens inverse, lors de la formation du signal. Il est possible de travailler en HDR10 sans utiliser le Dolby Vision.

Enfin, rappelons quelques noms qui peuvent perturber un moteur de reconnaissance : Oppo Find X9 Pro, DJI Osmo Pocket 3, Canon R5 Mark II, DaVinci Resolve, Rec.2100 HLG, ST 2084, H.265 et Main10.

:::stage
Faire une pause prolongée, puis reprendre après la ligne vide suivante.
:::

La partie technique est terminée. Nous allons maintenant revenir à un langage plus simple, avec des phrases longues et naturelles.

## 7 - Exportation et publication

Une fois l'étalonnage terminé, nous pouvons exporter notre vidéo. Nous utilisons un conteneur MP4, le codec H.265 et une résolution Ultra HD de trois mille huit cent quarante par deux mille cent soixante pixels.

Le profil d'encodage est Main10, afin de conserver une précision de dix bits. La fréquence d'images reste identique à celle de la timeline. Dans cet exemple, elle est proche de vingt-quatre images par seconde.

Les métadonnées de couleur sont particulièrement importantes. Elles permettent d'indiquer que notre fichier contient une vidéo HDR utilisant Rec.2020 et ST 2084. Sans les bons renseignements, une plateforme pourrait interpréter les couleurs ou la luminosité de manière incorrecte.

Lors du téléversement sur YouTube, la procédure est presque identique à celle d'une vidéo SDR. La plateforme prépare différentes versions du fichier. Au début, la version SDR peut être disponible avant la version HDR. Il faut parfois attendre que le traitement de la meilleure qualité soit terminé.

## 8 - Conclusion

Nous avons réuni des séquences provenant de trois caméras, appliqué leurs transformations de couleur, réalisé quelques corrections de luminosité et préparé une sortie HDR pour YouTube.

Ce travail n'exige pas nécessairement un équipement de cinéma très coûteux. Un écran adapté, une bonne compréhension des réglages et une méthode cohérente permettent déjà d'obtenir des résultats intéressants.

Pour finir, je vais ralentir légèrement mon débit, puis accélérer sur la dernière phrase. Le téléprompteur devrait continuer à accompagner la lecture, même si le rythme n'est pas parfaitement régulier.

Merci d'avoir suivi cette démonstration consacrée à l'étalonnage HDR, aux images SDR, aux formats Log et aux espaces couleur. À bientôt pour une nouvelle vidéo.
