// WALLPAPERS and other stuff to be drawn in the background.
// Background Rectangle
import QtQml
import QtQuick
import QtMultimedia
import Quickshell
import Quickshell.Wayland
// TODO Background.qml Set it up so that the wallpaper can cycle through a list of images/gifs/videos that can be shuffled or sequentially displayed.
Scope {
    property string walType: typeCheck(MainConfig.wallpaper)
    // Acceptable formats:
    // Video: "mp4","webm", "mkv", "mov", "m4a", "3gp", "3g2"
    // Audio:
    // Images: "jpg","jpeg","png","pbm","bmp","svg","gif","pgm","ppm","xbm","xpm","webp","tiff","wbmp", Lottie
    // Animated images: "gif", ".lot", ".lottie"
    function typeCheck(wall: string): string {
        const dot = wall.lastIndexOf(".");
        const ext = wall.substring(dot+1).toLowerCase();
        // need to add support for: apng, mng, webp
        const imgExtList = ["jpg","jpeg","png","svg","gif","tiff","pbm","bmp","pgm","ppm","xbm","xpm","wbmp"];
        const vidExtList = ["mp4","webm", "mkv", "mov", "m4v", "3gp", "3g2", "ogv","avi"]
        if (imgExtList.includes(ext)) {
            MainConfig.shell.imgWallActive=true
            MainConfig.shell.vidWallActive=false
            return "image"
        } else if (vidExtList.includes(ext)) {
            MainConfig.shell.imgWallActive=false
            MainConfig.shell.vidWallActive=true
            return "video"
        } else {
            MainConfig.shell.imgWallActive=false
            MainConfig.shell.vidWallActive=false
            console.error("Wallpaper filetype not supported\n Make sure the provided wallpaper path is correct.\n If you think this error is a bug try adding the file extension to the filecheck function.")
            return "error" 
            }
    }
    // Video and image are in loaders because having video out of one, even if stopped, takes an extra 200-300 mb of ram
    // Doesn't seem to be any difference in ram use between AnimatedImage and Image (for jpgs)
    LazyLoader {
        active: MainConfig.shell.vidWallActive
        Variants {
            model: Quickshell.screens
            delegate: PanelWindow {
                id: vidBackground
                required property var modelData
                screen: modelData
                // either aboveWindows or WlrLayershell.layer. either works
                // aboveWindows: false
                WlrLayershell.layer: MainConfig.shellInfo.wallLayer
                exclusionMode: ExclusionMode.Ignore
                color: "black"
                anchors {
                    left: true
                    right: true
                    top: true
                    bottom: true
                }
                Video {
                    id: vidWallSource
                    source: Qt.resolvedUrl(MainConfig.wallpaper)
                    muted: !MainConfig.shell.vidWallActive || !MainConfig.audio.playWallAudio
                    autoPlay: true
                    anchors.fill: parent
                }
            }
        }
    }        
    LazyLoader {
        active: MainConfig.shell.imgWallActive
        Variants {
            model: Quickshell.screens
            delegate: PanelWindow {
                id: imgBackground
                required property var modelData
                screen: modelData
                // either aboveWindows or WlrLayershell.layer. either works
                // aboveWindows: false
                WlrLayershell.layer: WlrLayer.Background
                exclusionMode: ExclusionMode.Ignore
                color: "black"
                anchors {
                    left: true
                    right: true
                    top: true
                    bottom: true
                }
                AnimatedImage {
                    anchors.fill: parent
                    source: Qt.resolvedUrl(MainConfig.wallpaper)
                }
            }
        }
    }    
}