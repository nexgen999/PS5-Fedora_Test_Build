# Forcer le français et le clavier AZERTY sur PS5 Fedora Sinty

Ce document explique comment passer une image **PS5 Fedora Sinty Desktop** en
français (langue, formats, date/heure) et en clavier AZERTY, sans modifier la
build. Les commandes se lancent sur la PS5, dans un terminal de Sinty, connecté
avec l'utilisateur `ps5`.

## Pourquoi les Paramètres n'enregistrent pas

- **Langue** : Sinty passe par `systemd-localed` (D-Bus `org.freedesktop.locale1`).
  Par défaut, cette action demande une autorisation administrateur (polkit).
  Sans validation, le choix est refusé et rien n'est écrit.
- **Clavier** : Sinty écrit la disposition dans `~/.config/labwc/rc.xml` à partir
  de deux réglages GSettings : `org.gnome.desktop.input-sources` (`sources`) et
  `dev.sinty.desktop` (`xkb-layout`, dont la valeur par défaut est `us`). Le
  compositeur lit aussi `/etc/vconsole.conf` (`XKBLAYOUT`).

La commande ci-dessous force donc directement le système et les clés GSettings.

## Commande à lancer sur la PS5

```bash
sudo localectl set-locale LANG=fr_FR.UTF-8
sudo localectl set-keymap fr
sudo localectl set-x11-keymap fr pc105

mkdir -p ~/.config/environment.d
printf 'LANG=fr_FR.UTF-8\n' > ~/.config/environment.d/10-langue.conf

gsettings set org.gnome.desktop.input-sources sources "[('xkb', 'fr')]"
gsettings set dev.sinty.desktop xkb-layout 'fr'
gsettings set dev.sinty.desktop xkb-variant ''

localectl status
gsettings get org.gnome.desktop.input-sources sources
gsettings get dev.sinty.desktop xkb-layout
```

Puis redémarrer la PS5 :

```bash
sudo reboot
```

## Autoriser les Paramètres à changer la langue (optionnel)

Pour que **Paramètres > Région et langue** fonctionne aussi ensuite sans blocage,
ajouter une règle polkit pour l'utilisateur `ps5` :

```bash
sudo tee /etc/polkit-1/rules.d/50-ps5-locale.rules >/dev/null <<'EOF'
polkit.addRule(function(action, subject) {
    if (subject.user == "ps5" && action.id.indexOf("org.freedesktop.locale1.") == 0) {
        return polkit.Result.YES;
    }
});
EOF
```

## Caractères manquants (carrés noirs avec « ? »)

L'image n'installe qu'une petite partie des polices Fedora : DejaVu Sans,
Liberation, Inter, Noto Color Emoji et Noto Sans Symbols. Il manque le jeu de
polices par défaut de Fedora (Noto Sans, Noto Serif, Noto Sans Mono, Noto Sans
Math, Noto Sans Symbols 2, Cantarell, STIX) et Symbola. Un caractère absent de
toutes les polices installées s'affiche alors en carré noir avec « ? ».

Installer les polices manquantes sur la PS5 :

```bash
sudo dnf install -y --skip-unavailable \
    google-noto-sans-vf-fonts \
    google-noto-serif-vf-fonts \
    google-noto-sans-mono-vf-fonts \
    google-noto-sans-math-fonts \
    google-noto-sans-symbols-2-fonts \
    google-noto-sans-symbols-vf-fonts \
    google-noto-color-emoji-fonts \
    stix-fonts \
    abattis-cantarell-vf-fonts \
    gdouros-symbola-fonts \
    dejavu-serif-fonts \
    dejavu-sans-mono-fonts \
    liberation-fonts \
    rsms-inter-fonts
sudo fc-cache -f
fc-cache -f
```

Puis fermer les applications et se déconnecter/reconnecter (ou redémarrer) :

```bash
sudo reboot
```

Vérifier :

```bash
fc-match sans-serif
fc-match monospace
fc-match emoji
fc-list | wc -l
```

Les polices renvoyées doivent exister (Noto, DejaVu...) et `fc-list` doit lister
plusieurs centaines de polices.

Si des carrés restent sur des textes en arabe, hébreu, hindi, thaï, etc. :

```bash
sudo dnf install -y --skip-unavailable default-fonts-other
sudo fc-cache -f
```

Pour le chinois, le japonais ou le coréen : `sudo dnf install -y
default-fonts-cjk` (téléchargement plus gros). Si les carrés sont dans le
terminal et remplacent des icônes de prompt (Powerline / Nerd Font), il faut une
police Nerd Font ; `fc-list | grep -i nerd` indique si une telle police est
présente.

## À savoir

- **L'interface de Sinty reste en anglais** : ses paquets ne contiennent aucun
  fichier de traduction française (pas de fichiers `.po` dans les sources du
  shell, des réglages ni des applications Sinty).
- La commande met en français le système (formats, dates, nombres), Firefox et
  les applications qui ont une traduction française, ainsi que le clavier
  AZERTY (y compris l'écran de connexion).
- Le dictionnaire de clavier français standard est `fr` (`pc105`).

## Vérifier après le redémarrage

```bash
localectl status
gsettings get org.gnome.desktop.input-sources sources
grep -A2 '<xkb>' ~/.config/labwc/rc.xml
```

Résultat attendu :

- `System Locale: LANG=fr_FR.UTF-8`
- `X11 Layout: fr`
- `[('xkb', 'fr')]`
- `<layout>fr</layout>` dans `rc.xml`

Si le clavier reste en QWERTY, relever la sortie de ces trois commandes.
