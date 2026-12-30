import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick
import QtQuick.Effects

// =====================================================
// SIDEBAR - LANZADOR DE COMANDOS
// =====================================================

PanelWindow {
    id: root

    // =================================================
    // PALETA DE COLORES
    // =================================================

    property color backgroundColor: "#09101D"
    property color accentColor: "#B8B8FF"
    property color shadowColor: "#191D2D"
    property color hoverColor: "#292D42"
    property color surfaceColor: "#191D2D"

    // =================================================
    // CONFIGURACIÓN DE LA VENTANA
    // =================================================

    screen: Quickshell.screens[0]

    anchors {
        left: true
        right: true
        top: true
        bottom: true
    }

    exclusiveZone: 0

    color: "transparent"

    WlrLayershell.layer: WlrLayer.Overlay

    // =================================================
    // MÁSCARA DE INTERACCIÓN
    // =================================================

    mask: Region {
        item: sidebar
    }

    // =================================================
    // CONTENEDOR PRINCIPAL
    // =================================================

    Item {
        anchors.fill: parent

        // =================================================
        // SOMBRA DE LA SIDEBAR
        // =================================================

        RectangularShadow {
            anchors.fill: sidebar
            radius: sidebar.radius

            blur: 15
            spread: 1

            offset: Qt.vector2d(0, 0)

            color: root.shadowColor

            cached: false
        }

        // =================================================
        // SIDEBAR PRINCIPAL
        // =================================================

        Rectangle {
            id: sidebar

            width: 85
            height: 340

            x: root.width - width - 15

            anchors.verticalCenter: parent.verticalCenter

            radius: 9

            color: root.backgroundColor

            border.width: 1
            border.color: root.accentColor

            // =================================================
            // CONTENEDOR DE BOTONES
            // =================================================

            Column {
                id: buttonsColumn

                anchors.centerIn: parent

                width: 56
                spacing: 10

                // =============================================
                // PANEL CLARO - CUATRO BOTONES SUPERIORES
                // =============================================

                Rectangle {
                    id: buttonsPanel

                    width: parent.width
                    height: 232

                    radius: 9

                    // Fondo lavanda.
                    color: root.accentColor

                    border.width: 1
                    border.color: root.accentColor

                    // =============================================
                    // COLUMNA INTERNA
                    // =============================================

                    Column {
                        anchors.centerIn: parent

                        spacing: 8

                        // =============================================
                        // MODELO DE LOS CUATRO BOTONES
                        // =============================================

                        Repeater {
                            model: [
                                {
                                    label: "Apagar",
                                    icon: "⏻",
                                    command: "pkill -f '[q]uickshell -p.*power_menu.qml' || true; sleep 0.5; poweroff"
                                },
                                {
                                    label: "Bloquear",
                                    icon: "󰷛",
                                    command: "setsid -f bash -lc 'sleep 0.8; exec hyprlock' >/dev/null 2>&1; pkill -f '[q]uickshell -p.*power_menu.qml' || true"
                                },
                                {
                                    label: "Cerrar sesión",
                                    icon: "",
                                    command: "setsid -f sh -c 'sleep 1; hyprctl dispatch \"hl.dsp.exit()\"' </dev/null >/dev/null 2>&1; pkill -f '[q]uickshell -p.*power_menu.qml' || true"
                                },
                                {
                                    label: "Reiniciar",
                                    icon: "",
                                    command: "pkill -f '[q]uickshell -p.*power_menu.qml' || true; sleep 0.5; systemctl reboot"
                                }
                            ]

                            // =============================================
                            // BOTONES INDIVIDUALES
                            // =============================================

                            delegate: Rectangle {
                                id: button

                                required property string label
                                required property string icon
                                required property string command

                                width: 48
                                height: 48

                                radius: 9

                                // Fondo oscuro con hover.
                                color: mouseArea.containsMouse
                                       ? root.hoverColor
                                       : root.backgroundColor

                                border.width: 1
                                border.color: root.backgroundColor

                                Behavior on color {
                                    ColorAnimation {
                                        duration: 180
                                    }
                                }

                                // =========================================
                                // ANIMACIÓN DE ESCALA
                                // =========================================

                                scale: mouseArea.pressed
                                       ? 0.90
                                       : mouseArea.containsMouse
                                         ? 1.08
                                         : 1.0

                                Behavior on scale {
                                    NumberAnimation {
                                        duration: 150
                                        easing.type: Easing.OutCubic
                                    }
                                }

                                // =========================================
                                // ICONO
                                // =========================================

                                Text {
                                    anchors.centerIn: parent

                                    text: button.icon

                                    font.family: "Inconsolata Nerd Font"
                                    font.pixelSize: 24

                                    color: root.accentColor
                                }

                                // =========================================
                                // PROCESO DE EJECUCIÓN
                                // =========================================

                                Process {
                                    id: launcherProcess

                                    command: [
                                        "bash",
                                        "-lc",
                                        button.command
                                    ]

                                    running: false
                                }

                                // =========================================
                                // INTERACCIÓN
                                // =========================================

                                MouseArea {
                                    id: mouseArea

                                    anchors.fill: parent

                                    hoverEnabled: true

                                    cursorShape: Qt.PointingHandCursor

                                    onClicked: {
                                        if (!launcherProcess.running) {
                                            launcherProcess.running = true
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                // =============================================
                // SEPARADOR VISUAL
                // =============================================

                Rectangle {
                    width: 30
                    height: 1

                    anchors.horizontalCenter: parent.horizontalCenter

                    color: root.accentColor
                    opacity: 0.35
                }

                // =============================================
                // BOTÓN CANCELAR
                // =============================================

                Rectangle {
                    id: cancelButton

                    width: 48
                    height: 48

                    anchors.horizontalCenter: parent.horizontalCenter

                    radius: 9

                    color: cancelMouse.containsMouse
                           ? root.hoverColor
                           : root.backgroundColor

                    border.width: 1
                    border.color: root.accentColor

                    Behavior on color {
                        ColorAnimation {
                            duration: 180
                        }
                    }

                    // =========================================
                    // ANIMACIÓN DE ESCALA
                    // =========================================

                    scale: cancelMouse.pressed
                           ? 0.90
                           : cancelMouse.containsMouse
                             ? 1.08
                             : 1.0

                    Behavior on scale {
                        NumberAnimation {
                            duration: 150
                            easing.type: Easing.OutCubic
                        }
                    }

                    // =========================================
                    // ICONO CANCELAR
                    // =========================================

                    Text {
                        anchors.centerIn: parent

                        text: ""

                        font.family: "Inconsolata Nerd Font"
                        font.pixelSize: 24

                        color: root.accentColor
                    }

                    // =========================================
                    // PROCESO DE CANCELACIÓN
                    // =========================================

                    Process {
                        id: cancelProcess

                        command: [
                            "bash",
                            "-lc",
                            "pkill -f '[q]uickshell -p.*power_menu.qml'"
                        ]

                        running: false
                    }

                    // =========================================
                    // INTERACCIÓN CANCELAR
                    // =========================================

                    MouseArea {
                        id: cancelMouse

                        anchors.fill: parent

                        hoverEnabled: true

                        cursorShape: Qt.PointingHandCursor

                        onClicked: {
                            if (!cancelProcess.running) {
                                cancelProcess.running = true
                            }
                        }
                    }
                }
            }

            // =================================================
            // ÁREA PARA ARRASTRAR LA SIDEBAR
            // =================================================

            MouseArea {
                id: dragArea

                anchors {
                    top: parent.top
                    left: parent.left
                    right: parent.right
                }

                height: 12

                cursorShape: Qt.SizeHorCursor

                drag.target: sidebar

                drag.axis: Drag.XAxis

                drag.minimumX: 0

                drag.maximumX: root.width - sidebar.width
            }
        }
    }
}

