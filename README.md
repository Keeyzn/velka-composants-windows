# Composants Windows de Velka

Ce dépôt conserve la libmpv que l'application Velka télécharge sous Windows (x86_64), avec ses sources. Le dépôt
d'origine n'en garde les versions qu'environ un mois ; celle-ci reste disponible ici. Il ne contient que des scripts ; le
code de Velka n'est pas ici.

| Archive | Contenu | Licence |
|---|---|---|
| `mpv-dev-lgpl-x86_64-20261124-git-35efcf53d5.7z` | `libmpv-2.dll` compilée par [zhongfly/mpv-winbuild](https://github.com/zhongfly/mpv-winbuild) (version LGPL) : [mpv](https://github.com/mpv-player/mpv) avec `-Dgpl=false`, [FFmpeg](https://ffmpeg.org) sans `--enable-gpl` ni `--enable-nonfree`, et leurs bibliothèques, liées dans une seule DLL | GNU LGPL version 3 ou plus récente (FFmpeg avec `--enable-version3` ; autres bibliothèques : licences libres permissives, MPL ou LGPL) |

Velka n'installe une archive que si son empreinte SHA-256 est celle inscrite dans son code.

## Ce qui est modifié
Rien : c'est le fichier publié par zhongfly/mpv-winbuild le 24/11/2026 (Release `2026-11-24-35efcf53d5`, supprimée
depuis), au même nom et à l'octet près. SHA-256 :
`9fbf5d6df03b914fa211f884685cf072b989840c0084f9dddcd33164de8e03f0`, la même que celle du fichier produit par la
compilation d'origine (run GitHub Actions 45389381112, effacé lui aussi avec le temps ; son journal est gardé dans
`journal-compilation-origine.txt`).

## Sources
La Release contient `sources-libmpv-lgpl-20261124-windows.tar.gz`, produit par `sources.sh` : le code de chaque projet
compilé (`sources.txt`), les recettes et correctifs d'origine.
- mpv, FFmpeg et les recettes : commits exacts, écrits dans le journal de la compilation d'origine.
- Autres projets : ce journal donne le commit de ceux qui avaient changé depuis la veille. Pour les autres, qu'il ne nomme
  pas, `sources.txt` donne le dernier commit de la branche avant la compilation ; pour curl et Opus, le dernier commit
  présent dans la compilation précédente (Opus : confirmé par le journal).
- libssh et libpsl ne sont pas copiées dans l'archive : leur code est dans leur dépôt officiel, au commit donné par
  `sources.txt`. Les données et clés d'essai, les exemples et la documentation des contributeurs sont retirés.
- Les paquets Rust de subrandr sont ceux de son `Cargo.lock` ; ils ne sont pas copiés dans l'archive.

## Changer de version
Velka accepte toute autre `libmpv-2.dll` (Réglages > Avancé et Système > Chemins personnalisés). Pour refaire celle-ci :
voir `LISEZ-MOI.txt` dans l'archive des sources.

## Licence
Scripts de ce dépôt : [GNU GPL version 3 ou ultérieure](LICENSE), comme Velka. Les composants publiés gardent leur
propre licence : [LGPL 3](licences/COPYING.LGPLv3), [LGPL 2.1](licences/COPYING.LGPLv2.1).
