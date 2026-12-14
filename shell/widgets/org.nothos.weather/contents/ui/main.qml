/*
 * Noth OS — Météo (données Open-Meteo, sans clé, rafraîchies toutes les 30 min)
 * Ville et coordonnées : clic droit > Configurer (ou ~/.config/plasma-org.kde.plasma.desktop-appletsrc)
 */
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore

PlasmoidItem {
    id: root

    property string temp: "--"
    property string desc: "Chargement…"
    property string range: ""

    function describe(code) {
        if (code === 0) return "Ensoleillé";
        if (code <= 2) return "Éclaircies";
        if (code === 3) return "Nuageux";
        if (code <= 48) return "Brouillard";
        if (code <= 57) return "Bruine";
        if (code <= 67) return "Pluie";
        if (code <= 77) return "Neige";
        if (code <= 82) return "Averses";
        if (code <= 86) return "Averses de neige";
        return "Orages";
    }

    function refresh() {
        const url = "https://api.open-meteo.com/v1/forecast?latitude=" + Plasmoid.configuration.latitude
            + "&longitude=" + Plasmoid.configuration.longitude
            + "&current=temperature_2m,weather_code&daily=temperature_2m_max,temperature_2m_min&timezone=auto&forecast_days=1";
        const xhr = new XMLHttpRequest();
        xhr.onreadystatechange = function () {
            if (xhr.readyState !== XMLHttpRequest.DONE)
                return;
            if (xhr.status !== 200) {
                root.desc = "Hors ligne";
                return;
            }
            try {
                const j = JSON.parse(xhr.responseText);
                root.temp = Math.round(j.current.temperature_2m) + "°";
                root.desc = root.describe(j.current.weather_code);
                root.range = Math.round(j.daily.temperature_2m_max[0]) + "° / " + Math.round(j.daily.temperature_2m_min[0]) + "°";
            } catch (e) {
                root.desc = "Indisponible";
            }
        };
        xhr.open("GET", url);
        xhr.send();
    }

    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation

    Timer {
        interval: 30 * 60 * 1000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refresh()
    }

    fullRepresentation: Item {
        Layout.minimumWidth: 120
        Layout.minimumHeight: 120
        Layout.preferredWidth: 143
        Layout.preferredHeight: 143

        Rectangle {
            anchors.fill: parent
            radius: 28
            color: Qt.rgba(40 / 255, 40 / 255, 40 / 255, 0.40)
            border.width: 1
            border.color: Qt.rgba(1, 1, 1, 0.14)

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 18
                spacing: 0

                Text {
                    text: Plasmoid.configuration.city.toUpperCase()
                    color: "#B4B4B4"
                    font.family: "Space Grotesk"
                    font.pixelSize: 12
                    font.letterSpacing: 1.4
                }
                Item { Layout.fillHeight: true }
                Text {
                    text: root.temp
                    color: "#F2F2F2"
                    font.family: "Doto"
                    font.weight: Font.Black
                    font.pixelSize: 54
                    lineHeight: 0.9
                }
                Item { Layout.fillHeight: true }
                Text {
                    Layout.fillWidth: true
                    text: root.range !== "" ? root.desc + " · " + root.range : root.desc
                    color: "#B4B4B4"
                    font.family: "Space Grotesk"
                    font.pixelSize: 13
                    elide: Text.ElideRight
                }
            }
        }
    }
}
