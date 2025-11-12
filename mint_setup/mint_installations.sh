#!/bin/bash


# extra repos (for apps not already in apt)



apt_packs=(
    # Package installers
    nala
    nemo-image-converter  # requires restart to show up when right-clicking images

    # Tools
    curl
    ffmpeg
    xclip               # programatically copy/paste with X11 clipboard
    htop

    # documents and file handling
    xournal             # lets you add signature to PDF documents
    liblnk-utils        # provides 'lnkinfo', which allows you to read the contents of Windows links
    
    # programming
    git git-lfs
    rustc cargo
    python3-full
    default-jdk
    python3-pytest      # pytest

    # downloading/scraping tools
    yt-dlp

    # Security
    keepassxc
    
    # Virtualization
    virt-manager qemu-kvm libvirt-daemon-system libvirt-clients bridge-utils guestfs-tools  # stuff for VMs / VM-Manager
)


apt_get_packs=(

    # format compatibility
    fluid-soundfont-gm fluidsynth  # midi soundfont and player

    # Virtualization
    binutils-dev cmake fonts-dejavu-core libfontconfig-dev gcc g++ pkg-config libegl-dev libgl-dev libgles-dev libspice-protocol-dev nettle-dev libx11-dev libxcursor-dev libxi-dev libxinerama-dev libxpresent-dev libxss-dev libxkbcommon-dev libwayland-dev wayland-protocols libpipewire-0.3-dev libpulse-dev libsamplerate0-dev  # needed for LookingGlass
    libpulse-dev  # general audio, but used specifically by Scream (VM audio networking)
)

flatpak_flathub_packs=(
    # Tools
    com.github.tchx84.Flatseal

    # Internet Browsers
    org.garudalinux.firedragon
    com.brave.Browser

    # Communications (w/ people)
    org.signal.Signal
    us.zoom.Zoom
    
    # Media editors
    org.gimp.GIMP

    # Media players
    org.videolan.VLC # also tried this, but it required manual configuration:  org.videolan.VLC.Plugin.pause_click//3-23.08

    # Download tools
    org.qbittorrent.qBittorrent

    # Text editors / IDEs
    dev.zed.Zed
    com.vscodium.codium
    com.jetbrains.IntelliJ-IDEA-Community   # for Java
    com.jetbrains.PyCharm-Community         # for Python
    com.jetbrains.RustRover                 # for Rust
    
    # Programming related
    com.axosoft.GitKraken                   # git management software
    org.pgadmin.pgadmin4                    # PostgreSQL


    # consider (TODO)
    # com.usebottles.bottles                  # run Windows programs with individual WINE configs

    
)


pip3_packages=(
    # visuals
    matplotlib  # charts/graphs
    colorama    # colored prints

    # math
    numpy       # maths and vector/matrix operations
    sympy       # evaluation of expressions

    # utility
    pynput      # create mouse/keyboard input

    # python-lsp-server[all]  # software for IDEs
)


cargo_packages=(  # rust
    rustlings
)


sudo apt update && sudo apt install "${apt_packs[@]}" -y

sudo apt-get update && sudo apt-get install "${apt_get_packs[@]}" -y

flatpak install flathub "${flatpak_flathub_packs[@]}" -y

# python3 -m venv ~/pydev
# source ~/pydev/bin/activate
pip3 install "${pip3_packages[@]}"

cargo install --force "${cargo_packages[@]}"


# The definitions get written into '/usr/share/applications/mimeapps.list'
# Some packages are from flatpak. Find flatpak package: flatpak list | grep codium
xdg-mime default nemo.desktop inode/directory application/x-gnome-saved-search                      # set nemo as file explorer. 
# xdg-mime default xed.desktop text/plain                                                             # set xed as text reader/editor
xdg-mime default dev.zed.Zed.desktop text/plain                                                     # set Zed (flatpak) as text reader/editor
xdg-mime default xviewer.desktop image/jpeg image/png image/gif image/bmp image/tiff image/webp     # set xviewer as default image viewer
xdg-mime default io.github.celluloid_player.Celluloid.desktop video/mp4 video/webm video/x-matroska # set Celluloid as default video player
xdg-mime default org.videolan.VLC.desktop audio/midi                                                # set VLC (flatpak) for midi playback
xdg-mime default xreader.desktop application/pdf                                                    # set xreader as PDF viewer
xdg-mime default com.vscodium.codium.desktop application/json                                       # set flatpak's vscodium (flatpak) as default json reader

echo 'Consider doing the following: \
    [ -n /usr/bin/cmake ] && rm ~/.local/bin/cmake  &&  ln -s /usr/bin/cmake ~/.local/bin/cmake  &&  which cmake  # use apt's cmake instead of python's
'
echo "if you want to run midi on VLC, set the soundfont file (.sf2), preferably dynimcally i.e. to a link that points to the actual file, within file ~/.var/app/org.videolan.VLC/config/vlc/vlcrc"



# which pip3 || sudo nala install python3-pip -y  # make sure pip3 is available
# pip3 install --user "${python_packs[@]}" -y

# FIXME - lousy attempt at giving Flatpak Zed a panel icon
# appname='dev.zed.Zed'
# icon_file="/var/lib/flatpak/app/$appname/current/active/files/share/applications/$appname.desktop"
# img_addr='https://zed.dev/_next/image?url=%2F_next%2Fstatic%2Fmedia%2Fstable-app-logo.9b5f959f.png&w=640&q=75'
# sudo wget "$img_addr" -O "$icon_file"
# sudo cp "/var/lib/flatpak/app/$appname/current/active/files/share/applications/$appname.desktop" "/usr/share/applications/$appname.desktop"



# MANUAL INSTALLATIONS (TODO)

# Mullvad VPN
# wget --trust-server-names https://mullvad.net/download/app/deb/latest  # as instructed in: https://mullvad.net/en/help/install-mullvad-app-linux#install-manual
# alternatively:  https://forums.linuxmint.com/viewtopic.php?t=410010

# INTERESTING PACKAGES (TODO)

# Lunati  (open source minecraft)

