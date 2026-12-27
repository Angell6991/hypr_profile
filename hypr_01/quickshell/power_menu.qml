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
    // CONFIGURACIÓN DE LA VENTANA
    // =================================================

    // Utiliza el primer monitor disponible.
    screen: Quickshell.screens[0]

    // La ventana ocupa toda la pantalla.
    // Esto permite mover la píldora horizontalmente.
    anchors {
        left: true
        right: true
        top: true
        bottom: true
    }

    // No desplaza los demás widgets.
    exclusiveZone: 0

    // Fondo completamente transparente.
    color: "transparent"

    // Capa superior de Hyprland.
    WlrLayershell.layer: WlrLayer.Overlay

    // =================================================
    // MÁSCARA DE INTERACCIÓN
    // =================================================

    // Solo la píldora recibe eventos del ratón.
    // El resto de la ventana es transparente
    // a los eventos de interacción.
    mask: Region {
        item: sidebar
    }

    // =================================================
    // CONTENEDOR PRINCIPAL
    // =================================================

    Item {
        anchors.fill: parent

        // =================================================
        // SOMBRA DE LA PÍLDORA
        // =================================================

        RectangularShadow {
            anchors.fill: sidebar

            // Sigue el radio de la píldora.
            radius: sidebar.radius

            // Intensidad del difuminado.
            blur: 22

            // Expansión de la sombra.
            spread: 3

            // Desplazamiento de la sombra.
            offset: Qt.vector2d(0, 0)

            // Color de la sombra.
            color: "#1e1e1e"

            cached: false
        }

        // =================================================
        // BARRA LATERAL
        // =================================================

        Rectangle {
            id: sidebar

            // Dimensiones de la píldora.
            width: 70
            height: 310

            // Posición inicial en el extremo derecho.
            x: root.width - width - 15

            // Centrado vertical.
            anchors.verticalCenter: parent.verticalCenter

            // Bordes completamente redondeados.
            radius: 40

            // Fondo oscuro.
            color: "#1e1e1e"

            // =================================================
            // CONTENEDOR DE TODOS LOS BOTONES
            // =================================================

            Column {
                id: buttonsColumn

                anchors.centerIn: parent

                // Ancho común para alinear los cinco botones.
                width: 56

                // Separación entre el panel blanco
                // y el botón Cancelar.
                spacing: 10

                // =============================================
                // PANEL CLARO - PRIMEROS CUATRO BOTONES
                // =============================================

                Rectangle {
                    id: buttonsPanel

                    // Ocupa todo el ancho del contenedor.
                    width: parent.width

                    // Altura para los cuatro botones.
                    height: 232

                    // Esquinas redondeadas.
                    radius: 25

                    // Fondo gris claro.
                    color: "#52525B"

                    // =============================================
                    // COLUMNA INTERNA
                    // =============================================

                    Column {
                        anchors.centerIn: parent

                        // Separación entre botones.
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
                            // DELEGADO DE CADA BOTÓN
                            // =============================================

                            delegate: Rectangle {
                                id: button

                                // Propiedades recibidas del modelo.
                                required property string label
                                required property string icon
                                required property string command

                                // Dimensiones de todos los botones.
                                width: 48
                                height: 48

                                // Esquinas redondeadas.
                                radius: 34

                                // =========================================
                                // COLOR DINÁMICO
                                // =========================================

                                // Cambia el color al pasar el cursor.
                                color: mouseArea.containsMouse
                                       ? "#3F3F46"
                                       : "#1e1e1e"

                                // Animación del color.
                                Behavior on color {
                                    ColorAnimation {
                                        duration: 180
                                    }
                                }

                                // =========================================
                                // ANIMACIÓN DE ESCALA
                                // =========================================

                                // Efecto al pasar el cursor y pulsar.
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
                                // ICONO DEL BOTÓN
                                // =========================================

                                Text {
                                    anchors.centerIn: parent

                                    // Icono recibido del modelo.
                                    text: button.icon

                                    // Tipografía Nerd Font.
                                    font.family: "Inconsolata Nerd Font"
                                    font.pixelSize: 24

                                    // Icono oscuro sobre fondo claro.
                                    color: "#71717A"
                                }

                                // =========================================
                                // PROCESO DE EJECUCIÓN
                                // =========================================

                                Process {
                                    id: launcherProcess

                                    // Ejecuta el comando mediante Bash.
                                    command: [
                                        "bash",
                                        "-lc",
                                        button.command
                                    ]

                                    // No se ejecuta automáticamente.
                                    running: false
                                }

                                // =========================================
                                // ÁREA DE INTERACCIÓN
                                // =========================================

                                MouseArea {
                                    id: mouseArea

                                    anchors.fill: parent

                                    // Detecta el paso del cursor.
                                    hoverEnabled: true

                                    // Cursor de selección.
                                    cursorShape: Qt.PointingHandCursor

                                    // Ejecuta el comando al pulsar.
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
                // BOTÓN CANCELAR - FONDO OSCURO
                // =============================================

                Rectangle {
                    id: cancelButton

                    // Dimensiones idénticas a los demás botones.
                    width: 48
                    height: 48

                    // Alineación horizontal respecto al contenedor.
                    anchors.horizontalCenter: parent.horizontalCenter

                    // Esquinas redondeadas.
                    radius: 34

                    // Fondo oscuro.
                    color: cancelMouse.containsMouse
                           ? "#414149"
                           : "#292929"

                    // Animación del color.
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

                        color: "#e2e2e2"
                    }

                    // =========================================
                    // PROCESO DE CANCELACIÓN
                    // =========================================

                    Process {
                        id: cancelProcess

                        // Cierra el menú de Quickshell.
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
            // ÁREA PARA ARRASTRAR LA PÍLDORA
            // =================================================

            MouseArea {
                id: dragArea

                // Zona superior de la píldora.
                anchors {
                    top: parent.top
                    left: parent.left
                    right: parent.right
                }

                // Altura de la zona de arrastre.
                height: 12

                // Cursor de movimiento horizontal.
                cursorShape: Qt.SizeHorCursor

                // Permite arrastrar la píldora.
                drag.target: sidebar

                // Movimiento exclusivamente horizontal.
                drag.axis: Drag.XAxis

                // Límite izquierdo.
                drag.minimumX: 0

                // Límite derecho.
                drag.maximumX: root.width - sidebar.width
            }
        }
    }
}

