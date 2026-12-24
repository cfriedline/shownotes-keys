# /// script
# requires-python = ">=3.11"
# dependencies = ["ds-store==1.3.4", "mac-alias==2.2.4"]
# ///
"""Write the installer window without automating the user's Finder session."""
from pathlib import Path
import sys

from ds_store import DSStore
from mac_alias import Alias

volume = Path(sys.argv[1]).resolve()
background = Alias.for_file(str(volume / ".background.tiff"))
background.volume.posix_path = b"/Volumes/ShowNotes Keys"

with DSStore.open(str(volume / ".DS_Store"), "w+") as store:
    store["."]["vSrn"] = ("long", 1)
    store["."]["icvl"] = ("type", b"icnv")
    store["."]["bwsp"] = {
        "WindowBounds": "{{180, 150}, {640, 360}}",
        "ShowToolbar": False,
        "ShowSidebar": False,
        "ShowStatusBar": False,
        "ShowPathbar": False,
        "ShowTabView": False,
        "ContainerShowSidebar": False,
    }
    store["."]["icvp"] = {
        "viewOptionsVersion": 1,
        "arrangeBy": "none",
        "backgroundType": 2,
        "backgroundColorRed": 1.0,
        "backgroundColorGreen": 1.0,
        "backgroundColorBlue": 1.0,
        "gridOffsetX": 0.0,
        "gridOffsetY": 0.0,
        "backgroundImageAlias": background.to_bytes(),
        "iconSize": 112.0,
        "textSize": 13.0,
        "gridSpacing": 100.0,
        "labelOnBottom": True,
        "showIconPreview": True,
        "showItemInfo": False,
        "scrollPositionX": 0.0,
        "scrollPositionY": 0.0,
    }
    store["ShowNotes Keys.app"]["Iloc"] = (148, 173)
    store["Applications"]["Iloc"] = (492, 173)
