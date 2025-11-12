#!/bin/bash

# remember to connect your device and approve access on phone (and for that you need to approve USB debugging within your phone)
# and to run `adb tcpip 5555 `
# You can check if you connected well by running this: `adb devices`

# edit and run the following
# check for yourself if you have more packages to get rid of, by grepping from `adb shell pm list packages`
# for more packages, check here:  https://docs.google.com/spreadsheets/d/12jEGQftFUL3vAI03X0Ku1LgoWFQKdwPA_WHuLh_2ics/edit?gid=0#gid=0
packages_to_remove=(
    com.samsung.android.mdx                 # Link to Windows app
    com.samsung.android.mdx.kit
    com.samsung.android.smartswitchassistant    # connection to Smart Switch on PC
    com.sec.android.easyMover.Agent         # More Smart Switch stuff
    com.samsung.android.beaconmanager       # "Smart" devices connectivity (you can just use bluetooth instead)
    com.microsoft.skydrive                  # Microsoft Onedrive
    com.microsoft.appmanager                # "Your Phone" companion for Windows
    com.android.hotwordenrollment.okgoogle  # Ok Google enrollment
    com.android.hotwordenrollment.xgoogle   # X Google enrollment
    com.facebook.katana                     # Facebook App. Didn't exist on my device, but why not try removing this too.
    com.facebook.appmanager
    com.facebook.system
    com.facebook.services
    com.netflix.partner.activation          # Neflix Partner (Netflix works without it)
    com.samsung.android.scloud              # Samsung Cloud
    com.samsung.android.app.spage           # Samsung Daily application
    com.samsung.android.livestickers        # Live stickers, probably also for camera
    com.samsung.android.forest              # Digital Wellbeing and Parental Controls. Don't remove this if you still need diapers.
    com.samsung.android.kidsinstaller       # Samsung Kids. If you need this, question why you're giving a phone to your toddler
    com.sec.location.nsflp2                 # App Location SDK
    com.samsung.android.samsungpass         # Samsung Pass Provider
    com.samsung.android.mateagent           # Galaxy Friends app
    com.samsung.android.app.sbrowseredge    # Samsung Internet panel
    # com.samsung.knox.securefolder           # Samsung Secure Folder
    # com.google.android.projection.gearhead  # Samsung Auto, car stuff
    # com.samsung.android.drivelink.stub      # Samsung Auto, car stuff
    # com.samsung.android.app.mirrorlink      # Samsung Auto, car stuff
    com.samsung.android.app.watchmanagerstub    # Wearable (watch) manager
    # com.sec.android.desktopmode.uiservice   # Samsung DeX (connect phone to PC monitor)
    # com.sec.android.app.dexonpc             # DeX application for PC (Windows app integration, discontinued, now it's "Link to Windows")
    # com.sec.android.app.desktoplauncher     # more DeX
    # com.sec.android.desktopsystemui         # more DeX
    com.samsung.android.visionarapps        # AR stuff
    com.samsung.android.ardrawing           # AR stuff
    com.samsung.android.aremoji             # AR stuff
    com.samsung.android.aremojieditor       # AR stuff
    com.sec.android.mimage.avatarstickers   # AR stuff
    com.samsung.android.arzone              # AR stuff
    de.axelspringer.yana.zeropage           # Upday app (global news)
    com.sec.android.daemonapp               # Weather
    com.samsung.android.bbc.bbcagent        # Samsung Knox. Used (among other things) by Samsung Pay
    com.sec.entreprise.knox.attestation     # Knox enterprise
    com.sec.entreprise.knox.analytics.uploader  # Component of Knox
    com.sec.entreprise.knox.cloudmdmsmdms   # Component of Knox
    com.samsung.knox.keychain               # Component of Knox
    com.knox.vpn.proxyhandler               # Component of Knox?
    com.samsung.android.knox.containercore  # Component of Knox
    com.android.managedprovisioning         # Work mode for enterprises
    com.sec.entreprise.knox.shareddevice.keyguard   # Component of Knox
    com.samsung.android.knox.containeragent         # Component of Knox
    com.samsung.android.app.routines        # Bixby AI stuff
    com.samsung.android.bixby.service       # Bixby AI stuff
    com.samsung.android.bixby.agent         # Bixby AI stuff
    com.samsung.android.bixby.agent.dummy   # Bixby AI stuff
    com.samsung.android.app.settings.bixby  # Bixby AI stuff
    com.samsung.systemui.bixby2             # Bixby AI stuff
    com.samsung.android.bixby.wakeup        # Bixby AI stuff
    com.android.bookmarkprovider            # "Bookmark" app?
    com.samsung.android.app.camera.sticker.facearavatar.preload     # Stickers in camera
    com.samsung.android.stickercenter       # Sticker Center (camera stickers)
    com.google.android.apps.tachyon         # Google Duo
    com.samsung.android.app.cocktailbarservice  # Edge panel.
    com.samsung.android.app.clipboardedge       # Edge clipboard (used by Edge panel)
    com.samsung.android.app.social          # "What's new" on left page of the launcher
    com.samsung.android.voc                     # Samsung Members
    com.samsung.android.game.gametools          # Game Booster function (from game launcher)
    com.samsung.android.game.gamehome           # Game Launcher app
    # com.samsung.android.game.gos                # Game optimization. If it gives you issues, you can get rid of it.
    com.google.android.googlequicksearchbox     # Google quick search box
    com.sec.android.service.health              # Health Service (used by Health application)
    com.samsung.android.app.ledbackcover        # LED back-cover (Do you use one? If not, you don't need this.)
    com.sec.android.cover.ledcover              # LED cover
)

for i in "${packages_to_remove[@]}"; do
    echo -n "Uninstalling $i:  "
    adb shell pm uninstall -k --user 0 "$i"
done


# Can't be uninstalled, but can be disabled
packages_to_disable=(
    com.samsug.android.spayfw       # Samsung Pay Framework (drains battery), don't keep it running if Samsung Pay is removed
)

for j in "${packages_to_disable[@]}"; do
    echo -n "Disabling $j:  "
    adb shell pm disable-user --user 0 "$j"
done

