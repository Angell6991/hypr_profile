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

        width: 85
        height: 85

        // Bordes redondeados
        radius: 50

        // Fondo translúcido (Glassmorphism)
        // Equivalente a:
        // background-color: rgba(226, 226, 226, 0.2);
        color: Qt.rgba(
            226 / 255,
            226 / 255,
            226 / 255,
            0.2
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
            text: "j"

            // Configuración tipográfica
            font {
                family: "starcraftt"
                pixelSize: 55
                bold: false
            }

            // Color del icono
            color: Qt.rgba(
                30 / 255,
                30 / 255,
                30 / 255,
                1.0
            )
        }
    }
}

