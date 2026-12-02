import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Mpris

BarSection {
    id: root

    property real maxTextWidth: 400

    clickable: true

    // First playing player, else first paused. BlueZ AVRCP proxies
    // (mpris-proxy, bus name = headset name) publish no DesktopEntry, lag the
    // real state and send controls to the headset, so they are only used when
    // no real app has a player.
    property var currentPlayer: {
        const all = Mpris.players.values
        const pick = players => players.find(p => p.isPlaying)
            ?? players.find(p => p.playbackState === MprisPlaybackState.Paused)
        return pick(all.filter(p => p.desktopEntry))
            ?? pick(all.filter(p => !p.desktopEntry))
            ?? null
    }

    property string playerIcon: {
        if (!currentPlayer) return ""
        var name = currentPlayer.identity
        if (name == "Spotify") return String.fromCodePoint(0xF04C7)
        if (name == "mpv")     return String.fromCodePoint(0xF52C)
        return String.fromCodePoint(0xF075A)
    }

    property bool playing: !!currentPlayer
        && currentPlayer.playbackState === MprisPlaybackState.Playing

    readonly property string title: currentPlayer
        ? (currentPlayer.trackTitle || currentPlayer.identity || "Media") : ""
    readonly property string artist: currentPlayer ? (currentPlayer.trackArtist || "") : ""

    visible: !!currentPlayer
    spacing: 6

    // Player icon; swapped for a pause glyph while paused.
    StatText {
        text: root.playing ? root.playerIcon : String.fromCodePoint(0xF03E4)
        color: root.playing ? Appearance.textFaint : Appearance.inactiveColor
        font.pixelSize: Appearance.barFontSize
    }

    // Title gets most of the room; the artist trails it, dimmer.
    StatText {
        Layout.maximumWidth: root.maxTextWidth * (root.artist ? 0.6 : 1)
        text: root.title
        elide: Text.ElideRight
        color: root.playing ? Appearance.textColor : Appearance.textFaint
    }

    StatText {
        visible: root.artist !== ""
        text: "·"
        color: Appearance.inactiveColor
    }

    StatText {
        visible: root.artist !== ""
        Layout.maximumWidth: root.maxTextWidth * 0.4
        text: root.artist
        elide: Text.ElideRight
        color: root.playing ? Appearance.textDim : Appearance.inactiveColor
    }

    popup: MusicPopup {
        player: root.currentPlayer
    }
}
