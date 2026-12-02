# taskbar-plugin-deepseek-amount

Taskbar plugin for KDE Plasma to show the available amount of our deepseek account.

Requires Plasma 6.

## How to install or update

Always rebuild the package from the sources first, otherwise the old code is
installed again:
```
bash create_plasmoid.sh
```
```
kpackagetool6 --type Plasma/Applet --install deepseek-monitor-theme.plasmoid
```
```
kpackagetool6 --type Plasma/Applet --upgrade deepseek-monitor-theme.plasmoid
```
```
systemctl --user restart plasma-plasmashell.service
```


