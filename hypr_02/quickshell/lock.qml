import Quickshell
import QtQuick

// =====================================================
// VENTANA PRINCIPAL DEL WIDGET
// =====================================================

PanelWindow {
    id: lockWindow

    // -------------------------------------------------
    // CONFIGURACIÓN DE LA VENTANA
    // -------------------------------------------------

    // Fondo transparente
    color: "transparent"

    // Utilizar el primer monitor
    screen: Quickshell.screens[0]

    // Posición: esquina inferior derecha
    anchors {
        right: true
        bottom: true
    }

    // Separación respecto a los bordes de la pantalla
    margins {
        right: 25
        bottom: 25
    }

    // Dimensiones de la ventana
    implicitWidth: 100
    implicitHeight: 100

    // -------------------------------------------------
    // CONTENEDOR PRINCIPAL
    // Equivalente a .box-main de Eww
    // -------------------------------------------------

    Rectangle {
        id: boxMain

        anchors.centerIn: parent

        width: 65
        height: 65

        // Bordes redondeados
        radius: 5

        // Fondo translúcido (Glassmorphism)
        // Equivalente a:
        // background-color: rgba(226, 226, 226, 0.2);
        
        color: Qt.rgba(
            9 / 255,
            16 / 255,
            29 / 255,
            1
        )

        // -------------------------------------------------
        // ICONO DEL CANDADO
        // Equivalente a .icon de Eww
        // -------------------------------------------------

        Text {
            id: lockIcon

            // Centrar el icono
            anchors.centerIn: parent

            // Carácter de la fuente personalizada
            text: "󱚳"

            // Configuración tipográfica
            font {
                family: "3270 Nerd Font"
                pixelSize: 40
                bold: false
            }

            // Color del icono
            color: Qt.rgba(
                184 / 255,
                184 / 255,
                255 / 255,
                1.0
            )
        }
    }
}

