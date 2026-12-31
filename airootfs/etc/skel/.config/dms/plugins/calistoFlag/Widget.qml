import QtQuick
import qs.Common
import qs.Services
import qs.Modules.Plugins

// Раскладка клавиатуры флагом. Щелчок переключает
PluginComponent {
    id: root
    // Имя раскладки из XKB → код страны
    readonly property var countries: ({
            "german": "de", "russian": "ru", "english": "us", "ukrainian": "ua", "french": "fr", "spanish": "es", "italian": "it", "polish": "pl", "czech": "cz", "slovak": "sk",
            "portuguese": "pt", "dutch": "nl", "danish": "dk", "norwegian": "no", "swedish": "se", "finnish": "fi", "estonian": "ee", "latvian": "lv", "lithuanian": "lt", "hungarian": "hu",
            "romanian": "ro", "bulgarian": "bg", "greek": "gr", "turkish": "tr", "serbian": "rs", "croatian": "hr", "slovenian": "si", "belarusian": "by", "kazakh": "kz", "georgian": "ge",
            "armenian": "am", "hebrew": "il", "japanese": "jp", "korean": "kr", "chinese": "cn", "belgian": "be", "icelandic": "is", "macedonian": "mk", "moldavian": "md", "azerbaijani": "az", "uzbek": "uz"
        })
    readonly property var variants: ({ "uk": "gb", "us": "us", "austria": "at", "switzerland": "ch", "canada": "ca", "brazil": "br", "australian": "au", "latin american": "mx" })
    readonly property string layout: KeyboardLayoutService.currentLayout
    readonly property string country: {
        const m = layout.toLowerCase().match(/^([^(]+?)\s*(?:\(([^),]+).*)?$/);
        if (!m)
            return "";
        return variants[m[2]] ?? countries[m[1]] ?? (/^[a-z]{2}$/.test(m[1]) ? m[1] : "");
    }
    readonly property string flag: country ? String.fromCodePoint(...[...country].map(c => 0x1F1E6 + c.charCodeAt(0) - 97)) : layout.substring(0, 2).toUpperCase()

    Component.onCompleted: KeyboardLayoutService.consumers++
    Component.onDestruction: KeyboardLayoutService.consumers--
    pillClickAction: () => KeyboardLayoutService.cycle()

    horizontalBarPill: Component {
        Text {
            text: root.flag
            color: Theme.widgetTextColor
            font.family: root.country ? "Noto Color Emoji" : Theme.fontFamily
            font.pixelSize: root.iconSizeLarge
        }
    }
    verticalBarPill: horizontalBarPill
}
